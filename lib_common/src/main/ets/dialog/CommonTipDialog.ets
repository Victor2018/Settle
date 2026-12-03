/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: CommonTipDialog
 * Author: Victor
 * Date: 2022/12/8 15:14
 * Description: 通用单按钮提示弹窗
 * -----------------------------------------------------------------
 */
import { LengthMetrics } from '@kit.ArkUI'
import { Constants } from 'lib_core_model'
import { lpx2fp } from '../utils/DesignShow'
import DialogHolder from '../utils/DialogHolder'

/** 提示弹窗参数 */
export class CommonTipDialogParams {
  title: string
  content: string
  confirmText: string
  confirm: () => void

  constructor(title: string, content: string, confirmText: string, confirm: () => void) {
    this.title = title
    this.content = content
    this.confirmText = confirmText
    this.confirm = confirm
  }
}

/** 提示弹窗内容 */
@Component
struct CommonTipDialogContent {
  params: CommonTipDialogParams = new CommonTipDialogParams('', '', '', () => {
  })

  build() {
    Column() {
      Text(this.params.title)
        .width(Constants.FULL_PARENT)
        .fontColor($r('app.color.color_1A1A1A'))
        .fontSize(lpx2fp(36))
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)

      Text(this.params.content)
        .width(Constants.FULL_PARENT)
        .margin({top : $r('app.string.lpx_16')})
        .fontColor($r('app.color.color_4B4B4B'))
        .fontSize(lpx2fp(28))
        .textAlign(TextAlign.Center)
        .lineSpacing(LengthMetrics.lpx(4))

      Text(this.params.confirmText)
        .width(Constants.FULL_PARENT)
        .height($r('app.string.lpx_80'))
        .margin({top : $r('app.string.lpx_48')})
        .backgroundColor($r('app.color.color_FF5B15'))
        .borderRadius($r('app.string.lpx_12'))
        .fontColor($r('app.color.white'))
        .fontSize(lpx2fp(32))
        .textAlign(TextAlign.Center)
        .onClick(() => {
          commonTipDialog.close()
          this.params.confirm()
        })
    }
    .width('80%')
    .borderRadius($r('app.string.lpx_24'))
    .backgroundColor($r('app.color.white'))
    .padding($r('app.string.lpx_48'))
  }
}

@Builder
function CommonTipDialogBuilder(params: CommonTipDialogParams) {
  CommonTipDialogContent({ params: params })
}

// 打开、层级与节点释放都交给通用 DialogHolder，本文件只产出内容与参数
const commonTipDialog = new DialogHolder<CommonTipDialogParams>(wrapBuilder(CommonTipDialogBuilder))
export default commonTipDialog