/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WindowUtil
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 窗口工具：窗口阶段、横竖屏、全屏与系统栏控制
 * -----------------------------------------------------------------
 */

import { window } from '@kit.ArkUI';
import { BusinessError, deviceInfo } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';
import { Logger } from 'lib_core_model'
import AppContext from './AppContext'

export const WINDOW_UTIL: string = 'windowUtil';
export const DEVICE_TYPES: string[] = ['2in1', 'tablet', 'phone'];

@Observed
export class WindowUtil {
  private windowStage?: window.WindowStage;
  private mainWindowClass?: window.Window;
  /** 最近一次请求的状态栏内容色（#RRGGBB）；窗口全屏等配置变更后用它重新应用 */
  private statusBarContentColor: string = '';

  static getInstance(): WindowUtil | undefined {
    if (!AppStorage.get<WindowUtil>(WINDOW_UTIL)) {
      AppStorage.setOrCreate(WINDOW_UTIL, new WindowUtil());
    } else {
      Logger.info(`AppStorage does not have windowUtil`);
    }
    return AppStorage.get<WindowUtil>(WINDOW_UTIL);
  }

  setWindowStage(windowStage: window.WindowStage): void {
    this.windowStage = windowStage;
  }

  setMainWindowPortrait(): void {
    if (this.windowStage === undefined) {
      Logger.error(`WindowStage is undefined`);
      return;
    }
    // 同步取主窗口，避免异步 getMainWindow 回调返回前页面就调用窗口能力（导致 mainWindowClass 为空）
    try {
      this.mainWindowClass = this.windowStage.getMainWindowSync();
    } catch (err) {
      Logger.error(`Failed to obtain the main window. Cause:${JSON.stringify(err)}`);
      return;
    }
    if (deviceInfo.deviceType !== DEVICE_TYPES[0] && deviceInfo.deviceType !== DEVICE_TYPES[1]) {
      // Set portrait display.
      this.mainWindowClass.setPreferredOrientation(window.Orientation.PORTRAIT);
    }
  }

  setMainWindowOrientation(orientation: window.Orientation): void {
    if (this.mainWindowClass === undefined) {
      Logger.error(`MainWindowClass is undefined`);
      return;
    }
    // Setting orientation.
    this.mainWindowClass.setPreferredOrientation(orientation);
  }

  disableWindowSystemBar(): void {
    if (this.mainWindowClass === undefined) {
      Logger.error(`MainWindowClass is undefined`);
      return;
    }
    // Set the status bar and navigation bar to be invisible in full-screen mode.
    this.mainWindowClass.setWindowSystemBarEnable([]);
  }

  enableWindowSystemBar(): void {
    if (this.mainWindowClass === undefined) {
      Logger.error(`MainWindowClass is undefined`);
      return;
    }
    this.mainWindowClass.setWindowSystemBarEnable(['status', 'navigation']);
  }

  setFullScreen(): void {
    if (this.mainWindowClass === undefined) {
      Logger.error(`MainWindowClass is undefined`);
      return;
    }
    // Set full-screen display.
    this.mainWindowClass.setWindowLayoutFullScreen(true, (err) => {
      if (err.code) {
        Logger.error('Failed to set the window layout to full-screen mode. Cause:' + JSON.stringify(err));
        return;
      }
      Logger.info('Succeeded in setting the window layout to full-screen mode.');
    });
  }

  getMainWindow(): window.Window | undefined {
    return this.mainWindowClass;
  }

  offWindowSizeChange(): void {
    if (this.mainWindowClass === undefined) {
      Logger.error(`MainWindowClass is undefined`);
      return;
    }
    this.mainWindowClass?.off('windowSizeChange');
  }

  changeOrientation(isFullScreen: boolean) {
    // 上下文由 EntryAbility 创建时注入，只能在使用时实时获取，避免模块加载时序问题
    const context: common.UIAbilityContext | undefined = AppContext.get().getAbilityContext()
    if (!context) {
      Logger.error(`abilityContext is not ready, changeOrientation ignored`)
      return
    }
    // 调用该接口手动改变设备横竖屏状态
    window.getLastWindow(context).then((lastWindow) => {
      lastWindow.setPreferredOrientation(isFullScreen ? window.Orientation.LANDSCAPE : window.Orientation.PORTRAIT)
    })
  }

  /**
   * 设置状态栏内容（图标 / 文字）颜色
   * @param useWhiteContent true 内容用白色（深色背景页）；false 内容用黑色（浅色背景页）
   */
  setSystemBarContentColor(useWhiteContent: boolean): void {
    // 直接使用颜色字符串，不再依赖资源 id 解析，避免 HSP 资源查找失败导致静默不生效
    this.statusBarContentColor = useWhiteContent ? '#FFFFFF' : '#000000'
    this.applySystemBarContentColor()
  }

  /** 窗口配置变更（如设置全屏）完成后重新应用最近一次的状态栏内容色 */
  reapplySystemBarContentColor(): void {
    if (this.statusBarContentColor.length === 0) {
      return
    }
    this.applySystemBarContentColor()
  }

  private applySystemBarContentColor(): void {
    if (this.mainWindowClass === undefined) {
      Logger.warn(`mainWindowClass is undefined, defer statusBarContentColor ${this.statusBarContentColor}`)
      return
    }
    try {
      // 设置状态栏内容颜色（Promise 失败也要记录，避免静默不生效）
      this.mainWindowClass.setWindowSystemBarProperties({
        statusBarContentColor: this.statusBarContentColor
      }).then(() => {
        Logger.info(`setWindowSystemBarProperties success: ${this.statusBarContentColor}`)
      }).catch((err: BusinessError) => {
        Logger.error(`setWindowSystemBarProperties failed: ${JSON.stringify(err)}`)
      })
    } catch (err) {
      Logger.error(`setSystemBarContentColor failed: ${JSON.stringify(err)}`)
    }
  }
}