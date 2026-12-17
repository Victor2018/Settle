/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterTabContent
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 剧场 Tab 内容区：顶部渐变栏切换「热榜 / 找剧」两个子页，支持左右滑动切换
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { lpx2fp, NavigationUtils } from 'lib_common'
import TheaterHotView from './TheaterHotView'
import TheaterFoundView from './TheaterFoundView'

/** 供入口模块的 Tab 配置通过 wrapBuilder(TheaterTabView) 挂到 Tab 上 */
@Builder
export function TheaterTabView() {
  TheaterTabContent()
}

@Component
export struct TheaterTabContent {
  /** 0：热榜（默认）；1：找剧 */
  @State currentTab: number = 0
  private tabsController: TabsController = new TabsController()

  /** 点击顶部标题切换子页 */
  private switchTab(index: number): void {
    if (this.currentTab === index) {
      return
    }
    this.tabsController.changeIndex(index)
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Tabs({ barPosition: BarPosition.Start, controller: this.tabsController, index: this.currentTab }) {
        TabContent() {
          TheaterHotView()
        }

        TabContent() {
          TheaterFoundView()
        }
      }
      .barHeight(0)
      .scrollable(true)
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .onChange((index: number) => {
        this.currentTab = index
      })

      Row() {
        Text('热榜')
          .fontSize(lpx2fp(this.currentTab === 0 ? 36 : 28))
          .fontWeight(this.currentTab === 0 ? FontWeight.Bold : FontWeight.Regular)
          .fontColor(this.currentTab === 0 ? $r('app.color.white') : $r('app.color.color_80FFFFFF'))
          .onClick(() => {
            this.switchTab(0)
          })

        Text('找剧')
          .fontSize(lpx2fp(this.currentTab === 1 ? 36 : 28))
          .fontWeight(this.currentTab === 1 ? FontWeight.Bold : FontWeight.Regular)
          .fontColor(this.currentTab === 1 ? $r('app.color.white') : $r('app.color.color_80FFFFFF'))
          .margin({ left: $r('app.string.lpx_48') })
          .onClick(() => {
            this.switchTab(1)
          })

        Blank()

        Image($r('app.media.ic_search_white'))
          .width($r('app.string.lpx_48'))
          .height($r('app.string.lpx_48'))
          .objectFit(ImageFit.Contain)
          .onClick(() => {
            NavigationUtils.goSearch()
          })
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_160'))
      .padding({
        top: $r('app.string.lpx_80'),
        bottom: $r('app.string.lpx_8'),
        left: $r('app.string.lpx_32'),
        right: $r('app.string.lpx_32')
      })
      .alignItems(VerticalAlign.Center)
      .linearGradient({
        direction: GradientDirection.Bottom,
        colors: [[$r('app.color.color_66000000'), 0.0], [$r('app.color.transparent'), 1.0]]
      })
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.color_000000'))
  }
}
