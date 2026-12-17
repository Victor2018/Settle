/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterFoundView
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 剧场找剧视图：横向分类页签切换与分类榜单列表，支持左右滑动切换分类
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { lpx2fp } from 'lib_common'
import { setTheaterFoundIndex } from '../utils/TheaterFoundState'
import TheaterFoundList from './TheaterFoundList'

@Component
export default struct TheaterFoundView {
  private readonly categories: string[] = [
    '全部', '新剧', '甜宠', '逆袭', '热血', '脑洞', '反转', '家庭', '乡村',
    '古风', '年代', '穿越', '悬疑', '武侠', '校园', '搞笑', '都市'
  ]
  @State currentIndex: number = 0
  private tabsController: TabsController = new TabsController()

  aboutToAppear(): void {
    setTheaterFoundIndex(this.currentIndex)
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.Start, controller: this.tabsController, index: this.currentIndex }) {
        ForEach(this.categories, (title: string, index: number) => {
          TabContent() {
            TheaterFoundList({ categoryIndex: index })
          }
          .tabBar(this.CategoryTab(title, index))
        }, (title: string, index?: number) => `${title}_${index}`)
      }
      .barMode(BarMode.Scrollable)
      .barHeight($r('app.string.lpx_60'))
      .scrollable(true)
      .width(Constants.FULL_PARENT)
      .layoutWeight(1)
      .onChange((index: number) => {
        this.currentIndex = index
        setTheaterFoundIndex(index)
      })
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
    .padding({ top: $r('app.string.lpx_158') })
  }

  /** 分类页签：胶囊样式，与分类列表内容联动 */
  @Builder
  CategoryTab(title: string, index: number) {
    Text(title)
      .height($r('app.string.lpx_60'))
      .padding({ left: $r('app.string.lpx_24'), right: $r('app.string.lpx_24') })
      .margin({
        left: index === 0 ? $r('app.string.lpx_32') : 0,
        right: index === this.categories.length - 1 ? $r('app.string.lpx_32') : 0
      })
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
  }
}
