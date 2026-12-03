/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: Index
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 我的 Tab 模块对外统一出口：Tab 内容区与 View
 * -----------------------------------------------------------------
 */

/*
 * module_me 对外统一出口（对应 oh-package.json5 的 main）。
 *
 * 收口范围：
 *   1. Tab 内容：MeTabContent（内容区）+ MeTabView（供 wrapBuilder 注入 TabSpec）
 *   2. Tab 标题栏：MeHeader（供 wrapBuilder 注入 TabSpec.header，替代默认 ToolBar）
 *
 * 业务模块之间不互相依赖，本文件只供 entry 壳工程与 Tab 配置引用；
 * 新增对外组件时在此补一行导出，模块内部文件之间仍用相对路径。
 */

// Tab 内容：内容区组件 + TabBar 侧使用的 View（NEW_TABS 的 content 入口）
export { MeTabContent, MeTabView } from './src/main/ets/widget/MeTabContent'

// Tab 自定义标题栏（NEW_TABS 的 header 入口）
export { MeHeader, MeHeaderView } from './src/main/ets/widget/MeHeader'