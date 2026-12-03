/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PrivacyPolicyDialog
 * Author: Victor
 * Date: 2022/12/8 15:14
 * Description: 首启隐私政策弹窗（启动流程使用；与 PrivacyPolicyTipDialog 的区别是：
 *              本弹窗带「不同意即退出应用」的强约束，文案与按钮由 AppScope 字符串资源提供）
 * -----------------------------------------------------------------
 */
import { Constants, HtmlApi } from 'lib_core_model'
import { lpx2fp } from '../utils/DesignShow'
import NavigationUtils from '../utils/NavigationUtils'
import DialogHolder from '../utils/DialogHolder'

/** 弹窗回调参数：页面只关心「不同意」「同意」两件事 */
export class PrivacyPolicyDialogParams {
  cancel: () => void
  confirm: () => void

  constructor(cancel: () => void, confirm: () => void) {
    this.cancel = cancel
    this.confirm = confirm
  }
}

/** 弹窗内容：按钮先关闭弹窗再回调页面，层级与节点释放由 DialogHolder 负责 */
@Component
struct PrivacyPolicyDialogContent {
  params: PrivacyPolicyDialogParams = new PrivacyPolicyDialogParams(() => {
  }, () => {
  })

  build() {
    Column() {
      Text($r('app.string.kind_tip'))
        .width(Constants.FULL_PARENT)
        .height($r('app.string.lpx_92'))
        .fontColor($r('app.color.color_1A1A1A'))
        .fontSize(lpx2fp(36))
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)

      Text($r('app.string.privacy_policy_content'))
        .fontSize(lpx2fp(28))
        .fontColor($r('app.color.color_8B8D98'))
        .width(Constants.FULL_PARENT)

      Text() {
        Span($r('app.string.privacy_tip'))
          .fontColor($r('app.color.color_8B8D98'))
          .fontSize(lpx2fp(28))

        Span($r('app.string.user_services_agreement'))
          .fontColor($r('app.color.color_EB4F3A'))
          .fontSize(lpx2fp(28))
          .onClick(() => {
            NavigationUtils.goWebPage($r('app.string.user_services_agreement'), HtmlApi.USER_SERVICES_AGREEMENT)
          })

        Span($r('app.string.and'))
          .fontColor($r('app.color.color_333333'))
          .fontSize(lpx2fp(28))

        Span($r('app.string.privacy_policy'))
          .fontColor($r('app.color.color_EB4F3A'))
          .fontSize(lpx2fp(28))
          .onClick(() => {
            NavigationUtils.goWebPage($r('app.string.privacy_policy'), HtmlApi.PRIVACY_POLICY)
          })
      }
      .width(Constants.FULL_PARENT)
      .margin({ top: $r('app.string.lpx_20') })

      Row() {
        Text($r('app.string.disagree'))
          .fancy()
          .layoutWeight(1)
          .fontColor($r('app.color.color_1A1A1A'))
          .backgroundColor($r('app.color.color_F9F9FB'))
          .onClick(() => {
            privacyPolicyDialog.close()
            this.params.cancel()
          })

        Text($r('app.string.agree'))
          .fancy()
          .layoutWeight(1)
          .fontColor($r('app.color.white'))
          .backgroundColor($r('app.color.color_FF3C00'))
          .margin({ left: $r('app.string.lpx_16') })
          .onClick(() => {
            privacyPolicyDialog.close()
            this.params.confirm()
          })
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_76'))
      .justifyContent(FlexAlign.Center)
      .margin({ top: $r('app.string.lpx_40') })
    }
    .width('80%')
    .borderRadius($r('app.string.lpx_20'))
    .backgroundColor($r('app.color.white'))
    .padding({
      bottom: $r('app.string.lpx_28'),
      left: $r('app.string.lpx_28'),
      right: $r('app.string.lpx_28')
    })
  }
}

@Builder
function PrivacyPolicyDialogBuilder(params: PrivacyPolicyDialogParams) {
  PrivacyPolicyDialogContent({ params: params })
}

// 打开、层级与节点释放都交给通用 DialogHolder；需要随页面一起被覆盖时，页面 show() 时传
// { uiContext: this.getUIContext(), ownerNavId: this.mNavDestinationId }
const privacyPolicyDialog = new DialogHolder<PrivacyPolicyDialogParams>(wrapBuilder(PrivacyPolicyDialogBuilder))

export default privacyPolicyDialog

// Common text styles.
@Extend(Text)
function fancy() {
  .height(Constants.FULL_PARENT)
  .fontSize(lpx2fp(28))
  .textAlign(TextAlign.Center)
  .fontWeight(FontWeight.Medium)
  .borderRadius($r('app.string.lpx_18'))
}