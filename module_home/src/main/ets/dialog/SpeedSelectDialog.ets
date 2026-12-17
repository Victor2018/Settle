/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SpeedSelectDialog
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 播放倍速选择底部弹窗
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { DialogHolder, lpx2fp } from 'lib_common'

/** 倍速选择弹窗参数 */
export class SpeedSelectDialogParams {
  /** 当前倍速文案，如 1.0X */
  speed: string
  /** 选择回调，返回选中倍速文案 */
  onSelect: (speed: string) => void

  constructor(speed: string, onSelect: (speed: string) => void) {
    this.speed = speed
    this.onSelect = onSelect
  }
}

@Component
struct SpeedSelectDialogContent {
  params: SpeedSelectDialogParams = new SpeedSelectDialogParams('1.0X', () => {
  })
  private readonly speeds: string[] = ['3.0X', '2.0X', '1.75X', '1.5X', '1.25X', '1.0X', '0.75X']
  @State selected: string = '1.0X'

  aboutToAppear(): void {
    this.selected = this.params.speed
  }

  build() {
    Column() {
      Row()
        .width($r('app.string.lpx_200'))
        .height($r('app.string.lpx_8'))
        .backgroundColor($r('app.color.color_F0F0F0'))
        .borderRadius($r('app.string.lpx_4'))

      Stack({ alignContent: Alignment.End }) {
        Text('倍速播放')
          .width(Constants.FULL_PARENT)
          .height($r('app.string.lpx_80'))
          .padding({ top: $r('app.string.lpx_22'), bottom: $r('app.string.lpx_22') })
          .fontSize(lpx2fp(32))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.color_333333'))
          .textAlign(TextAlign.Center)

        Image($r('app.media.ic_dlg_close'))
          .width($r('app.string.lpx_36'))
          .height($r('app.string.lpx_36'))
          .objectFit(ImageFit.Contain)
          .margin({ right: $r('app.string.lpx_20') })
          .onClick(() => {
            speedSelectDialog.close()
          })
      }
      .width(Constants.FULL_PARENT)
      .margin({ top: $r('app.string.lpx_20') })

      Column() {
        ForEach(this.speeds, (item: string) => {
          Row() {
            Text(item)
              .layoutWeight(1)
              .fontSize(lpx2fp(32))
              .fontColor($r('app.color.color_333333'))

            if (this.selected === item) {
              Image($r('app.media.ic_speed_checked'))
                .width($r('app.string.lpx_40'))
                .height($r('app.string.lpx_40'))
                .objectFit(ImageFit.Contain)
            }
          }
          .width(Constants.FULL_PARENT)
          .height($r('app.string.lpx_80'))
          .onClick(() => {
            this.selected = item
            this.params.onSelect(item)
            speedSelectDialog.close()
          })
        }, (item: string) => item)
      }
      .width(Constants.FULL_PARENT)
      .margin({ top: $r('app.string.lpx_20') })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
    .borderRadius({ topLeft: $r('app.string.lpx_24'), topRight: $r('app.string.lpx_24') })
    .padding({
      top: $r('app.string.lpx_20'),
      bottom: $r('app.string.lpx_50'),
      left: $r('app.string.lpx_24'),
      right: $r('app.string.lpx_24')
    })
    .alignItems(HorizontalAlign.Center)
  }
}

@Builder
function SpeedSelectDialogBuilder(params: SpeedSelectDialogParams) {
  SpeedSelectDialogContent({ params: params })
}

const speedSelectDialog = new DialogHolder<SpeedSelectDialogParams>(wrapBuilder(SpeedSelectDialogBuilder))
export default speedSelectDialog
