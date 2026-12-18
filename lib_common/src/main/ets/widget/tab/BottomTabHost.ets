/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: BottomTabHost
 * Author: Victor
 * Date: 2026/11/27 12:27
 * Description: 底部 Tab 页容器（新老系统共用一份实现）。
 *              导航根节点、Tabs 与 TabBar 视图、双击退出、登录态退出回首页、
 *              以及每个 Tab 的页面壳（工具栏/底色/登录引导条）都在这里；
 *              各系统只提供一份 TabSpec 配置数组，见 entry 的 NEW_TABS
 *              与 module_old 的 OLD_TABS。
 * -----------------------------------------------------------------
 */
import { Constants, LoginData } from 'lib_core_model'
import { lpx2fp, lpx2vp } from '../../utils/DesignShow'
import AppUtil from '../../utils/AppUtil'
import NavigationUtils from '../../utils/NavigationUtils'
import ToastUtils from '../../utils/ToastUtils'
import { ToolBar } from '../ToolBar'
import {
  setActiveBottomTab,
  setTabHostVisible,
  TabBadgeCounts,
  TAB_BADGE_STORAGE_KEY,
  TAB_SWITCH_STORAGE_KEY,
  TabIds,
  TabSpec
} from './TabSpec'

@Component
export struct BottomTabHost {
  /** Tab 配置：两个系统的差异（数量、图标、文案、登录引导）全部体现在这里 */
  tabs: TabSpec[] = []
  /** 退出登录时需要退回首页的 Tab id（如购物车），空串表示不处理 */
  logoutBackToId: string = ''

  @State bottomTabIndex: number = 0
  private controller: TabsController = new TabsController()
  private clickBackTimeRecord: number = 0

  /** 登录态订阅 AppStorage（AppModule 是唯一写入方），登录/退出后自动刷新 */
  @StorageLink(Constants.LOGIN_DATA_STORAGE_KEY) @Watch('onLoginChanged') loginData: LoginData | null = null

  aboutToAppear(): void {
    setTabHostVisible(true)
    this.notifyActiveTab()
  }

  /** 发布当前激活 Tab 的稳定 id，供各 Tab 内容区在切回时刷新数据 */
  private notifyActiveTab(): void {
    if (this.bottomTabIndex < 0 || this.bottomTabIndex >= this.tabs.length) {
      return
    }
    setActiveBottomTab(this.tabs[this.bottomTabIndex].id)
  }

  /** 内容区发起的 Tab 切换请求（见 TabSpec.switchBottomTab），格式 "tabId:timestamp" */
  @StorageLink(TAB_SWITCH_STORAGE_KEY) @Watch('onTabSwitchRequested') tabSwitchRequest: string = ''

  /** 各 Tab 角标（如购物车有效商品行数），由内容模块通过 setTabBadge 写入 */
  @StorageLink(TAB_BADGE_STORAGE_KEY) badgeCounts: TabBadgeCounts = {}

  /** 按 id 找目标 Tab 并切换；找不到（如新系统没有"经常买"）就忽略 */
  onTabSwitchRequested(): void {
    if (this.tabSwitchRequest.length === 0) {
      return
    }
    const id: string = this.tabSwitchRequest.split(':')[0]
    const index: number = this.tabs.findIndex((item: TabSpec) => item.id === id)
    if (index >= 0) {
      this.bottomTabIndex = index
      this.notifyActiveTab()
    }
  }

  /**
   * 登录态变化（登录成功 / 退出 / 会话失效）：若当前停留在需登录的 Tab，
   * 按 id 判断后回首页——不能用下标，新老系统 Tab 数量不同，下标含义会错位。
   */
  onLoginChanged(): void {
    if (this.loginData || this.logoutBackToId.length === 0) {
      return
    }
    if (this.bottomTabIndex < 0 || this.bottomTabIndex >= this.tabs.length) {
      return
    }
    if (this.tabs[this.bottomTabIndex].id === this.logoutBackToId) {
      this.bottomTabIndex = 0
    }
  }

  /** 当前选中的 Tab 是否属于深色底部导航（首页 / 剧场），判定用 TabIds 而非下标 */
  private isDarkNav(): boolean {
    if (this.bottomTabIndex < 0 || this.bottomTabIndex >= this.tabs.length) {
      return false
    }
    const id: string = this.tabs[this.bottomTabIndex].id
    return id === TabIds.HOME || id === TabIds.THEATER
  }

  /**
   * 底部 Tab 文字颜色：
   * 首页 / 剧场（深色底）选中 EEEEEE、未选中 777777；
   * 我的 / 福利（白底）选中主色深色 E64A19、未选中 808080
   */
  private navTextColor(selected: boolean): Resource {
    if (this.isDarkNav()) {
      return selected ? $r('app.color.color_EEEEEE') : $r('app.color.color_777777')
    }
    return selected ? $r('app.color.color_E64A19') : $r('app.color.color_808080')
  }

  /**
   * 底部 Tab 图标着色矩阵（对应 Android setNavStyle 里的 itemIconTintList）：
   * 首页 / 剧场（深色底）图标随选中态染成 EEEEEE / 777777；
   * 我的 / 福利（白底）返回单位矩阵，沿用原图颜色（已是 E64A19 / 灰色）。
   * 图标是带透明通道的单色 PNG，用 4x5 颜色矩阵把 RGB 直接替换为目标色，Alpha 原样保留
   * （透明底与抗锯齿边缘不受影响）。
   */
  private navIconFilter(selected: boolean): ColorFilter {
    if (!this.isDarkNav()) {
      return new ColorFilter([
        1, 0, 0, 0, 0,
        0, 1, 0, 0, 0,
        0, 0, 1, 0, 0,
        0, 0, 0, 1, 0
      ])
    }
    const color: number = selected ? 0xEEEEEE : 0x777777
    const r: number = ((color >> 16) & 0xFF) / 255
    const g: number = ((color >> 8) & 0xFF) / 255
    const b: number = (color & 0xFF) / 255
    return new ColorFilter([
      0, 0, 0, 0, r,
      0, 0, 0, 0, g,
      0, 0, 0, 0, b,
      0, 0, 0, 1, 0
    ])
  }

  /** 主页为路由栈根节点，双击返回退出应用（替代 @Entry 的 onBackPress） */
  handleBackPress(): boolean {
    const currentTime = new Date().getTime()
    if (currentTime - this.clickBackTimeRecord > Constants.APP_EXIT_INTERVAL) {
      ToastUtils.show('再按一次退出程序')
      this.clickBackTimeRecord = currentTime
      return true
    }
    AppUtil.exitApp()
    return true
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.Bottom }) {
        // 底部 Tab 栏背景：白底垫底，深色层按当前 Tab 透明度渐显/渐隐（240ms 过渡）
        Column()
          .width(Constants.FULL_PARENT)
          .height($r('app.string.lpx_160'))
          .backgroundColor($r('app.color.white'))

        Column()
          .width(Constants.FULL_PARENT)
          .height($r('app.string.lpx_160'))
          .backgroundColor($r('app.color.color_333333'))
          .opacity(this.isDarkNav() ? 1 : 0)
          .animation({ duration: 240, curve: Curve.EaseInOut })

        Column() {
          Tabs({ index: this.bottomTabIndex, barPosition: BarPosition.End, controller: this.controller }) {
            ForEach(this.tabs, (item: TabSpec, index: number) => {
              TabContent() {
                this.TabPage(item)
              }
              .tabBar(this.TabBar(item, index))
            }, (item: TabSpec) => item.id)
          }
          .vertical(false)
          .scrollable(false)
          .animationMode(AnimationMode.NO_ANIMATION)
          .barWidth(Constants.FULL_PARENT)
          .barHeight($r('app.string.lpx_160'))
          .barBackgroundColor($r('app.color.transparent'))
          .onChange((index: number) => {
            this.bottomTabIndex = index
            this.notifyActiveTab()
          })
          .onTabBarClick((index: number) => {
            // 需登录 Tab 的拦截由对应内容组件自行处理
          })
          .width(Constants.FULL_PARENT)
        }
        .width(Constants.FULL_PARENT)
        .height(Constants.FULL_PARENT)
        .justifyContent(FlexAlign.Center)
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
    }
    .hideTitleBar(true)
    .onShown(() => {
      // 从业务页返回主页时重新发布激活 Tab，让内容区（如我的页记录列表）刷新数据
      setTabHostVisible(true)
      this.notifyActiveTab()
    })
    .onHidden(() => {
      // 主页被业务页覆盖时通知内容区暂停播放等前台行为
      setTabHostVisible(false)
    })
    .onBackPressed(() => {
      return this.handleBackPress()
    })
  }

  /** 单个 Tab 的页面壳：工具栏 + 内容 + 可选登录引导条 */
  @Builder TabPage(item: TabSpec) {
    Column() {
      // TabSpec 自带 header 的（如“我的”）不再用默认工具栏，避免两层标题栏；
      // hideToolBar 为 true 的（首页 / 剧场 / 福利）整页自绘头部，同样不渲染默认工具栏
      if (item.header !== undefined) {
        item.header.builder()
      } else if (item.hideToolBar !== true) {
        ToolBar({
          title: item.title,
          titleBackIcon: null,
          titleBackgroundColor: $r('app.color.transparent'),
          shadowColor: $r('app.color.transparent')
        })
      }
      Column() {
        item.content.builder()
      }
      .width(Constants.FULL_PARENT)
      .layoutWeight(1)
      if (item.loginGuide === true && !this.loginData) {
        // this.LoginGuideBar()
      }
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
    .align(Alignment.Top)
    // 背景统一用渐变：配了 pageGradient 就整页贯穿（header + 内容区），否则用 pageColor 双色渐变等效纯色
    .linearGradient({
      direction: item.pageGradient?.direction ?? GradientDirection.Bottom,
      colors: item.pageGradient?.colors ?? this.solidPageColors(item)
    })
    .padding({
      left: item.paddingHorizontal === true ? $r('app.string.lpx_24') : 0,
      right: item.paddingHorizontal === true ? $r('app.string.lpx_24') : 0
    })
  }

  /** 未配置整页渐变时的兜底：用 pageColor 构造双色同色渐变，与原来的 backgroundColor 等效 */
  private solidPageColors(item: TabSpec): Array<[ResourceColor, number]> {
    const color: ResourceColor = item.pageColor ?? $r('app.color.color_F9F9FB')
    return [[color, 0.0], [color, 1.0]]
  }

  /** 角标数字；超过 99 显示 99+；未登录一律隐藏（购物车仍有旧账号数据，不能透出） */
  private badgeOf(id: string): number {
    if (!this.loginData) {
      return 0
    }
    return this.badgeCounts[id] ?? 0
  }

  private badgeText(id: string): string {
    const count: number = this.badgeOf(id)
    return count > 99 ? '99+' : `${count}`
  }

  /** TabBar 单项：选中态由 index 与当前选中比较得出，右上角按 badgeCounts 叠加角标 */
  @Builder TabBar(item: TabSpec, index: number) {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Image(this.bottomTabIndex === index ? item.iconSelected : item.icon)
          .width($r('app.string.lpx_48'))
          .height($r('app.string.lpx_48'))
          .objectFit(ImageFit.Contain)
          .colorFilter(this.navIconFilter(this.bottomTabIndex === index))

        if (this.badgeOf(item.id) > 0) {
          Text(this.badgeText(item.id))
            .fontSize(lpx2fp(18))
            .fontColor($r('app.color.white'))
            .textAlign(TextAlign.Center)
            .constraintSize({ minWidth: $r('app.string.lpx_32') })
            .height($r('app.string.lpx_32'))
            .padding({ left: $r('app.string.lpx_8'), right: $r('app.string.lpx_8') })
            .borderRadius($r('app.string.lpx_16'))
            .backgroundColor($r('app.color.color_FC6202'))
            .offset({ x: lpx2vp(18), y: lpx2vp(-8) })
        }
      }
      Text(item.text)
        .margin({ top: $r('app.string.lpx_12') })
        .fontSize(this.bottomTabIndex === index ? lpx2fp(28) : lpx2fp(24))
        .fontColor(this.navTextColor(this.bottomTabIndex === index))
        .animation({ duration: 240, curve: Curve.EaseInOut })
    }
    .justifyContent(FlexAlign.Center)
    .padding({ bottom: $r('app.string.lpx_40') })
  }

  /** 未登录引导条：文案与样式全系统共用，只由 TabSpec.loginGuide 决定是否出现 */
  @Builder LoginGuideBar() {
    Row() {
      Text('登录后享更多优惠')
        .fontColor($r('app.color.white'))
        .fontSize(lpx2fp(28))
      Blank()
      Text('马上登录')
        .fontColor($r('app.color.white'))
        .fontSize(lpx2fp(24))
        .padding({
          top: $r('app.string.lpx_8'),
          bottom: $r('app.string.lpx_8'),
          left: $r('app.string.lpx_24'),
          right: $r('app.string.lpx_24')
        })
        .borderRadius($r('app.string.lpx_26'))
        .linearGradient({
          direction: GradientDirection.Right,
          colors: [[$r('app.color.color_FF002C'), 0.8], [$r('app.color.color_FF7002'), 1.0]]
        })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.color_E6000000'))
    .borderRadius($r('app.string.lpx_18'))
    .margin({ bottom: $r('app.string.lpx_20') })
    .padding({
      top: $r('app.string.lpx_16'),
      bottom: $r('app.string.lpx_16'),
      left: $r('app.string.lpx_32'),
      right: $r('app.string.lpx_32')
    })
    .onClick((event) => {
      NavigationUtils.goLogin()
    })
  }
}