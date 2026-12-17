/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WelfareDailyTaskCard
 * Author: Victor
 * Date: 2026/12/17 14:00
 * Description: 日常任务卡片：通知、提现、签到、组件、抽奖、饭补、邀请与点赞任务
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { lpx2fp } from 'lib_common'
import WelfareSectionTitle from './WelfareSectionTitle'
import WelfareTaskRow from './WelfareTaskRow'

@Component
export default struct WelfareDailyTaskCard {
  build() {
    Column() {
      WelfareSectionTitle({ sectionTitle: '日常任务' })

      WelfareTaskRow({
        taskTitle: '打开通知领1200金币',
        valueIcon: $r('app.media.ic_welfare_coin'),
        valueText: '1200',
        valueColor: $r('app.color.color_FF8F18'),
        taskTip: '打开通知开关，好剧不错过',
        actionText: '去领取',
        actionFilled: true
      })

      Divider()
        .height($r('app.string.lpx_1'))
        .strokeWidth(`${$r('app.string.lpx_1')}`)
        .color($r('app.color.color_EFEFEF'))
        .margin({ top: $r('app.string.lpx_20') })

      WelfareTaskRow({
        taskTitle: '提现0.3元',
        valueIcon: $r('app.media.ic_welfare_cash'),
        valueText: '0.3元',
        valueColor: $r('app.color.color_F53F3F'),
        taskTip: '再看剧5分钟可提现',
        actionText: '去观看',
        actionFilled: false
      })

      Divider()
        .height($r('app.string.lpx_1'))
        .strokeWidth(`${$r('app.string.lpx_1')}`)
        .color($r('app.color.color_EFEFEF'))
        .margin({ top: $r('app.string.lpx_20') })

      WelfareTaskRow({
        taskTitle: '签到领金币',
        valueIcon: $r('app.media.ic_welfare_coin'),
        valueText: '最高572',
        valueColor: $r('app.color.color_FF5722'),
        taskTip: '连续签到7天可领6884金币',
        actionText: '立即签到',
        actionFilled: true
      })

      Divider()
        .height($r('app.string.lpx_1'))
        .strokeWidth(`${$r('app.string.lpx_1')}`)
        .color($r('app.color.color_EFEFEF'))
        .margin({ top: $r('app.string.lpx_20') })

      WelfareTaskRow({
        taskTitle: '添加桌面看剧组件',
        valueIcon: $r('app.media.ic_welfare_coin'),
        valueText: '2000',
        valueColor: $r('app.color.color_FF5722'),
        taskTip: '添加后点击可领2000金币',
        actionText: '去添加',
        actionFilled: false
      })

      Divider()
        .height($r('app.string.lpx_1'))
        .strokeWidth(`${$r('app.string.lpx_1')}`)
        .color($r('app.color.color_EFEFEF'))
        .margin({ top: $r('app.string.lpx_20') })

      WelfareTaskRow({
        taskTitle: '天天抽奖赚金币',
        valueIcon: $r('app.media.ic_welfare_coin'),
        valueText: '最高15000',
        valueColor: $r('app.color.color_FF5722'),
        taskTip: '连抽5天可额外得1740金币',
        actionText: '去抽奖',
        actionFilled: false
      })

      Divider()
        .height($r('app.string.lpx_1'))
        .strokeWidth(`${$r('app.string.lpx_1')}`)
        .color($r('app.color.color_EFEFEF'))
        .margin({ top: $r('app.string.lpx_20') })

      WelfareTaskRow({
        taskTitle: '到饭点领饭补',
        valueIcon: $r('app.media.ic_welfare_coin'),
        valueText: '最高4540',
        valueColor: $r('app.color.color_FF5722'),
        taskTip: '你有饭补未领取哦，立即领取',
        actionText: '去领取',
        actionFilled: false
      })

      Divider()
        .height($r('app.string.lpx_1'))
        .strokeWidth(`${$r('app.string.lpx_1')}`)
        .color($r('app.color.color_EFEFEF'))
        .margin({ top: $r('app.string.lpx_20') })

      WelfareTaskRow({
        taskTitle: '邀请新朋友得现金',
        valueIcon: $r('app.media.ic_welfare_cash'),
        valueText: '32元',
        valueColor: $r('app.color.color_FF5722'),
        taskTip: '邀请1人可得32元，多邀多得',
        actionText: '去赚钱',
        actionFilled: false
      })

      Row() {
        Text() {
          ImageSpan($r('app.media.ic_welfare_wechat_share'))
            .width($r('app.string.lpx_60'))
            .height($r('app.string.lpx_60'))
            .verticalAlign(ImageSpanAlignment.CENTER)
            .margin({ right: $r('app.string.lpx_10') })
          Span('微信邀请')
            .fontSize(lpx2fp(28))
            .fontColor($r('app.color.color_333333'))
        }
        .layoutWeight(1)
        .height($r('app.string.lpx_80'))
        .textAlign(TextAlign.Center)
        .backgroundColor($r('app.color.color_F6F6F6'))
        .borderRadius($r('app.string.lpx_8'))

        Text() {
          ImageSpan($r('app.media.ic_welfare_code_share'))
            .width($r('app.string.lpx_60'))
            .height($r('app.string.lpx_60'))
            .verticalAlign(ImageSpanAlignment.CENTER)
            .margin({ right: $r('app.string.lpx_10') })
          Span('面对面邀请')
            .fontSize(lpx2fp(28))
            .fontColor($r('app.color.color_333333'))
        }
        .layoutWeight(1)
        .height($r('app.string.lpx_80'))
        .textAlign(TextAlign.Center)
        .backgroundColor($r('app.color.color_F6F6F6'))
        .borderRadius($r('app.string.lpx_8'))
        .margin({ left: $r('app.string.lpx_20') })
      }
      .width(Constants.FULL_PARENT)
      .padding({ left: $r('app.string.lpx_16') })
      .margin({ top: $r('app.string.lpx_20') })

      Divider()
        .height($r('app.string.lpx_1'))
        .strokeWidth(`${$r('app.string.lpx_1')}`)
        .color($r('app.color.color_EFEFEF'))
        .margin({ top: $r('app.string.lpx_30') })

      WelfareTaskRow({
        taskTitle: '点赞剧集领400金币',
        valueIcon: $r('app.media.ic_welfare_coin'),
        valueText: '800',
        valueColor: $r('app.color.color_FF5722'),
        taskTip: '今日已领取（0/2）',
        actionText: '去点赞',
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
    .margin({ top: $r('app.string.lpx_20') })
  }
}
