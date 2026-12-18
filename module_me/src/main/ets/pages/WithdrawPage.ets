/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WithdrawPage
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 提现页：随滚动折叠的收益头图区、提现金额选择与提现说明
 * -----------------------------------------------------------------
 */
import { LengthMetrics } from '@kit.ArkUI'
import { Constants, RouterModule } from 'lib_core_model'
import { lpx2fp, lpx2vp, ToastUtils, ToolBar, WindowUtil } from 'lib_common'

/** 供 module_me 的 router_map.json 注册（buildFunction 必须与此处同名） */
@Builder
export function WithdrawPageBuilder(name: string, param: Object) {
  WithdrawPage()
}

@Component
export struct WithdrawPage {
  navPathStack = RouterModule.get().navStack
  private TAG = 'WithdrawPage'
  private readonly coinValue: string = '10'
  private readonly cashValue: string = '6'
  private readonly amounts: string[] = ['20元', '50元', '100元']
  /** 提现卡片距页面顶部距离（与头图底部重叠 100） */
  private readonly CONTENT_TOP: number = 400
  /** 折叠后标题栏高度（顶部避让 80 + 内容 118） */
  private readonly COLLAPSED_HEIGHT: number = 198
  private scroller: Scroller = new Scroller()
  @State selectedAmount: number = 0
  /** 当前滚动偏移（vp），驱动头图与收益信息上移 */
  @State activeOffset: number = 0
  /** 折叠进度 0~1，驱动标题栏底色渐显 */
  @State collapseProgress: number = 0
  /** 滚动视口高度（vp），用于在内容不足一屏时仍可上滑折叠头图 */
  @State viewportHeight: number = 0

  aboutToAppear(): void {
    WindowUtil.getInstance()?.setSystemBarContentColor(true)
  }

  /** 折叠区间：卡片起始位置到折叠标题栏底部，保证折叠完成后卡片紧贴标题栏 */
  private collapseRange(): number {
    return lpx2vp(this.CONTENT_TOP - this.COLLAPSED_HEIGHT)
  }

  /** 滚动时按折叠区间同步头图位移与标题栏底色进度 */
  private onScroll(): void {
    const offset: number = Math.abs(this.scroller.currentOffset().yOffset)
    this.activeOffset = offset
    this.collapseProgress = Math.min(1, offset / this.collapseRange())
  }

  /** 滚动内容最小高度：视口高度 + 折叠区间，内容不长时也能上滑折叠头图 */
  private contentMinHeight(): number {
    if (this.viewportHeight <= 0) {
      return 0
    }
    return this.viewportHeight + this.collapseRange()
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.Top }) {
        this.HeaderOverlay()

        Scroll(this.scroller) {
          Column() {
            this.WithdrawCard()
          }
          .width(Constants.FULL_PARENT)
          .constraintSize({ minHeight: this.contentMinHeight() })
          .padding({
            top: $r('app.string.lpx_400'),
            bottom: $r('app.string.lpx_40'),
            left: $r('app.string.lpx_24'),
            right: $r('app.string.lpx_24')
          })
        }
        .width(Constants.FULL_PARENT)
        .height(Constants.FULL_PARENT)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.None)
        .align(Alignment.Top)
        .onAreaChange((_oldValue: Area, newValue: Area) => {
          const height: number = Number(newValue.height)
          this.viewportHeight = Number.isNaN(height) ? 0 : height
        })
        .onDidScroll(() => {
          this.onScroll()
        })

        this.TitleBar()
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .backgroundColor($r('app.color.color_F5F5F5'))
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack
    })
    .onHidden(() => {
      WindowUtil.getInstance()?.setSystemBarContentColor(false)
    })
  }

  /** 位于滚动内容下层的头图与收益信息：随滚动偏移上移并裁剪，手势由上层滚动容器承接 */
  @Builder
  HeaderOverlay() {
    Stack({ alignContent: Alignment.Top }) {
      Image($r('app.media.img_welfare_header'))
        .width(Constants.FULL_PARENT)
        .height($r('app.string.lpx_500'))
        .objectFit(ImageFit.Cover)

      this.HeaderInfo()
    }
    .width(Constants.FULL_PARENT)
    .height($r('app.string.lpx_500'))
    .clip(true)
    .translate({ y: -this.activeOffset })
    .hitTestBehavior(HitTestMode.Transparent)
  }

  /** 固定标题栏：折叠前透明叠在头图上，折叠后品牌色渐显 */
  @Builder
  TitleBar() {
    Stack({ alignContent: Alignment.Top }) {
      Row()
        .width(Constants.FULL_PARENT)
        .height($r('app.string.lpx_198'))
        .backgroundColor($r('app.color.color_FF5722'))
        .opacity(this.collapseProgress)
        .hitTestBehavior(HitTestMode.None)

      ToolBar({
        title: '提现',
        titleFontColor: $r('app.color.white'),
        titleBackgroundColor: $r('app.color.transparent'),
        titleBackWhite: true,
        shadowColor: $r('app.color.transparent'),
        titleActionsEnabled: true
      }) {
        this.RightAction()
      }
    }
    .width(Constants.FULL_PARENT)
    .hitTestBehavior(HitTestMode.Transparent)
  }

  /** 顶部右侧动作：规则说明 */
  @Builder
  RightAction() {
    Text('规则说明')
      .height($r('app.string.lpx_118'))
      .padding({ right: $r('app.string.lpx_32') })
      .fontSize(lpx2fp(28))
      .fontWeight(FontWeight.Bold)
      .fontColor($r('app.color.white'))
      .onClick(() => {
        ToastUtils.show('规则说明开发中')
      })
  }

  /** 头图上的金币收益与我的现金 */
  @Builder
  HeaderInfo() {
    Row() {
      Column() {
        Text() {
          Span('金币收益')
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
          .margin({ top: $r('app.string.lpx_6') })
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: $r('app.string.lpx_24') })

      Blank()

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

        Text(this.cashValue)
          .fontSize(lpx2fp(66))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.white'))
          .margin({ top: $r('app.string.lpx_6') })
      }
      .alignItems(HorizontalAlign.Start)
    }
    .width(Constants.FULL_PARENT)
    .padding({
      top: $r('app.string.lpx_220'),
      left: $r('app.string.lpx_32'),
      right: $r('app.string.lpx_32')
    })
    .alignItems(VerticalAlign.Top)
  }

  /** 提现卡片：余额 / 提现方式、金额选择、温馨提示与立即提现 */
  @Builder
  WithdrawCard() {
    Column() {
      Row() {
        Text() {
          ImageSpan($r('app.media.ic_withdraw'))
            .width($r('app.string.lpx_45'))
            .height($r('app.string.lpx_41'))
            .verticalAlign(ImageSpanAlignment.CENTER)
            .margin({ right: $r('app.string.lpx_8') })
          Span('余额提现')
            .fontSize(lpx2fp(32))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.color_333333'))
        }

        Blank()

        Text() {
          ImageSpan($r('app.media.ic_withdraw_wechat_grey'))
            .width($r('app.string.lpx_60'))
            .height($r('app.string.lpx_50'))
            .verticalAlign(ImageSpanAlignment.CENTER)
            .margin({ right: $r('app.string.lpx_8') })
          Span('cherry')
            .fontSize(lpx2fp(32))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.color_333333'))
        }
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_100'))
      .alignItems(VerticalAlign.Center)

      Row() {
        ForEach(this.amounts, (amount: string, index: number) => {
          Text(amount)
            .layoutWeight(1)
            .height($r('app.string.lpx_120'))
            .margin({ left: index === 0 ? 0 : $r('app.string.lpx_20') })
            .textAlign(TextAlign.Center)
            .fontSize(lpx2fp(36))
            .fontColor(this.selectedAmount === index ? $r('app.color.color_FF5722') : $r('app.color.color_333333'))
            .backgroundColor(this.selectedAmount === index ? $r('app.color.color_FFF1F2') : $r('app.color.color_F6F6F6'))
            .borderRadius($r('app.string.lpx_16'))
            .onClick(() => {
              this.selectedAmount = index
            })
        }, (amount: string) => amount)
      }
      .width(Constants.FULL_PARENT)

      Text('温馨提示：')
        .width(Constants.FULL_PARENT)
        .height($r('app.string.lpx_80'))
        .margin({ top: $r('app.string.lpx_20') })
        .fontSize(lpx2fp(28))
        .fontColor($r('app.color.color_333333'))

      Text('1，同一个微信号和设备视为同一账号，每日一个账号只可申请一次提现；\n2，提现申请后，审核一般在1-3个工作日完成，请您耐心等待。')
        .width(Constants.FULL_PARENT)
        .margin({ top: $r('app.string.lpx_10') })
        .fontSize(lpx2fp(24))
        .fontColor($r('app.color.color_777777'))
        .lineSpacing(LengthMetrics.lpx(10))

      Column() {
        Text('立即提现')
          .width(Constants.FULL_PARENT)
          .height($r('app.string.lpx_88'))
          .textAlign(TextAlign.Center)
          .fontSize(lpx2fp(32))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.white'))
          .borderRadius($r('app.string.lpx_44'))
          .linearGradient({
            direction: GradientDirection.Right,
            colors: [[$r('app.color.color_FC6D38'), 0.0], [$r('app.color.color_F12E29'), 1.0]]
          })
          .onClick(() => {
            ToastUtils.show(`已申请提现${this.amounts[this.selectedAmount]}`)
          })
      }
      .width(Constants.FULL_PARENT)
      .margin({ top: $r('app.string.lpx_30') })
      .padding({
        left: $r('app.string.lpx_100'),
        right: $r('app.string.lpx_100')
      })
    }
    .width(Constants.FULL_PARENT)
    .padding({
      left: $r('app.string.lpx_20'),
      right: $r('app.string.lpx_20'),
      bottom: $r('app.string.lpx_40')
    })
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_16'))
  }
}
