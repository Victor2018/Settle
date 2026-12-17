/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WelfareTabContent
 * Author: Victor
 * Date: 2026/12/17 14:00
 * Description: 福利 Tab 内容区：随滚动折叠的头图与资产区，折叠后显示标题栏，
 *              下方为新人福利、每日看剧、日常任务卡片
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { lpx2fp, NavigationUtils, TAB_ACTIVE_STORAGE_KEY, TabIds, WindowUtil } from 'lib_common'
import WelfareNewComerCard from './WelfareNewComerCard'
import WelfareEveryDayCard from './WelfareEveryDayCard'
import WelfareDailyTaskCard from './WelfareDailyTaskCard'

/** 供入口模块的 Tab 配置通过 wrapBuilder(WelfareTabView) 挂到 Tab 上 */
@Builder
export function WelfareTabView() {
  WelfareTabContent()
}

@Component
export struct WelfareTabContent {
  private readonly coinValue: string = '10'
  private readonly cashValue: string = '6'
  /** 头图区高度 */
  private readonly HEADER_HEIGHT: number = 500
  /** 折叠后标题栏高度（顶部避让 80 + 内容 118） */
  private readonly COLLAPSED_HEIGHT: number = 198
  private scroller: Scroller = new Scroller()
  /** 折叠进度 0~1，驱动标题栏底色渐显 */
  @State collapseProgress: number = 0
  /** 当前激活的底部 Tab（带时间戳），切到福利页时校正状态栏图标颜色 */
  @StorageLink(TAB_ACTIVE_STORAGE_KEY) @Watch('onActiveTabChanged') activeTabId: string = ''

  aboutToAppear(): void {
    if (this.isWelfareActive()) {
      WindowUtil.getInstance()?.setSystemBarContentColor(true)
    }
  }

  /** 记录当前激活 Tab 的稳定 id */
  private isWelfareActive(): boolean {
    return this.activeTabId.split(':')[0] === TabIds.WELFARE
  }

  onActiveTabChanged(): void {
    if (this.isWelfareActive()) {
      WindowUtil.getInstance()?.setSystemBarContentColor(true)
    }
  }

  /** 滚动时按 500 - 198 的折叠区间更新标题栏底色 */
  private onScroll(): void {
    const offset: number = Math.abs(this.scroller.currentOffset().yOffset)
    const range: number = this.HEADER_HEIGHT - this.COLLAPSED_HEIGHT
    this.collapseProgress = Math.min(1, offset / range)
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll(this.scroller) {
        Stack({ alignContent: Alignment.TopStart }) {
          Image($r('app.media.img_welfare_header'))
            .width(Constants.FULL_PARENT)
            .height($r('app.string.lpx_500'))
            .objectFit(ImageFit.Cover)

          Row() {
            Column() {
              Text() {
                Span('金币(凌晨自动兑现)')
                  .fontSize(lpx2fp(28))
                  .fontColor($r('app.color.white'))
                ImageSpan($r('app.media.ic_welfare_header_right'))
                  .width($r('app.string.lpx_48'))
                  .height($r('app.string.lpx_49'))
                  .verticalAlign(ImageSpanAlignment.CENTER)
                  .margin({ left: $r('app.string.lpx_4') })
              }

              Text(this.coinValue)
                .fontSize(lpx2fp(66))
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.white'))
            }
            .alignItems(HorizontalAlign.Center)
            .margin({ left: $r('app.string.lpx_24') })

            Column() {
              Text() {
                Span('我的现金')
                  .fontSize(lpx2fp(28))
                  .fontColor($r('app.color.white'))
                ImageSpan($r('app.media.ic_welfare_header_right'))
                  .width($r('app.string.lpx_48'))
                  .height($r('app.string.lpx_49'))
                  .verticalAlign(ImageSpanAlignment.CENTER)
                  .margin({ left: $r('app.string.lpx_4') })
              }

              Row() {
                Text(this.cashValue)
                  .fontSize(lpx2fp(66))
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.white'))

                Text() {
                  ImageSpan($r('app.media.ic_withdrawal'))
                    .width($r('app.string.lpx_45'))
                    .height($r('app.string.lpx_41'))
                    .verticalAlign(ImageSpanAlignment.CENTER)
                    .margin({ right: $r('app.string.lpx_10') })
                  Span('去提现')
                    .fontSize(lpx2fp(20))
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.color_333333'))
                }
                .height($r('app.string.lpx_52'))
                .padding({
                  left: $r('app.string.lpx_16'),
                  right: $r('app.string.lpx_20')
                })
                .textAlign(TextAlign.Center)
                .backgroundColor($r('app.color.white'))
                .borderRadius($r('app.string.lpx_26'))
                .margin({ left: $r('app.string.lpx_20') })
                .onClick(() => {
                  NavigationUtils.goWithdraw()
                })
              }
              .alignItems(VerticalAlign.Center)
            }
            .alignItems(HorizontalAlign.Center)
            .margin({ left: $r('app.string.lpx_40') })
          }
          .width(Constants.FULL_PARENT)
          .padding({
            top: $r('app.string.lpx_160'),
            left: $r('app.string.lpx_32'),
            right: $r('app.string.lpx_32')
          })
          .alignItems(VerticalAlign.Top)

          Column() {
            WelfareNewComerCard()
            WelfareEveryDayCard()
            WelfareDailyTaskCard()
          }
          .width(Constants.FULL_PARENT)
          .padding({
            top: $r('app.string.lpx_420'),
            left: $r('app.string.lpx_24'),
            right: $r('app.string.lpx_24'),
            bottom: $r('app.string.lpx_20')
          })
        }
        .width(Constants.FULL_PARENT)
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .align(Alignment.Top)
      .onDidScroll(() => {
        this.onScroll()
      })

      this.TitleBar()
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.color_F5F5F5'))
  }

  /** 固定标题栏：折叠前透明叠在头图上，折叠后品牌色渐显并固定展示标题 */
  @Builder
  TitleBar() {
    Stack({ alignContent: Alignment.Top }) {
      Row()
        .width(Constants.FULL_PARENT)
        .height($r('app.string.lpx_198'))
        .backgroundColor($r('app.color.color_FF5722'))
        .opacity(this.collapseProgress)
        .hitTestBehavior(HitTestMode.None)

      Row() {
        Text('福利')
          .layoutWeight(1)
          .height($r('app.string.lpx_118'))
          .textAlign(TextAlign.Center)
          .fontSize(lpx2fp(36))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.white'))
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_198'))
      .padding({ top: $r('app.string.lpx_80') })
      .alignItems(VerticalAlign.Center)
      .hitTestBehavior(HitTestMode.None)
    }
    .width(Constants.FULL_PARENT)
    .hitTestBehavior(HitTestMode.None)
  }
}
