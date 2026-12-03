/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WebPage
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 内嵌 H5 页：Web 组件加载、标题与加载进度同步
 * -----------------------------------------------------------------
 */

import web_webview from '@ohos.web.webview';
import { Constants, Logger, RouterModule, RouteContracts, WebPageParams } from 'lib_core_model'
import { ToolBar } from '../widget/ToolBar';

@Builder
export function WebPageBuilder(name: string, param: Object) {
  WebPage()
}

@Component
export struct WebPage {
  navPathStack = RouterModule.get().navStack
  private TAG = 'WebPage'

  @State mTitle: string = ''
  @State mUrl: string | Resource = ''
  @State mProgress: number = 0;
  mController: web_webview.WebviewController = new web_webview.WebviewController()

  build() {
    NavDestination() {
      Column() {
        ToolBar({ title: this.mTitle })
        Progress({ value: this.mProgress, total: 100 })
          .width(Constants.FULL_PARENT)
          .height($r('app.string.lpx_2'))
          .color($r('app.color.color_accent'))
          .visibility(this.mProgress === 100 ? Visibility.None : Visibility.Visible)
        Web({
          src: `${this.mUrl}#toolbar=0`,
          controller: this.mController,
        })
          .width(Constants.FULL_PARENT)
          .layoutWeight(1)
          .domStorageAccess(true)
          .onProgressChange((event) => {
            Logger.error(this.TAG, `progress = ${event.newProgress}`)
            this.mProgress = event.newProgress
          })
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .backgroundColor($r('app.color.color_F9F9F9'))
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack;
      // 参数读取收口到 RouterModule.paramOf：断言集中一处，缺失时用默认值兜底
      const params = RouterModule.get().paramOf(context, RouteContracts.WebPage) ?? new WebPageParams()
      this.mTitle = params.title as string;
      this.mUrl = params.url;
      Logger.error(this.TAG, `title = ${this.mTitle}`)
      Logger.error(this.TAG, `url = ${this.mUrl}`)
      Logger.info("current page config info is " + JSON.stringify(context.getConfigInRouteMap()));
    })
    .onBackPressed(() => {
      // 优先回退网页历史；无历史时返回 true 消费事件，交由 ToolBar 的返回按钮 pop
      if (this.mController.accessBackward()) {
        this.mController.backward()
        return true
      }
      return false
    })
  }
}
