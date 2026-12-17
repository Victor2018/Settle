/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: NewHomeTabs
 * Author: Victor
 * Date: 2023/2/27 14:53
 * Description: 新系统底部 Tab 配置（策略数据）。
 *              与 module_old 的 OldHomeTabs（OLD_TABS）是同一个 TabSpec 模型的两份数据：
 *              新系统 4 个 Tab、图标走 AppScope 的 ic_*、内容由各业务模块的
 *              @Builder 函数（wrapBuilder）提供。
 *              容器、TabBar 视图、页面壳（工具栏/底色/登录引导条）统一由
 *              lib_common 的 BottomTabHost 提供，改公共行为不用再动这里。
 * -----------------------------------------------------------------
 */
import { TabIds, TabSpec } from 'lib_common'
import { HomeTabView } from 'module_home'
import { TheaterTabView } from 'module_theater'
import { WelfareTabView } from 'module_welfare'
import { MeTabView } from 'module_me'

export const NEW_TABS: TabSpec[] = [
  {
    id: TabIds.HOME,
    icon: $r('app.media.ic_home_normal'),
    iconSelected: $r('app.media.ic_home_checked'),
    text: $r('app.string.tab_home'),
    title: '首页',
    // 首页没有文字标题，用红色渐变搜索头替代默认 ToolBar
    content: wrapBuilder(HomeTabView),
    hideToolBar: true,
    loginGuide: true,
    pageColor: $r('app.color.color_F9F9FB'),
    // 设计稿内容区左右留白 8px，由首页各区块自己 padding，宿主不再包一层
    paddingHorizontal: false
  },
  {
    id: TabIds.THEATER,
    icon: $r('app.media.ic_theater_normal'),
    iconSelected: $r('app.media.ic_theater_checked'),
    text: $r('app.string.tab_theater'),
    title: '剧场',
    hideToolBar: true,
    content: wrapBuilder(TheaterTabView)
  },
  {
    id: TabIds.WELFARE,
    icon: $r('app.media.ic_welfare_normal'),
    iconSelected: $r('app.media.ic_welfare_checked'),
    text: $r('app.string.tab_welfare'),
    title: '福利',
    hideToolBar: true,
    content: wrapBuilder(WelfareTabView)
  },
  {
    id: TabIds.ME,
    icon: $r('app.media.ic_me_normal'),
    iconSelected: $r('app.media.ic_me_checked'),
    text: $r('app.string.tab_me'),
    title: '我的',
    // 我的页自绘头图与折叠标题栏，整页由内容区自行铺排
    hideToolBar: true,
    content: wrapBuilder(MeTabView),
    pageColor: $r('app.color.white')
  }
]