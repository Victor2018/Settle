/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AboutUsPage
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 关于我们页：应用标识与版本号、协议与隐私入口、版本更新及备案信息
 * -----------------------------------------------------------------
 */
import { Constants, DramaHtmlApi, RouterModule } from 'lib_core_model'
import { AppUtil, lpx2fp, NavigationUtils, ToastUtils, ToolBar, WindowUtil } from 'lib_common'

/** 供 module_me 的 router_map.json 注册（buildFunction 必须与此处同名） */
@Builder
export function AboutUsPageBuilder(name: string, param: Object) {
  AboutUsPage()
}

@Component
export struct AboutUsPage {
  navPathStack = RouterModule.get().navStack
  private TAG = 'AboutUsPage'
  @State versionName: string = ''

  aboutToAppear(): void {
    WindowUtil.getInstance()?.setSystemBarContentColor(false)
    AppUtil.getAppBundleInfo((bundleName?: string, versionName?: string, versionCode?: number) => {
      if (versionName !== undefined && versionName.length > 0) {
        this.versionName = versionName
      }
    })
  }

  private nowYear(): number {
    return new Date().getFullYear()
  }

  private onEntryClick(key: string): void {
    if (key === 'agreement') {
      NavigationUtils.goWebPage('用户服务协议', DramaHtmlApi.USER_SERVICES_AGREEMENT)
      return
    }
    if (key === 'about') {
      NavigationUtils.goWebPage('关于暮屿', DramaHtmlApi.ABOUT_US)
      return
    }
    if (key === 'privacy') {
      NavigationUtils.goWebPage('隐私协议', DramaHtmlApi.PRIVACY_POLICY)
      return
    }
    ToastUtils.show('当前已是最新版本')
  }

  build() {
    NavDestination() {
      Column() {
        ToolBar({
          title: '关于我们',
          titleFontColor: $r('app.color.color_333333'),
          titleBackgroundColor: $r('app.color.white'),
          shadowColor: $r('app.color.transparent')
        })

        Scroll() {
          Column() {
            Image($r('app.media.ic_splash_logo'))
              .width($r('app.string.lpx_192'))
              .height($r('app.string.lpx_192'))
              .objectFit(ImageFit.Contain)
              .margin({ top: $r('app.string.lpx_88') })

            Text('暮屿')
              .fontSize(lpx2fp(36))
              .fontColor($r('app.color.color_333333'))
              .margin({ top: $r('app.string.lpx_20') })

            Text(`Version ${this.versionName.length > 0 ? this.versionName : '1.0.0'}`)
              .fontSize(lpx2fp(36))
              .fontColor($r('app.color.color_333333'))
              .margin({ top: $r('app.string.lpx_8') })

            this.AboutEntry('用户服务协议', 'agreement')
            this.AboutEntry('关于暮屿', 'about')
            this.AboutEntry('隐私协议', 'privacy')
            this.AboutEntry('版本更新', 'update')
          }
          .width(Constants.FULL_PARENT)
          .alignItems(HorizontalAlign.Center)
          .padding({ bottom: $r('app.string.lpx_40') })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)

        Column() {
          Text(`Copyright © 2021-${this.nowYear()}`)
            .fontSize(lpx2fp(20))
            .fontColor($r('app.color.color_999999'))

          Text('暮屿 版权所有')
            .fontSize(lpx2fp(20))
            .fontColor($r('app.color.color_999999'))
            .margin({ top: $r('app.string.lpx_12') })

          Text('ICP备案号：粤ICP备2026000000号-1A')
            .fontSize(lpx2fp(20))
            .fontColor($r('app.color.color_999999'))
            .margin({ top: $r('app.string.lpx_12') })
        }
        .width(Constants.FULL_PARENT)
        .padding({ bottom: $r('app.string.lpx_40') })
        .alignItems(HorizontalAlign.Center)
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .backgroundColor($r('app.color.white'))
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack
    })
  }

  /** 关于页入口行：左侧标题与右侧箭头 */
  @Builder
  AboutEntry(title: string, key: string) {
    Row() {
      Text(title)
        .layoutWeight(1)
        .fontSize(lpx2fp(36))
        .fontColor($r('app.color.color_333333'))

      Image($r('app.media.ic_right'))
        .width($r('app.string.lpx_19'))
        .height($r('app.string.lpx_34'))
        .objectFit(ImageFit.Contain)
    }
    .width(Constants.FULL_PARENT)
    .height($r('app.string.lpx_90'))
    .padding({
      left: $r('app.string.lpx_52'),
      right: $r('app.string.lpx_44')
    })
    .margin({ top: key === 'agreement' ? $r('app.string.lpx_76') : $r('app.string.lpx_20') })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.onEntryClick(key)
    })
  }
}
