/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WelfareRedPkgCell
 * Author: Victor
 * Date: 2026/12/17 14:00
 * Description: 福利红包格：红包底图、金币图标、可领金额与领取日文案
 * -----------------------------------------------------------------
 */
import { lpx2fp } from 'lib_common'

@Component
export default struct WelfareRedPkgCell {
  /** 新人福利使用小尺寸红包，每日福利使用大尺寸红包 */
  @Prop compact: boolean = true
  /** 红包内展示的金额文案 */
  @Prop coinValue: string = ''
  /** 小尺寸红包下方展示的日期文案 */
  @Prop dayLabel: string = ''
  /** 每日福利首格使用小一号数字 */
  @Prop smallFont: boolean = false

  private packetWidth(): Resource {
    return this.compact ? $r('app.string.lpx_90') : $r('app.string.lpx_120')
  }

  private packetHeight(): Resource {
    return this.compact ? $r('app.string.lpx_120') : $r('app.string.lpx_160')
  }

  private iconBottomMargin(): Resource {
    return this.compact ? $r('app.string.lpx_30') : $r('app.string.lpx_46')
  }

  private valueHeight(): Resource {
    return this.compact ? $r('app.string.lpx_60') : $r('app.string.lpx_100')
  }

  private valueFontSize(): number {
    if (this.smallFont) {
      return lpx2fp(36)
    }
    return this.compact ? lpx2fp(32) : lpx2fp(42)
  }

  build() {
    Column() {
      Stack({ alignContent: Alignment.Top }) {
        Stack({ alignContent: Alignment.Bottom }) {
          Image($r('app.media.img_red_pkg'))
            .width(this.packetWidth())
            .height(this.packetHeight())
            .objectFit(ImageFit.Cover)

          Image($r('app.media.ic_red_pkg_icon'))
            .width($r('app.string.lpx_32'))
            .height($r('app.string.lpx_32'))
            .objectFit(ImageFit.Contain)
            .margin({ bottom: this.iconBottomMargin() })
        }
        .width(this.packetWidth())
        .height(this.packetHeight())

        Text(this.coinValue)
          .width(this.packetWidth())
          .height(this.valueHeight())
          .maxLines(1)
          .textAlign(TextAlign.Center)
          .fontSize(this.valueFontSize())
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.white'))
      }
      .width(this.packetWidth())
      .height(this.packetHeight())

      if (this.compact) {
        Text(this.dayLabel)
          .width($r('app.string.lpx_90'))
          .margin({ top: $r('app.string.lpx_10') })
          .textAlign(TextAlign.Center)
          .fontSize(lpx2fp(24))
          .fontColor($r('app.color.color_999999'))
      }
    }
    .padding({
      left: $r('app.string.lpx_10'),
      right: $r('app.string.lpx_10')
    })
  }
}
