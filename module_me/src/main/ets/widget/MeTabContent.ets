/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: MeTabContent
 * Author: Victor
 * Date: 2024/06/24 15:37
 * Description: 我的 Tab 的内容区。工具栏、底色由 lib_common 的 BottomTabHost
 *              按 TabSpec 配置统一渲染，这里只放菜品页自身内容。
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'

/** 供 entry 的 NEW_TABS 通过 wrapBuilder(MeTabView) 挂到 Tab 配置上 */
@Builder
export function MeTabView() {
  MeTabContent()
}

@Preview
@Component
export struct MeTabContent {
  build() {
    Column() {
      Text('Me Tab Content')
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
  }
}