/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: CancelAccountTipDialog
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 注销账号二次确认弹窗：提示注销后不可再观看已购短剧
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { DialogHolder, lpx2fp } from 'lib_common'

/** 注销账号确认弹窗参数 */
export class CancelAccountTipDialogParams {
  /** 确认注销回调 */
  onConfirm: () => void

  constructor(onConfirm: () => void) {
    this.onConfirm = onConfirm
  }
}

@Component
struct CancelAccountTipDialogContent {
  params: CancelAccountTipDialogParams = new CancelAccountTipDialogParams(() => {
  })

  build() {
    Column() {
      Text() {
        ImageSpan($r('app.media.ic_modify_phone_exist'))
          .width($r('app.string.lpx_42'))
          .height($r('app.string.lpx_42'))
          .verticalAlign(ImageSpanAlignment.CENTER)
          .margin({ right: $r('app.string.lpx_16') })
        Span('注销账号')
          .fontSize(lpx2fp(32))
          .fontColor($r('app.color.color_333333'))
      }
      .width(Constants.FULL_PARENT)
      .textAlign(TextAlign.Center)

      Text('注销账号后将不可再观看已购买短剧，请谨慎操作！确定注销账号吗？')
        .width(Constants.FULL_PARENT)
        .margin({ top: $r('app.string.lpx_40') })
        .textAlign(TextAlign.Center)
        .fontSize(lpx2fp(28))
        .fontColor($r('app.color.color_333333'))

      Row() {
        Text('确定')
          .layoutWeight(1)
          .height(Constants.FULL_PARENT)
          .textAlign(TextAlign.Center)
          .fontSize(lpx2fp(32))
          .fontColor($r('app.color.color_777777'))
          .backgroundColor($r('app.color.color_EAEAEA'))
          .borderRadius($r('app.string.lpx_16'))
          .onClick(() => {
            cancelAccountTipDialog.close()
            this.params.onConfirm()
          })

        Text('取消')
          .layoutWeight(1)
          .height(Constants.FULL_PARENT)
          .margin({ left: $r('app.string.lpx_22') })
          .textAlign(TextAlign.Center)
          .fontSize(lpx2fp(32))
          .fontColor($r('app.color.white'))
          .backgroundColor($r('app.color.color_EB4F3A'))
          .borderRadius($r('app.string.lpx_16'))
          .onClick(() => {
            cancelAccountTipDialog.close()
          })
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_80'))
      .margin({ top: $r('app.string.lpx_40') })
    }
    .width('85%')
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_16'))
    .padding({
      top: $r('app.string.lpx_32'),
      bottom: $r('app.string.lpx_32'),
      left: $r('app.string.lpx_20'),
      right: $r('app.string.lpx_20')
    })
  }
}

@Builder
function CancelAccountTipDialogBuilder(params: CancelAccountTipDialogParams) {
  CancelAccountTipDialogContent({ params: params })
}

const cancelAccountTipDialog = new DialogHolder<CancelAccountTipDialogParams>(wrapBuilder(CancelAccountTipDialogBuilder))
export default cancelAccountTipDialog
