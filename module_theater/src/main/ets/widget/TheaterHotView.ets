/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterHotView
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 剧场热榜视图：推荐榜 / 热播榜 / 新剧榜 / 热搜榜四个子榜切换，支持左右滑动切换
 * -----------------------------------------------------------------
 */
import { Constants, HotType } from 'lib_core_model'
import { lpx2fp } from 'lib_common'
import TheaterHotList from './TheaterHotList'

@Component
export default struct TheaterHotView {
  private readonly tabTitles: string[] = ['推荐榜', '热播榜', '新剧榜', '热搜榜']
  @State currentIndex: number = 0
  private tabsController: TabsController = new TabsController()

  /** 点击子榜标题切换 */
  private switchTab(index: number): void {
    if (this.currentIndex === index) {
      return
    }
    this.tabsController.changeIndex(index)
  }

  build() {
    Column() {
      Row() {
        ForEach(this.tabTitles, (title: string, index: number) => {
          Text(title)
            .layoutWeight(1)
            .height($r('app.string.lpx_60'))
            .textAlign(TextAlign.Center)
            .fontSize(lpx2fp(28))
            .fontColor(this.currentIndex === index ? $r('app.color.color_FF5722') : $r('app.color.color_EEEEEE'))
            .backgroundColor(this.currentIndex === index ?
            $r('app.color.color_33FFEEED') : $r('app.color.transparent'))
            .border({
              width: this.currentIndex === index ? $r('app.string.lpx_2') : 0,
              color: $r('app.color.color_F2382B')
            })
            .borderRadius($r('app.string.lpx_16'))
            .onClick(() => {
              this.switchTab(index)
            })
        }, (title: string, index?: number) => `${title}_${index}`)
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_60'))
      .padding({ left: $r('app.string.lpx_32'), right: $r('app.string.lpx_32') })

      Tabs({ barPosition: BarPosition.Start, controller: this.tabsController, index: this.currentIndex }) {
        TabContent() {
          TheaterHotList({ hotType: HotType.RECOMMEND, active: this.currentIndex === 0 })
        }

        TabContent() {
          TheaterHotList({ hotType: HotType.PLAY, active: this.currentIndex === 1 })
        }

        TabContent() {
          TheaterHotList({ hotType: HotType.NEW, active: this.currentIndex === 2 })
        }

        TabContent() {
          TheaterHotList({ hotType: HotType.SEARCH, active: this.currentIndex === 3 })
        }
      }
      .barHeight(0)
      .scrollable(true)
      .width(Constants.FULL_PARENT)
      .layoutWeight(1)
      .onChange((index: number) => {
        this.currentIndex = index
      })
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
    .padding({ top: $r('app.string.lpx_158') })
  }
}
