/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WelfareNewComerCard
 * Author: Victor
 * Date: 2026/12/17 14:00
 * Description: 新人限时福利卡片：现金红包、提现、七天见面礼与今日看剧任务
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { NavigationUtils } from 'lib_common'
import WelfareSectionTitle from './WelfareSectionTitle'
import WelfareTaskRow from './WelfareTaskRow'
import WelfareRedPkgCell from './WelfareRedPkgCell'

@Component
export default struct WelfareNewComerCard {
  private readonly coinList: string[] = ['600', '700', '800', '900', '1000', '1100', '1200']

  private coinValue(index: number): string {
    const coin: string = this.coinList[index]
    return index === 0 ? `0/${coin}` : coin
  }

  private dayLabel(index: number): string {
    if (index === 0) {
      return '今天'
    }
    if (index === 1) {
      return '明天'
    }
    return `第${index + 1}天`
  }

  build() {
    Column() {
      WelfareSectionTitle({ sectionTitle: '新人限时福利' })

      WelfareTaskRow({
        taskTitle: '现金红包',
        valueIcon: $r('app.media.ic_welfare_cash'),
        valueText: '1元',
        valueColor: $r('app.color.color_F53F3F'),
        taskTip: '新用户专属奖励，立即领取',
        actionText: '领红包',
        actionFilled: true
      })

      Divider()
        .height($r('app.string.lpx_1'))
        .strokeWidth(`${$r('app.string.lpx_1')}`)
        .color($r('app.color.color_EFEFEF'))
        .margin({ top: $r('app.string.lpx_20') })

      WelfareTaskRow({
        taskTitle: '提现1元现金',
        valueIcon: $r('app.media.ic_welfare_cash'),
        valueText: '秒到账',
        valueColor: $r('app.color.color_F53F3F'),
        taskTip: '新用户专属福利，立即提现',
        actionText: '去提现',
        actionFilled: false,
        onAction: () => {
          NavigationUtils.goWithdraw()
        }
      })

      Divider()
        .height($r('app.string.lpx_1'))
        .strokeWidth(`${$r('app.string.lpx_1')}`)
        .color($r('app.color.color_EFEFEF'))
        .margin({ top: $r('app.string.lpx_20') })

      WelfareTaskRow({
        taskTitle: '七天见面礼',
        valueIcon: $r('app.media.ic_welfare_coin'),
        valueText: '最高1776',
        valueColor: $r('app.color.color_FF5722'),
        taskTip: '今天可领1776金币',
        actionText: '领金币',
        actionFilled: true
      })

      Scroll() {
        Row() {
          ForEach(this.coinList, (coin: string, index: number) => {
            WelfareRedPkgCell({
              compact: true,
              coinValue: this.coinValue(index),
              dayLabel: this.dayLabel(index)
            })
          }, (coin: string, index: number) => `${coin}_${index}`)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_166'))
      .margin({ top: $r('app.string.lpx_20') })

      Divider()
        .height($r('app.string.lpx_1'))
        .strokeWidth(`${$r('app.string.lpx_1')}`)
        .color($r('app.color.color_EFEFEF'))
        .margin({ top: $r('app.string.lpx_20') })

      WelfareTaskRow({
        taskTitle: '今日看剧30分钟',
        valueIcon: $r('app.media.ic_welfare_coin'),
        valueText: '2176',
        valueColor: $r('app.color.color_FF5722'),
        taskTip: '新用户专属奖励，看完领2176金币',
        actionText: '去观看',
        actionFilled: false
      })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_16'))
    .padding({
      left: $r('app.string.lpx_20'),
      right: $r('app.string.lpx_20'),
      bottom: $r('app.string.lpx_20')
    })
  }
}
