/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WelfareTabContent
 * Author: Victor
 * Date: 2024/06/24 15:37
 * Description: 全部菜品 Tab 的内容区。工具栏、底色由 lib_common 的 BottomTabHost
 *              按 TabSpec 配置统一渲染，这里只放菜品页自身内容。
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'

/** 供 entry 的 NEW_TABS 通过 wrapBuilder(WelfareTabView) 挂到 Tab 配置上 */
@Builder
export function WelfareTabView() {
  WelfareTabContent()
}

@Preview
@Component
export struct WelfareTabContent {
  build() {
    Column() {
      Text('Welfare Tab Content')
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
  }
}