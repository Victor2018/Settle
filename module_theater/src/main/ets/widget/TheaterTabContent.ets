/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterTabContent
 * Author: Victor
 * Date: 2024/06/24 15:37
 * Description: 剧场 Tab 的内容区。工具栏、底色由 lib_common 的 BottomTabHost
 *              按 TabSpec 配置统一渲染，这里只放购物车自身内容。
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'

/** 供 entry 的 NEW_TABS 通过 wrapBuilder(ShoppingTabView) 挂到 Tab 配置上 */
@Builder
export function TheaterTabView() {
  TheaterTabContent()
}

@Preview
@Component
export struct TheaterTabContent {
  build() {
    Column() {
      Text('Theater Tab Content')
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
  }
}