/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PrivacySettingPage
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 隐私设置页：个性化推荐开关与关闭二次确认弹窗
 * -----------------------------------------------------------------
 */
import { Constants, PreferenceUtil, RouterModule } from 'lib_core_model'
import { DialogShowOptions, lpx2fp, ToolBar, WindowUtil } from 'lib_common'
import RecommendCloseDialog, { RecommendCloseDialogParams } from '../dialog/RecommendCloseDialog'

/** 供 module_me 的 router_map.json 注册（buildFunction 必须与此处同名） */
@Builder
export function PrivacySettingPageBuilder(name: string, param: Object) {
  PrivacySettingPage()
}

@Component
export struct PrivacySettingPage {
  navPathStack = RouterModule.get().navStack
  private TAG = 'PrivacySettingPage'
  private readonly mNavDestinationId: string = 'privacy_setting_nav_destination'
  private readonly RECOMMEND_KEY: string = 'IS_RECOMMEND_OPEN'
  @State recommendOpen: boolean = true

  aboutToAppear(): void {
    WindowUtil.getInstance()?.setSystemBarContentColor(false)
  }

  private dialogOptions(): DialogShowOptions {
    return {
      uiContext: this.getUIContext(),
      ownerNavId: this.mNavDestinationId,
      alignment: DialogAlignment.Bottom,
      autoCancel: false
    }
  }

  /** 读取个性化推荐开关状态，默认开启 */
  private loadRecommendState(): void {
    PreferenceUtil.getBoolean(this.RECOMMEND_KEY, true).then((isOpen: boolean) => {
      this.recommendOpen = isOpen
    })
  }

  /** 更新开关状态并持久化 */
  private updateRecommendState(isOpen: boolean): void {
    this.recommendOpen = isOpen
    PreferenceUtil.put(this.RECOMMEND_KEY, isOpen)
  }

  private onCardClick(): void {
    if (!this.recommendOpen) {
      this.updateRecommendState(true)
      return
    }
    RecommendCloseDialog.show(new RecommendCloseDialogParams(() => {
      this.updateRecommendState(false)
    }), this.dialogOptions())
  }

  build() {
    NavDestination() {
      Column() {
        ToolBar({
          title: '隐私设置',
          titleFontColor: $r('app.color.color_333333'),
          titleBackgroundColor: $r('app.color.white'),
          shadowColor: $r('app.color.transparent')
        })

        Row() {
          Column() {
            Text('个性化推荐')
              .width(Constants.FULL_PARENT)
              .fontSize(lpx2fp(28))
              .fontColor($r('app.color.color_333333'))

            Text('向我推荐适合我的个性化内容')
              .width(Constants.FULL_PARENT)
              .margin({ top: $r('app.string.lpx_18') })
              .fontSize(lpx2fp(24))
              .fontColor($r('app.color.color_777777'))
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Toggle({ type: ToggleType.Switch, isOn: this.recommendOpen })
            .selectedColor($r('app.color.color_FF5722'))
            .margin({ left: $r('app.string.lpx_20') })
            .hitTestBehavior(HitTestMode.None)
        }
        .width(Constants.FULL_PARENT)
        .height($r('app.string.lpx_156'))
        .padding({
          top: $r('app.string.lpx_32'),
          bottom: $r('app.string.lpx_32'),
          left: $r('app.string.lpx_20'),
          right: $r('app.string.lpx_32')
        })
        .margin({
          top: $r('app.string.lpx_32')
        })
        .backgroundColor($r('app.color.white'))
        .borderRadius($r('app.string.lpx_16'))
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          this.onCardClick()
        })

        Blank()
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .padding({
        left: $r('app.string.lpx_32'),
        right: $r('app.string.lpx_32')
      })
      .backgroundColor($r('app.color.color_F5F5F5'))
    }
    .id(this.mNavDestinationId)
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack
      this.loadRecommendState()
    })
    .onShown(() => {
      this.loadRecommendState()
    })
  }
}
