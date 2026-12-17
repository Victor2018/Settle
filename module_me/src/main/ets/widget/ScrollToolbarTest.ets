/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: MeTabContent
 * Author: Victor
 * Date: 2024/06/24 15:37
 * Description: 我的 Tab 的内容区。工具栏、底色由 lib_common 的 BottomTabHost
 *              按 TabSpec 配置统一渲染，这里只放菜品页自身内容。
 * -----------------------------------------------------------------
 */
import { ToolBar, WindowUtil } from 'lib_common';
import { Constants, Logger } from 'lib_core_model'

/** 供 entry 的 NEW_TABS 通过 wrapBuilder(MeTabView) 挂到 Tab 配置上 */
@Builder
export function MeTabView() {
  MeTabContent()
}

@Preview
@Component
export struct MeTabContent {

  private scroller: ListScroller = new ListScroller();
  @State arr: number[] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
  @State navigateBarOpacity: number = 0; // 顶部状态栏透明度
  private lastLightStatusBar: boolean | undefined = undefined; // 上一次状态栏亮色状态，避免滚动时重复设置系统栏颜色

  build() {

    Stack({ alignContent: Alignment.Top }) {
      List({ scroller: this.scroller }) {
        ListItem() {
          Image($r('app.media.status_bar_animation_page1'))
            .width(Constants.FULL_PARENT)
            .height($r('app.string.lpx_750'))
            .objectFit(ImageFit.Cover)
        }

        ForEach(this.arr, (item: number, index: number) => {
          ListItem() {
            Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Center }) {
              Text('' + item)
                .width(Constants.FULL_PARENT)
                .height(200)
                .fontSize(30)
                .textAlign(TextAlign.Center)
                .borderRadius(10)
                .backgroundColor(0xFFFFFF)
                .flexShrink(1)
                .focusable(true)
                .offset({ left: 5 })
            }
          }
        }, (item: number, index: number) => item.toString() + index.toString())
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .scrollBar(BarState.Off)
      .onDidScroll(() => {
        const yOffset: number = this.scroller.currentOffset().yOffset;
        // 判断导航栏和状态栏背景透明度变化
        yOffset >= 128 ?
          this.navigateBarOpacity = 1 :
          this.navigateBarOpacity = yOffset / 128;

        Logger.error('yOffset', 'onDidScroll-navigateBarOpacity = ' + this.navigateBarOpacity)
        // 判断状态栏字体颜色变化：仅在跨过阈值时设置，避免滚动过程中反复调用系统栏接口
        const isLightStatusBar: boolean = this.navigateBarOpacity === 1
        if (isLightStatusBar !== this.lastLightStatusBar) {
          this.lastLightStatusBar = isLightStatusBar
          WindowUtil.getInstance()?.setSystemBarContentColor(isLightStatusBar)
        }
      })

      ToolBar({
        title: '设置',
        titleFontColor: $r('app.color.color_1A1A1A'),
        titleBackgroundColor: $r('app.color.white'),
        shadowColor: $r('app.color.transparent')
      })
        .opacity(this.navigateBarOpacity)
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
  }
}