/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: MainPage
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 新系统主框架页：与老系统共用 BottomTabHost，Tab 差异由 NEW_TABS 配置表达
 * -----------------------------------------------------------------
 */

import { BottomTabHost, TabIds } from 'lib_common'
import { NEW_TABS } from '../model/HomeTabs'

@Builder
export function MainPageBuilder(name: string, param: Object) {
  MainPage()
}

@Component
struct MainPage {
  build() {
    BottomTabHost({
      tabs: NEW_TABS,
      logoutBackToId: TabIds.HOME
    })
  }
}