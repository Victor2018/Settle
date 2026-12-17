/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WelfareSectionTitle
 * Author: Victor
 * Date: 2026/12/17 14:00
 * Description: 福利卡片分组标题：橙色竖条与标题文案
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { lpx2fp } from 'lib_common'

@Component
export default struct WelfareSectionTitle {
  @Prop sectionTitle: string = ''

  build() {
    Row() {
      Row() {
      }
      .width($r('app.string.lpx_8'))
      .height($r('app.string.lpx_28'))
      .backgroundColor($r('app.color.color_FF5722'))
      .borderRadius($r('app.string.lpx_4'))

      Text(this.sectionTitle)
        .fontSize(lpx2fp(36))
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.color_333333'))
        .margin({ left: $r('app.string.lpx_8') })
    }
    .width(Constants.FULL_PARENT)
    .height($r('app.string.lpx_80'))
    .alignItems(VerticalAlign.Center)
  }
}
