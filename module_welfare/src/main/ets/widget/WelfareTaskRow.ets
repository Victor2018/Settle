/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WelfareTaskRow
 * Author: Victor
 * Date: 2026/12/17 14:00
 * Description: 福利任务行：标题与奖励值、说明文案、右侧操作按钮
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { lpx2fp } from 'lib_common'

@Component
export default struct WelfareTaskRow {
  @Prop taskTitle: string = ''
  /** 奖励值前的货币或金币图标 */
  @Prop valueIcon: Resource = $r('app.media.ic_welfare_coin')
  @Prop valueText: string = ''
  @Prop valueColor: Resource = $r('app.color.color_FF5722')
  @Prop taskTip: string = ''
  @Prop actionText: string = ''
  /** 实心按钮为 true，描边按钮为 false */
  @Prop actionFilled: boolean = false
  onAction: () => void = () => {}

  build() {
    Row() {
      Column() {
        Text() {
          Span(this.taskTitle)
            .fontSize(lpx2fp(28))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.color_333333'))
          ImageSpan(this.valueIcon)
            .width($r('app.string.lpx_48'))
            .height($r('app.string.lpx_48'))
            .verticalAlign(ImageSpanAlignment.CENTER)
            .margin({
              left: $r('app.string.lpx_10'),
              right: $r('app.string.lpx_5')
            })
          Span(this.valueText)
            .fontSize(lpx2fp(28))
            .fontColor(this.valueColor)
        }

        Text(this.taskTip)
          .fontSize(lpx2fp(20))
          .fontColor($r('app.color.color_999999'))
          .margin({ top: $r('app.string.lpx_10') })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text(this.actionText)
        .width($r('app.string.lpx_140'))
        .padding({
          top: $r('app.string.lpx_8'),
          bottom: $r('app.string.lpx_8')
        })
        .textAlign(TextAlign.Center)
        .fontSize(lpx2fp(28))
        .fontColor(this.actionFilled ? $r('app.color.white') : $r('app.color.color_FF5722'))
        .backgroundColor(this.actionFilled ? $r('app.color.color_FF5722') : $r('app.color.transparent'))
        .borderRadius($r('app.string.lpx_12'))
        .border({
          width: this.actionFilled ? 0 : $r('app.string.lpx_2'),
          color: $r('app.color.color_33FF5722')
        })
        .margin({ left: $r('app.string.lpx_20') })
        .onClick(() => {
          this.onAction()
        })
    }
    .width(Constants.FULL_PARENT)
    .padding({ left: $r('app.string.lpx_16') })
    .margin({ top: $r('app.string.lpx_20') })
    .alignItems(VerticalAlign.Center)
  }
}
