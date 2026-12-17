/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WelfareEveryDayCard
 * Author: Victor
 * Date: 2026/12/17 14:00
 * Description: 每日看剧赚钱卡片：看短剧任务与每日红包横滑列表
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { lpx2fp } from 'lib_common'
import WelfareSectionTitle from './WelfareSectionTitle'
import WelfareTaskRow from './WelfareTaskRow'
import WelfareRedPkgCell from './WelfareRedPkgCell'

@Component
export default struct WelfareEveryDayCard {
  private readonly coinList: string[] = ['600', '700', '800', '900', '1000', '1100', '1200']

  private coinValue(index: number): string {
    const coin: string = this.coinList[index]
    return index === 0 ? `0/${coin}` : coin
  }

  build() {
    Column() {
      WelfareSectionTitle({ sectionTitle: '每日看剧赚钱' })

      WelfareTaskRow({
        taskTitle: '看短剧领金币',
        valueIcon: $r('app.media.ic_welfare_coin'),
        valueText: '最高6600',
        valueColor: $r('app.color.color_FF8F18'),
        taskTip: '再攒600金币，可领取600金币',
        actionText: '去观看',
        actionFilled: false
      })

      Row() {
        Scroll() {
          Row() {
            ForEach(this.coinList, (coin: string, index: number) => {
              WelfareRedPkgCell({
                compact: false,
                coinValue: this.coinValue(index),
                smallFont: index === 0
              })
            }, (coin: string, index: number) => `${coin}_${index}`)
          }
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .height($r('app.string.lpx_160'))
        .margin({ right: $r('app.string.lpx_10') })

        Stack({ alignContent: Alignment.Top }) {
          Stack({ alignContent: Alignment.Bottom }) {
            Image($r('app.media.img_red_pkg'))
              .width($r('app.string.lpx_120'))
              .height($r('app.string.lpx_160'))
              .objectFit(ImageFit.Cover)

            Image($r('app.media.ic_red_pkg_icon'))
              .width($r('app.string.lpx_32'))
              .height($r('app.string.lpx_32'))
              .objectFit(ImageFit.Contain)
              .margin({ bottom: $r('app.string.lpx_46') })
          }
          .width($r('app.string.lpx_120'))
          .height($r('app.string.lpx_160'))

          Text('888')
            .width($r('app.string.lpx_120'))
            .height($r('app.string.lpx_100'))
            .maxLines(1)
            .textAlign(TextAlign.Center)
            .fontSize(lpx2fp(42))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.white'))
        }
        .width($r('app.string.lpx_120'))
        .height($r('app.string.lpx_160'))
      }
      .width(Constants.FULL_PARENT)
      .margin({ top: $r('app.string.lpx_20') })
      .alignItems(VerticalAlign.Bottom)
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_16'))
    .padding({
      left: $r('app.string.lpx_20'),
      right: $r('app.string.lpx_20'),
      bottom: $r('app.string.lpx_20')
    })
    .margin({ top: $r('app.string.lpx_20') })
  }
}
