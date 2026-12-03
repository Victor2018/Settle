/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: CommonConfirmDialog
 * Author: Victor
 * Date: 2022/12/8 15:14
 * Description: 通用双按钮确认弹窗
 * -----------------------------------------------------------------
 */
import { LengthMetrics } from '@kit.ArkUI'
import { Constants } from 'lib_core_model'
import { lpx2fp } from '../utils/DesignShow'
import DialogHolder from '../utils/DialogHolder'

/** 确认弹窗参数 */
export class CommonConfirmDialogParams {
  title: string
  content: string
  confirmText: string
  cancelText: string
  cancel: () => void
  confirm: () => void

  constructor(title: string, content: string, confirmText: string, cancelText: string,
    cancel: () => void, confirm: () => void) {
    this.title = title
    this.content = content
    this.confirmText = confirmText
    this.cancelText = cancelText
    this.cancel = cancel
    this.confirm = confirm
  }
}

/** 确认弹窗内容 */
@Component
struct CommonConfirmDialogContent {
  params: CommonConfirmDialogParams = new CommonConfirmDialogParams('', '', '', '', () => {
  }, () => {
  })

  build() {
    Column() {
      Text(this.params.title)
        .width(Constants.FULL_PARENT)
        .fontColor($r('app.color.color_1A1A1A'))
        .fontSize(lpx2fp(36))
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)

      Divider().height($r('app.string.lpx_1')).strokeWidth(`${$r('app.string.lpx_1')}`).color($r('app.color.color_EFEFEF'))

      Text(this.params.content)
        .width(Constants.FULL_PARENT)
        .margin({ top: $r('app.string.lpx_32') })
        .fontColor($r('app.color.color_60646C'))
        .fontSize(lpx2fp(32))
        .textAlign(TextAlign.Center)
        .lineSpacing(LengthMetrics.lpx(16))

      Row() {
        Text(this.params.cancelText)
          .layoutWeight(1)
          .height(Constants.FULL_PARENT)
          .backgroundColor($r('app.color.color_F9F9FB'))
          .borderRadius($r('app.string.lpx_12'))
          .fontColor($r('app.color.color_1A1A1A'))
          .fontSize(lpx2fp(32))
          .textAlign(TextAlign.Center)
          .onClick(() => {
            commonConfirmDialog.close()
            this.params.cancel()
          })

        Text(this.params.confirmText)
          .layoutWeight(1)
          .height(Constants.FULL_PARENT)
          .margin({left: $r('app.string.lpx_24')})
          .backgroundColor($r('app.color.color_FF5B15'))
          .borderRadius($r('app.string.lpx_12'))
          .fontColor($r('app.color.white'))
          .fontSize(lpx2fp(32))
          .textAlign(TextAlign.Center)
          .onClick(() => {
            commonConfirmDialog.close()
            this.params.confirm()
          })
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_80'))
      .margin({ top: $r('app.string.lpx_48') })
    }
    .width('90%')
    .borderRadius($r('app.string.lpx_24'))
    .backgroundColor($r('app.color.white'))
    .padding($r('app.string.lpx_48'))
  }
}

@Builder
function CommonConfirmDialogBuilder(params: CommonConfirmDialogParams) {
  CommonConfirmDialogContent({ params: params })
}

// 打开、层级与节点释放都交给通用 DialogHolder，本文件只产出内容与参数
const commonConfirmDialog = new DialogHolder<CommonConfirmDialogParams>(wrapBuilder(CommonConfirmDialogBuilder))
export default commonConfirmDialog