/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TabSpec
 * Author: Victor
 * Date: 2026/11/27 12:27
 * Description: 底部 Tab 的描述模型（数据即策略）。
 *              新老系统共用同一套容器与视图（BottomTabHost），差异只体现为两份配置：
 *              entry 的 NEW_TABS（4 个）与 module_old 的 OLD_TABS（5 个，多"经常买"）。
 *              业务判断一律用 id，不要用数组下标——两个系统的下标含义不同。
 * -----------------------------------------------------------------
 */

/** Tab 稳定标识：跨系统同名同义，避免用下标判断业务 */
export class TabIds {
  static readonly HOME: string = 'home'
  static readonly THEATER: string = 'theater'
  static readonly WELFARE: string = 'welfare'
  static readonly ME: string = 'me'
}

/** Tab 切换请求的全局存储 key：内容区（如首页金刚区）请求切到别的 Tab 时写入 */
export const TAB_SWITCH_STORAGE_KEY: string = 'tabSwitchRequest'

/** Tab 角标的全局存储 key：值形如 { shopping_cart: 3 }，由内容模块（如购物车）写入 */
export const TAB_BADGE_STORAGE_KEY: string = 'tabBadgeCounts'

/** 当前激活底部 Tab 的全局存储 key：值为 Tab 稳定 id，内容区可 @StorageLink 监听切回刷新 */
export const TAB_ACTIVE_STORAGE_KEY: string = 'activeBottomTabId'

/** 主页面（Tab 宿主）是否可见：被业务页覆盖时为 false，内容区可据此暂停/恢复播放 */
export const HOST_VISIBLE_STORAGE_KEY: string = 'tabHostVisible'

/**
 * 发布当前激活的底部 Tab（由 BottomTabHost 在初始化、切换与页面重新展示时写入）。
 * 值带时间戳，保证刚切换回原 Tab 时也能触发 @Watch（值相同不回调）。
 */
export function setActiveBottomTab(id: string): void {
  AppStorage.setOrCreate(TAB_ACTIVE_STORAGE_KEY, `${id}:${Date.now()}`)
}

/** 发布主页面的可见状态（由 BottomTabHost 在页面展示/隐藏时写入） */
export function setTabHostVisible(visible: boolean): void {
  AppStorage.setOrCreate(HOST_VISIBLE_STORAGE_KEY, visible)
}

/** Tab 角标映射：未配置或为 0 的 Tab 不显示角标 */
export type TabBadgeCounts = Record<string, number>

/** 设置指定 Tab 的角标数（0 即隐藏）；整体替换对象，保证 @StorageLink 一定收到变更 */
export function setTabBadge(id: string, count: number): void {
  const current: TabBadgeCounts | undefined = AppStorage.get<TabBadgeCounts>(TAB_BADGE_STORAGE_KEY)
  const next: TabBadgeCounts = {}
  if (current !== undefined) {
    const keys: string[] = Object.keys(current)
    keys.forEach((key: string) => {
      next[key] = current[key]
    })
  }
  next[id] = count
  AppStorage.setOrCreate(TAB_BADGE_STORAGE_KEY, next)
}

/**
 * 请求底部 Tab 切到指定 id。
 * 值带时间戳，保证连续点同一个 Tab 也能触发 @Watch（值相同不回调）。
 */
export function switchBottomTab(id: string): void {
  AppStorage.setOrCreate(TAB_SWITCH_STORAGE_KEY, `${id}:${Date.now()}`)
}

/**
 * 整页背景渐变：一条渐变同时覆盖自定义 header 与内容区，
 * 避免「header 纯色 + 内容区各画一段渐变」在接缝处出现色阶。
 * 百分比相对整个 Tab 页高度（含 header），与设计稿的整页坐标一致。
 */
export interface TabPageGradient {
  direction: GradientDirection
  colors: Array<[ResourceColor, number]>
}

/**
 * 一个底部 Tab 的完整描述。
 * 只放"每个系统各自不同"的东西（图标、文案、标题、是否登录引导），
 * 工具栏、TabBar 视图、Tabs 容器、双击退出等公共行为统一由 BottomTabHost 提供。
 */
export interface TabSpec {
  /** 稳定标识，见 TabIds */
  id: string
  /** 未选中图标 */
  icon: Resource
  /** 选中图标 */
  iconSelected: Resource
  /** TabBar 文案 */
  text: Resource
  /** 页面工具栏标题 */
  title: string
  /**
   * 自定义标题栏（门店切换 + 快捷入口这类非标准工具栏的 Tab 用）。
   * 传了它就不再渲染默认 ToolBar，由所属模块的 widget 自行绘制；
   * 高度必须与 ToolBar 一致（顶部避让 80lpx + 内容 118lpx），否则切 Tab 会跳动。
   */
  header?: WrappedBuilder<[]>
  /**
   * 是否隐藏默认 ToolBar（首页 / 剧场 / 福利这类整页自绘头部或头图的 Tab 用）。
   * 为 true 且未配置 header 时不渲染默认 ToolBar，内容区自行避让状态栏（顶部留 80lpx）。
   */
  hideToolBar?: boolean
  /** 页面内容：由所属模块提供 @Builder 的 XxxTabView（见各模块 widget/XxxTabContent） */
  content: WrappedBuilder<[]>
  /** 未登录时是否显示底部"登录后享更多优惠"引导条 */
  loginGuide?: boolean
  /** 页面底色，默认浅灰；配了 pageGradient 时不再生效 */
  pageColor?: Resource
  /**
   * 整页背景渐变（含 header 与内容区）：配了它就不再使用 pageColor，
   * header 自己不用再设底色，切 Tab 时背景天然连续。
   */
  pageGradient?: TabPageGradient
  /** 是否给页面加左右内边距（首页需要） */
  paddingHorizontal?: boolean
}