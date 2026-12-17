/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AccountSettingPage
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 账号设置页：修改登录手机号（脱敏展示）与注销账号
 * -----------------------------------------------------------------
 */
import { AppModule, Constants, Logger, RouterModule, UserInfo } from 'lib_core_model'
import { DialogShowOptions, PhoneUtil, ToastUtils, ToolBar, WindowUtil } from 'lib_common'
import SettingCell from '../widget/SettingCell'
import ModifyBindPhoneDialog, { ModifyBindPhoneDialogParams } from '../dialog/ModifyBindPhoneDialog'
import CancelAccountTipDialog, { CancelAccountTipDialogParams } from '../dialog/CancelAccountTipDialog'

/** 供 module_me 的 router_map.json 注册（buildFunction 必须与此处同名） */
@Builder
export function AccountSettingPageBuilder(name: string, param: Object) {
  AccountSettingPage()
}

@Component
export struct AccountSettingPage {
  navPathStack = RouterModule.get().navStack
  private TAG = 'AccountSettingPage'
  private readonly mNavDestinationId: string = 'account_setting_nav_destination'
  @State phoneText: string = ''

  aboutToAppear(): void {
    WindowUtil.getInstance()?.setSystemBarContentColor(false)
  }

  /** 弹窗挂到本页层级，底部协议弹窗与居中确认弹窗按场景指定弹出位置 */
  private dialogOptions(alignment: DialogAlignment): DialogShowOptions {
    return {
      uiContext: this.getUIContext(),
      ownerNavId: this.mNavDestinationId,
      alignment: alignment,
      autoCancel: false
    }
  }

  private loadPhone(): void {
    AppModule.getUserInfo().then((info: UserInfo) => {
      const phone: string = info.phone ?? ''
      this.phoneText = phone.length > 0 ? (PhoneUtil.blurPhone(phone) ?? '') : ''
    }).catch((err: Object) => {
      Logger.error(this.TAG, `loadPhone failed: ${JSON.stringify(err)}`)
    })
  }

  private openBindPhoneDialog(): void {
    ModifyBindPhoneDialog.show(new ModifyBindPhoneDialogParams(() => {
      ToastUtils.show('修改手机号功能开发中')
    }), this.dialogOptions(DialogAlignment.Bottom))
  }

  private openCancelAccountDialog(): void {
    CancelAccountTipDialog.show(new CancelAccountTipDialogParams(() => {
      ToastUtils.show('注销账号功能开发中')
    }), this.dialogOptions(DialogAlignment.Center))
  }

  build() {
    NavDestination() {
      Column() {
        ToolBar({
          title: '账号设置',
          titleFontColor: $r('app.color.color_333333'),
          titleBackgroundColor: $r('app.color.white'),
          shadowColor: $r('app.color.transparent')
        })

        Column() {
          Column() {
            SettingCell({
              title: '修改登录手机号',
              note: this.phoneText,
              onCellClick: () => {
                this.openBindPhoneDialog()
              }
            })
          }
          .width(Constants.FULL_PARENT)
          .margin({ top: $r('app.string.lpx_32') })

          Column() {
            SettingCell({
              title: '注销账号',
              onCellClick: () => {
                this.openCancelAccountDialog()
              }
            })
          }
          .width(Constants.FULL_PARENT)
          .margin({ top: $r('app.string.lpx_32') })
        }
        .width(Constants.FULL_PARENT)
        .layoutWeight(1)
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .backgroundColor($r('app.color.color_F5F5F5'))
    }
    .id(this.mNavDestinationId)
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack
      this.loadPhone()
    })
    .onShown(() => {
      this.loadPhone()
    })
  }
}
