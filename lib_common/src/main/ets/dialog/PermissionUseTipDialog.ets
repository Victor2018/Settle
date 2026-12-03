/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PermissionUseTipDialog
 * Author: Victor
 * Date: 2022/12/8 15:14
 * Description: 申请系统权限前的使用说明弹窗
 * -----------------------------------------------------------------
 */
import { LengthMetrics } from '@kit.ArkUI'
import { Constants } from 'lib_core_model'
import { lpx2fp } from '../utils/DesignShow'
import DialogHolder from '../utils/DialogHolder'

/** 权限说明弹窗参数 */
export class PermissionUseTipDialogParams {
  content: string
  cancel: () => void
  confirm: () => void

  constructor(content: string, cancel: () => void, confirm: () => void) {
    this.content = content
    this.cancel = cancel
    this.confirm = confirm
  }
}

/** 权限说明弹窗内容 */
@Component
struct PermissionUseTipDialogContent {
  params: PermissionUseTipDialogParams = new PermissionUseTipDialogParams('', () => {
  }, () => {
  })

  build() {
    Column() {
      Text('温馨提示')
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
        .lineSpacing(LengthMetrics.lpx(16))

      Row() {
        Text('不同意')
          .layoutWeight(1)
          .height(Constants.FULL_PARENT)
          .backgroundColor($r('app.color.color_F9F9FB'))
          .borderRadius($r('app.string.lpx_12'))
          .fontColor($r('app.color.color_1A1A1A'))
          .fontSize(lpx2fp(32))
          .textAlign(TextAlign.Center)
          .onClick(() => {
            permissionUseTipDialog.close()
            this.params.cancel()
          })

        Text('同意')
          .layoutWeight(1)
          .height(Constants.FULL_PARENT)
          .margin({left: $r('app.string.lpx_24')})
          .backgroundColor($r('app.color.color_FF5B15'))
          .borderRadius($r('app.string.lpx_12'))
          .fontColor($r('app.color.white'))
          .fontSize(lpx2fp(32))
          .textAlign(TextAlign.Center)
          .onClick(() => {
            permissionUseTipDialog.close()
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
function PermissionUseTipDialogBuilder(params: PermissionUseTipDialogParams) {
  PermissionUseTipDialogContent({ params: params })
}

// 打开、层级与节点释放都交给通用 DialogHolder，本文件只产出内容与参数
const permissionUseTipDialog =
  new DialogHolder<PermissionUseTipDialogParams>(wrapBuilder(PermissionUseTipDialogBuilder))
export default permissionUseTipDialog