/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AppInitModule
 * Author: Victor
 * Date: 2026/11/27 13:29
 * Description: 应用启动初始化模块，把原先写在 EntryAbility 里的初始化动作集中到这里，
 *              宿主 UIAbility 只保留生命周期回调与转调。
 *   1. initAbility（onCreate）：上下文注入 + 应用装配（网络宿主注入、登录态载入）
 *   2. initWindowStage（onWindowStageCreate）：窗口事件日志、竖屏、加载唯一 @Entry 页、
 *      注入 UIContext、全屏、导航条避让高度、跟随系统深浅色
 *   分层约定：应用装配（composition root）与上下文注入一起收口在本模块的 initAbility，
 *              宿主 UIAbility 只负责在 onCreate 调一次，不再关心依赖图如何拼装
 * -----------------------------------------------------------------
 */
import { common, ConfigurationConstant } from '@kit.AbilityKit'
import { window } from '@kit.ArkUI'
import { BusinessError } from '@kit.BasicServicesKit'
import { AppModule, HttpProviderImpl, Logger, PreferenceUtil } from 'lib_core_model'
import { HttpClient } from 'lib_http'
import AppContext from '../utils/AppContext'
import { WindowUtil } from '../utils/WindowUtil'
import { AppStorageConstants } from '../utils/AppStorageConstants'

class AppInitModule {
  private readonly TAG: string = 'AppInitModule'

  /** UIAbility 上下文，initAbility 注入后供后续窗口阶段与配色设置复用 */
  private abilityContext?: common.UIAbilityContext

  /** onCreate 只初始化一次，宿主重复调用时直接忽略 */
  private abilityInited: boolean = false

  /**
   * 应用初始化，必须在首个页面渲染前完成（EntryAbility.onCreate 调用一次）。
   * 顺序固定：先注入上下文，再做应用装配——AppModule.init 读盘依赖 PreferenceUtil 已注入上下文。
   * @param context UIAbility 上下文
   */
  initAbility(context: common.UIAbilityContext): void {
    if (this.abilityInited) {
      Logger.warn(this.TAG, 'initAbility ignored, already initialized')
      return
    }
    this.abilityInited = true
    this.abilityContext = context
    // 1. 非 UI 工具类（ToastUtils / DesignShow 等）统一从 AppContext 取上下文，getContext 已废弃
    AppContext.get().setAbilityContext(context)
    // 2. 核心层的 PreferenceUtil 自持上下文（不能反向依赖 lib_common 的 AppContext），同一份上下文在这里各自注入
    PreferenceUtil.init(context)
    // 3. 应用装配（composition root）：向传输层注入域名 / token / 老系统 UA / 会话失效动作，必须在首个请求前完成
    HttpClient.init(HttpProviderImpl)
    // 4. 载入登录态单一数据源（读盘依赖上一步已注入的 PreferenceUtil 上下文）
    AppModule.init()
  }

  /**
   * 窗口阶段初始化（EntryAbility.onWindowStageCreate 调用一次）
   * @param windowStage 窗口阶段对象
   * @param entryPage 窗口根容器的文件路径（不是 Navigation 路由名，如 'pages/NavigationHost'）
   */
  initWindowStage(windowStage: window.WindowStage, entryPage: string): void {
    this.observeWindowStage(windowStage)

    const windowUtil: WindowUtil | undefined = WindowUtil.getInstance()
    if (windowUtil !== undefined) {
      windowUtil.setWindowStage(windowStage)
      windowUtil.setMainWindowPortrait()
    }

    windowStage.loadContent(entryPage, (err) => {
      if (err.code) {
        Logger.error(this.TAG, `Failed to load the content. Cause: ${JSON.stringify(err)}`)
        return
      }
      this.applyWindowConfig(windowStage)
    })

    // 与内容加载并行，跟随系统深浅色（不依赖页面是否已就绪）
    this.followSystemColorMode()
  }

  /** 注册窗口状态日志，便于排查前后台切换时序 */
  private observeWindowStage(windowStage: window.WindowStage): void {
    try {
      windowStage.on('windowStageEvent', (data) => {
        let stageEventType: window.WindowStageEventType = data
        switch (stageEventType) {
          case window.WindowStageEventType.SHOWN: // 切到前台
            Logger.info(this.TAG, 'windowStage foreground.')
            // 切回前台后重新应用最近一次状态栏内容色，避免被系统恢复默认
            WindowUtil.getInstance()?.reapplySystemBarContentColor()
            break
          case window.WindowStageEventType.ACTIVE: // 获焦状态
            Logger.info(this.TAG, 'windowStage active.')
            break
          case window.WindowStageEventType.INACTIVE: // 失焦状态
            Logger.info(this.TAG, 'windowStage inactive.')
            break
          case window.WindowStageEventType.HIDDEN: // 切到后台
            Logger.info(this.TAG, 'windowStage background.')
            break
          default:
            break
        }
      })
    } catch (err) {
      Logger.error(this.TAG, `Failed to enable the listener for window stage event changes. Cause: ${JSON.stringify(err)}`)
    }
  }

  /** 页面加载完成后：注入主窗口 UIContext、全屏显示、记录导航条避让高度 */
  private applyWindowConfig(windowStage: window.WindowStage): void {
    let windowClass: window.Window = windowStage.getMainWindowSync() // 获取应用主窗口
    // 保存主窗口的 UIContext，非 UI 工具类（如 ToastUtils / DesignShow）由此取 PromptAction 与像素换算
    try {
      AppContext.get().setUIContext(windowClass.getUIContext())
    } catch (err) {
      const e = err as BusinessError
      Logger.error(this.TAG, `Failed to get the UIContext. Cause: ${e.message}`)
    }

    // 1. 设置窗口全屏
    windowClass.setWindowLayoutFullScreen(true)
      .then(() => {
        Logger.info(this.TAG, 'Succeeded in setting the window layout to full-screen mode.')
        // 全屏设置完成后可能重置系统栏属性，重新应用页面已请求的状态栏内容色
        WindowUtil.getInstance()?.reapplySystemBarContentColor()
      })
      .catch((err: BusinessError) => {
        Logger.error(this.TAG, `Failed to set the window layout to full-screen mode. Cause: ${JSON.stringify(err)}`)
      })

    // 2. 获取布局避让遮挡的区域（以导航条避让为例），供页面底部留白使用
    const avoidArea = windowClass.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR)
    AppStorage.setOrCreate(AppStorageConstants.NAVIGATION_INDICATOR_HEIGHT_KEY, avoidArea.bottomRect.height)
  }

  /** 跟随系统深浅色，需在 UIAbility 上下文就绪后调用 */
  private followSystemColorMode(): void {
    if (!this.abilityContext) {
      Logger.error(this.TAG, 'setColorMode ignored, abilityContext is not ready')
      return
    }
    try {
      this.abilityContext.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET)
    } catch (err) {
      Logger.error(this.TAG, `Failed to set colorMode. Cause: ${JSON.stringify(err)}`)
    }
  }
}

export default new AppInitModule()