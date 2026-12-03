/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: MeHeader
 * Author: Victor
 * Date: 2026/11/30 20:10
 * Description: 我的 Tab 自定义标题栏：左侧门店切换入口，右侧消息 / 设置 / 客服热线。
 *              挂在 TabSpec.header 上替代默认 ToolBar，高度按 ToolBar 对齐
 *              （顶部避让 80lpx + 内容 118lpx），保证切 Tab 不跳动；
 *              图标全部取自本模块 media（Figma 3 倍图），不复用返回键
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { lpx2fp, lpx2vp, NavigationUtils, ToastUtils } from 'lib_common'

/** 供 entry 的 NEW_TABS 通过 wrapBuilder(MeHeaderView) 挂到 TabSpec.header 上 */
@Builder
export function MeHeaderView() {
  MeHeader()
}

@Component
export struct MeHeader {
  /** 未读消息数，0 时不显示角标 */
  @State msgCount: number = 99

  build() {
    Row() {
      // 图标 + 文案是同一视觉行，整块可点 → 一个 Text 承载
      Text() {
        Span(' 门店切换')
          .fontSize(lpx2fp(28))
          .fontColor($r('app.color.color_000000'))
      }
      .onClick(() => {
        NavigationUtils.goSelectCity()
      })

      Blank()

    }
    .width(Constants.FULL_PARENT)
    .height($r('app.string.lpx_198')) // 顶部避让 80 + 内容 118，与 ToolBar 等高
    .padding({
      left: $r('app.string.lpx_24'),
      right: $r('app.string.lpx_24'),
      top: $r('app.string.lpx_80')
    })
    .alignItems(VerticalAlign.Center)
  }
}
