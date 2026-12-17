/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: Index
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 剧场 Tab 模块对外统一出口：Tab 内容区与 View
 * -----------------------------------------------------------------
 */

/*
 * module_theater 对外统一出口（oh-package.json5 的 main）。
 *
 * 收口范围：
 *   1. Tab 内容：TheaterTabContent（内容区）+ TheaterTabView（供 wrapBuilder 注入 TabSpec）
 *
 * 业务模块之间不互相依赖，本文件只供入口壳工程与 Tab 配置引用；
 * 新增对外组件时在此补一行导出，模块内部文件之间仍用相对路径。
 */

// Tab 内容：内容区组件 + TabBar 侧使用的 View（NEW_TABS / OLD_TABS 的 content 入口）
export { TheaterTabContent, TheaterTabView } from './src/main/ets/widget/TheaterTabContent'
