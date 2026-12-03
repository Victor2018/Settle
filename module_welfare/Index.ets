/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: Index
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 点菜 Tab 模块对外统一出口：Tab 内容区与 View
 * -----------------------------------------------------------------
 */

/*
 * module_Welfare 对外统一出口（对应 oh-package.json5 的 main）。
 *
 * 收口范围：
 *   1. Tab 内容：WelfareTabContent（内容区）+ WelfareTabView（供 wrapBuilder 注入 TabSpec）
 *
 * 业务模块之间不互相依赖，本文件只供 entry 壳工程与 Tab 配置引用；
 * 新增对外组件时在此补一行导出，模块内部文件之间仍用相对路径。
 */

// Tab 内容：内容区组件 + TabBar 侧使用的 View（NEW_TABS / OLD_TABS 的 content 入口）
export { WelfareTabContent, WelfareTabView } from './src/main/ets/widget/WelfareTabContent'