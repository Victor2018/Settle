/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PlaySettingsDialog
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 播放设置底部弹窗：弹幕开关、分享、不感兴趣与举报
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { DialogHolder, lpx2fp, ToastUtils } from 'lib_common'

/** 播放设置弹窗参数 */
export class PlaySettingsDialogParams {
}

@Component
struct PlaySettingsDialogContent {
  params: PlaySettingsDialogParams = new PlaySettingsDialogParams()
  @State danmakuOn: boolean = true

  @Builder
  ActionRow(icon: Resource, title: string, action: () => void) {
    Row() {
      Text() {
        ImageSpan(icon)
          .width($r('app.string.lpx_36'))
          .height($r('app.string.lpx_36'))
          .verticalAlign(ImageSpanAlignment.CENTER)
          .margin({ right: $r('app.string.lpx_10') })
        Span(title)
          .fontSize(lpx2fp(28))
          .fontColor($r('app.color.color_333333'))
      }
      .layoutWeight(1)

      Image($r('app.media.ic_right_grey'))
        .width($r('app.string.lpx_36'))
        .height($r('app.string.lpx_36'))
        .objectFit(ImageFit.Contain)
    }
    .width(Constants.FULL_PARENT)
    .height($r('app.string.lpx_100'))
    .padding({ left: $r('app.string.lpx_20'), right: $r('app.string.lpx_20') })
    .onClick(() => {
      action()
    })
  }

  build() {
    Column() {
      Row()
        .width($r('app.string.lpx_200'))
        .height($r('app.string.lpx_8'))
        .backgroundColor($r('app.color.color_F0F0F0'))
        .borderRadius($r('app.string.lpx_4'))

      Row() {
        Text() {
          ImageSpan($r('app.media.ic_danmaku_black'))
            .width($r('app.string.lpx_36'))
            .height($r('app.string.lpx_36'))
            .verticalAlign(ImageSpanAlignment.CENTER)
            .margin({ right: $r('app.string.lpx_10') })
          Span('弹幕开关')
            .fontSize(lpx2fp(28))
            .fontColor($r('app.color.color_333333'))
        }
        .layoutWeight(1)

        Toggle({ type: ToggleType.Switch, isOn: this.danmakuOn })
          .selectedColor($r('app.color.color_FF5722'))
          .margin({ right: $r('app.string.lpx_12') })
          .onChange((isOn: boolean) => {
            this.danmakuOn = isOn
          })
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_100'))
      .padding({ left: $r('app.string.lpx_20'), right: $r('app.string.lpx_20') })
      .backgroundColor($r('app.color.white'))
      .borderRadius($r('app.string.lpx_16'))
      .margin({ top: $r('app.string.lpx_30') })

      Column() {
        this.ActionRow($r('app.media.ic_share_black'), '分享', () => {
          playSettingsDialog.close()
          ToastUtils.show('分享功能开发中')
        })
        this.ActionRow($r('app.media.ic_unlike_black'), '不感兴趣', () => {
          playSettingsDialog.close()
          ToastUtils.show('将减少此类内容推荐')
        })
        this.ActionRow($r('app.media.ic_report_black'), '举报', () => {
          playSettingsDialog.close()
          ToastUtils.show('举报已提交')
        })
      }
      .width(Constants.FULL_PARENT)
      .backgroundColor($r('app.color.white'))
      .borderRadius($r('app.string.lpx_16'))
      .clip(true)
      .margin({ top: $r('app.string.lpx_20') })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.color_F6F6F6'))
    .borderRadius({ topLeft: $r('app.string.lpx_24'), topRight: $r('app.string.lpx_24') })
    .padding({
      top: $r('app.string.lpx_20'),
      bottom: $r('app.string.lpx_50'),
      left: $r('app.string.lpx_24'),
      right: $r('app.string.lpx_24')
    })
    .alignItems(HorizontalAlign.Center)
  }
}

@Builder
function PlaySettingsDialogBuilder(params: PlaySettingsDialogParams) {
  PlaySettingsDialogContent({ params: params })
}

const playSettingsDialog = new DialogHolder<PlaySettingsDialogParams>(wrapBuilder(PlaySettingsDialogBuilder))
export default playSettingsDialog
