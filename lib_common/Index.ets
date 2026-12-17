/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: Index
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 公共层对外统一出口：弹窗、页面、通用组件与工具类
 * -----------------------------------------------------------------
 */

/*
 * lib_common 对外统一出口，业务模块从这里取公共 UI 组件与工具类。
 *
 * 收口范围：
 *   1. 弹窗：dialog/ 下的动态弹窗单例（页面只调 show()/close()）及各自参数类，挂载与释放由 DialogHolder 统一实现
 *   2. 页面与路由：仅通用容器页 WebPage / PosterPage 的 Builder（业务页面不进公共库：启动闪屏 SplashPage
 *      在 entry；路由参数模型与契约在 lib_core_model/router）
 *   3. 通用组件：ToolBar、Tab 容器（BottomTabHost / TabSpec）、下拉刷新体系（SwipeRefreshLayout 及配套 struct）
 *   4. 工具类：金额、日期、手机号、剪贴板、窗口、尺寸换算、吐司、定位、权限、位图、选图、应用上下文、业务跳转（NavigationUtils）等
 *      （尺寸换算 / 吐司 / 定位 / 权限 / 位图 / 选图 / AppContext 由 lib_core_model/utils 下沉而来）
 *   5. 启动初始化：AppInitModule，把 EntryAbility 的初始化动作集中到一个入口
 *   6. 定时器管理：TimeModule，全应用 set 定时器 / 间隔定时器的唯一登记表，页面按 key 注册与释放
 *
 * 导出分组顺序（自上而下）：弹窗 → 页面与路由 → 通用组件 → Tab 容器 → 刷新组件 → 启动初始化
 * → 定时器管理 → 工具类（应用级 / 数据与格式 / 系统能力 / UI 与交互）。
 *
 * 路由参数模型（WebPageParams / PosterPageParams / SmsVerifyPageParams）与 PhoneModifyType
 * 的唯一来源是 lib_core_model，本文件不再转发，业务侧直接从 'lib_core_model' 导入。
 *
 * 业务侧统一从本文件导入（import { Xxx } from 'lib_common'），不再写深路径；
 * 模块内部文件之间仍用相对路径，避免自引用成环。新增公共能力时先在本文件补一行导出。
 */

// 弹窗：默认导出 show()/close() 单例，参数类供页面构造
// 打开层级 / 关闭 / 节点释放全在 utils/DialogHolder 内，页面不持有 controller
// 只放与业务无关的通用弹窗；依赖业务 VM 的弹窗（如滑块验证）归使用方业务模块
export { default as CommonConfirmDialog, CommonConfirmDialogParams } from './src/main/ets/dialog/CommonConfirmDialog'
export { default as CommonTipDialog, CommonTipDialogParams } from './src/main/ets/dialog/CommonTipDialog'
export { default as LoadingDialog } from './src/main/ets/dialog/LoadingDialog'
export { default as PermissionUseTipDialog, PermissionUseTipDialogParams } from './src/main/ets/dialog/PermissionUseTipDialog'
export { default as PrivacyPolicyDialog, PrivacyPolicyDialogParams } from './src/main/ets/dialog/PrivacyPolicyDialog'
export { default as PrivacyPolicyTipDialog, PrivacyPolicyTipDialogParams } from './src/main/ets/dialog/PrivacyPolicyTipDialog'

// 页面与路由：仅通用容器页，Builder 供 router_map.json 的 buildFunction 使用，参数类供跳转时构造
// 业务页面不进公共库（启动闪屏 SplashPage 在 entry，其余归属各自业务模块）
export { WebPageBuilder, WebPage } from './src/main/ets/pages/WebPage'
export { PosterPageBuilder } from './src/main/ets/pages/PosterPage'
// 业务跳转入口：页面只调 goXxx()，路由契约与启动模式收口在 NavigationUtils
export { default as NavigationUtils } from './src/main/ets/utils/NavigationUtils'

// 通用组件
export { ToolBar } from './src/main/ets/widget/ToolBar'

// 底部 Tab 容器：新老系统共用一份 TabBar/Tabs/页面壳实现，差异只由各自 TabSpec 配置表达
export { BottomTabHost } from './src/main/ets/widget/tab/BottomTabHost'
export {
  TabSpec,
  TabPageGradient,
  TabIds,
  switchBottomTab,
  setTabBadge,
  TabBadgeCounts,
  TAB_BADGE_STORAGE_KEY,
  TAB_ACTIVE_STORAGE_KEY,
  HOST_VISIBLE_STORAGE_KEY
} from './src/main/ets/widget/tab/TabSpec'

// 下拉刷新 / 上拉加载组件
export { default as SwipeRefreshLayout } from './src/main/ets/widget/refresh/SwipeRefreshLayout'
export { default as RefreshConfig } from './src/main/ets/widget/refresh/RefreshConfig'
export { default as RefreshHeader } from './src/main/ets/widget/refresh/RefreshHeader'
export { default as RefreshLoading } from './src/main/ets/widget/refresh/RefreshLoading'
export { default as LMList } from './src/main/ets/widget/refresh/LMList'
export { default as EmptyLayout } from './src/main/ets/widget/refresh/EmptyLayout'
export { default as LoadFailedLayout } from './src/main/ets/widget/refresh/LoadFailedLayout'
export { default as LoadEndLayout } from './src/main/ets/widget/refresh/LoadEndLayout'
export { default as LoadMoreLayout } from './src/main/ets/widget/refresh/LoadMoreLayout'
export { RefreshLayoutPrams } from './src/main/ets/widget/refresh/RefreshLayoutPrams'
export { CommonDataSource } from './src/main/ets/widget/refresh/CommonDataSource'

// 启动初始化：应用级与窗口级初始化统一入口，由 EntryAbility 在生命周期回调中转调
export { default as AppInitModule } from './src/main/ets/module/AppInitModule'

// 定时器管理：页面用 buildKey(页面名, 名字) 注册，aboutToDisappear 里 clear / clearByPrefix 释放
// 直接 setInterval / setTimeout 而不登记，页面销毁后定时器仍会回调已销毁的组件状态
export { default as TimeModule } from './src/main/ets/module/TimeModule'

// 工具类（应用级）：上下文持有、应用信息、全局存储 key、缓存清理
export { default as AppContext } from './src/main/ets/utils/AppContext'
export { default as AppUtil } from './src/main/ets/utils/AppUtil'
export { AppStorageConstants } from './src/main/ets/utils/AppStorageConstants'
export { default as CacheCleanUtil } from './src/main/ets/utils/CacheCleanUtil'

// 工具类（数据与格式）：金额、日期、时间、手机号、邮箱
export { default as AmountUtil } from './src/main/ets/utils/AmountUtil'
export { default as DramaShowUtil } from './src/main/ets/utils/DramaShowUtil'
export { default as DateUtil } from './src/main/ets/utils/DateUtil'
export { default as EmailUtil } from './src/main/ets/utils/EmailUtil'
export { default as PhoneUtil } from './src/main/ets/utils/PhoneUtil'
export { default as TimeUtil } from './src/main/ets/utils/TimeUtil'

// 工具类（系统能力）：剪贴板、定位、权限、位图、选图
export { default as BitmapUtil } from './src/main/ets/utils/BitmapUtil'
export { default as ClipboardUtil } from './src/main/ets/utils/ClipboardUtil'
export { default as LocationUtil } from './src/main/ets/utils/LocationUtil'
export { default as PermissionHelper } from './src/main/ets/utils/PermissionHelper'
export { PermissionsUtil } from './src/main/ets/utils/PermissionsUtil'
export { default as PictureSelectUtil } from './src/main/ets/utils/PictureSelectUtil'

// 工具类（UI 与交互）：尺寸换算、弹窗宿主、吐司、窗口
export { default as DesignShow } from './src/main/ets/utils/DesignShow'
export { lpx2fp, lpx2px, lpx2vp, px2lpx, vp2lpx } from './src/main/ets/utils/DesignShow'
export { DialogHolder, DialogShowOptions } from './src/main/ets/utils/DialogHolder'
export { default as ToastUtils } from './src/main/ets/utils/ToastUtils'
export { WindowUtil } from './src/main/ets/utils/WindowUtil'