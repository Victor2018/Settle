/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: RecommendCloseDialog
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 关闭个性化推荐确认底部弹窗
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { DialogHolder, lpx2fp } from 'lib_common'

/** 关闭个性化推荐弹窗参数 */
export class RecommendCloseDialogParams {
  /** 确认关闭回调 */
  onConfirm: () => void

  constructor(onConfirm: () => void) {
    this.onConfirm = onConfirm
  }
}

@Component
struct RecommendCloseDialogContent {
  params: RecommendCloseDialogParams = new RecommendCloseDialogParams(() => {
  })

  build() {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Text('关闭个性化推荐')
          .width(Constants.FULL_PARENT)
          .height($r('app.string.lpx_128'))
          .textAlign(TextAlign.Center)
          .fontSize(lpx2fp(40))
          .fontColor($r('app.color.color_333333'))

        Image($r('app.media.ic_dlg_close'))
          .width($r('app.string.lpx_72'))
          .height($r('app.string.lpx_72'))
          .padding($r('app.string.lpx_10'))
          .objectFit(ImageFit.Contain)
          .margin({
            top: $r('app.string.lpx_28'),
            right: $r('app.string.lpx_12')
          })
          .onClick(() => {
            recommendCloseDialog.close()
          })
      }
      .width(Constants.FULL_PARENT)

      Text('关闭后，将无法看到个性化推荐内容，可能会影响您的阅读体验。')
        .width(Constants.FULL_PARENT)
        .padding({
          left: $r('app.string.lpx_32'),
          right: $r('app.string.lpx_32')
        })
        .fontSize(lpx2fp(28))
        .fontColor($r('app.color.color_333333'))

      Row() {
        Text('确认关闭')
          .layoutWeight(1)
          .height(Constants.FULL_PARENT)
          .textAlign(TextAlign.Center)
          .fontSize(lpx2fp(28))
          .fontColor($r('app.color.color_333333'))
          .backgroundColor($r('app.color.color_F5F5F5'))
          .borderRadius($r('app.string.lpx_16'))
          .onClick(() => {
            recommendCloseDialog.close()
            this.params.onConfirm()
          })

        Text('我再想想')
          .layoutWeight(1)
          .height(Constants.FULL_PARENT)
          .margin({ left: $r('app.string.lpx_26') })
          .textAlign(TextAlign.Center)
          .fontSize(lpx2fp(28))
          .fontColor($r('app.color.white'))
          .borderRadius($r('app.string.lpx_16'))
          .linearGradient({
            direction: GradientDirection.Right,
            colors: [[$r('app.color.color_FC6D38'), 0.0], [$r('app.color.color_F12E29'), 1.0]]
          })
          .onClick(() => {
            recommendCloseDialog.close()
          })
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_80'))
      .margin({ top: $r('app.string.lpx_176') })
      .padding({
        left: $r('app.string.lpx_32'),
        right: $r('app.string.lpx_32')
      })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
    .borderRadius({ topLeft: $r('app.string.lpx_20'), topRight: $r('app.string.lpx_20') })
    .padding({ bottom: $r('app.string.lpx_40') })
  }
}

@Builder
function RecommendCloseDialogBuilder(params: RecommendCloseDialogParams) {
  RecommendCloseDialogContent({ params: params })
}

const recommendCloseDialog = new DialogHolder<RecommendCloseDialogParams>(wrapBuilder(RecommendCloseDialogBuilder))
export default recommendCloseDialog
