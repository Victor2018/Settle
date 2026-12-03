/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PrivacyPolicyTipDialog
 * Author: Victor
 * Date: 2022/12/8 15:14
 * Description: 服务协议与隐私政策提示弹窗
 * -----------------------------------------------------------------
 */
import { Constants, HtmlApi } from 'lib_core_model'
import { lpx2fp } from '../utils/DesignShow'
import NavigationUtils from '../utils/NavigationUtils'
import DialogHolder from '../utils/DialogHolder'

/** 服务协议与隐私政策弹窗参数：页面只关心「取消」「确认」两件事 */
export class PrivacyPolicyTipDialogParams {
  cancel: () => void
  confirm: () => void

  constructor(cancel: () => void, confirm: () => void) {
    this.cancel = cancel
    this.confirm = confirm
  }
}

/** 协议弹窗内容 */
@Component
struct PrivacyPolicyTipDialogContent {
  params: PrivacyPolicyTipDialogParams = new PrivacyPolicyTipDialogParams(() => {
  }, () => {
  })

  build() {
    Column() {
      Text('服务协议与隐私政策')
        .width(Constants.FULL_PARENT)
        .fontColor($r('app.color.color_1A1A1A'))
        .fontSize(lpx2fp(36))
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)

      Text('为了更好的保障你的权益，请仔细阅读并同意')
        .width(Constants.FULL_PARENT)
        .fontColor($r('app.color.color_777777'))
        .fontSize(lpx2fp(28))
        .textAlign(TextAlign.Center)
        .margin({ top: $r('app.string.lpx_32') })

      Text() {
        Span('优大集掌柜')
          .fontColor($r('app.color.color_777777'))
          .fontSize(lpx2fp(28))
        Span('《服务协议》')
          .fontColor($r('app.color.color_FF3C00'))
          .fontSize(lpx2fp(28))
          .onClick(() => {
            NavigationUtils.goWebPage('服务协议', HtmlApi.USER_SERVICES_AGREEMENT)
          })
        Span('和')
          .fontColor($r('app.color.color_777777'))
          .fontSize(lpx2fp(28))
        Span('《隐私协议》')
          .fontColor($r('app.color.color_FF3C00'))
          .fontSize(lpx2fp(28))
          .onClick(() => {
            NavigationUtils.goWebPage('隐私协议', HtmlApi.PRIVACY_POLICY)
          })
      }
      .margin({ top: $r('app.string.lpx_24') })

      Row() {
        Text('取消')
          .layoutWeight(1)
          .height(Constants.FULL_PARENT)
          .backgroundColor($r('app.color.color_F9F9FB'))
          .borderRadius($r('app.string.lpx_12'))
          .fontColor($r('app.color.color_1A1A1A'))
          .fontSize(lpx2fp(32))
          .textAlign(TextAlign.Center)
          .onClick(() => {
            privacyPolicyTipDialog.close()
            this.params.cancel()
          })

        Text('确认')
          .layoutWeight(1)
          .height(Constants.FULL_PARENT)
          .margin({ left: $r('app.string.lpx_24') })
          .backgroundColor($r('app.color.color_FF5B15'))
          .borderRadius($r('app.string.lpx_12'))
          .fontColor($r('app.color.white'))
          .fontSize(lpx2fp(32))
          .textAlign(TextAlign.Center)
          .onClick(() => {
            privacyPolicyTipDialog.close()
            this.params.confirm()
          })

      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_80'))
      .borderRadius($r('app.string.lpx_12'))
      .backgroundColor($r('app.color.white'))
      .margin({ top: $r('app.string.lpx_48') })
    }
    .width('90%')
    .borderRadius($r('app.string.lpx_20'))
    .backgroundColor($r('app.color.white'))
    .padding({
      top: $r('app.string.lpx_64'),
      bottom: $r('app.string.lpx_48'),
      left: $r('app.string.lpx_48'),
      right: $r('app.string.lpx_48'),
    })
  }
}

@Builder
function PrivacyPolicyTipDialogBuilder(params: PrivacyPolicyTipDialogParams) {
  PrivacyPolicyTipDialogContent({ params: params })
}

// 打开、层级与节点释放都交给通用 DialogHolder；需要随页面一起被覆盖时，页面 show() 时传
// { uiContext: this.getUIContext(), ownerNavId: this.mNavDestinationId }
const privacyPolicyTipDialog =
  new DialogHolder<PrivacyPolicyTipDialogParams>(wrapBuilder(PrivacyPolicyTipDialogBuilder))
export default privacyPolicyTipDialog