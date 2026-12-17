/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PlaySloganBar
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 播放详情页底部品牌标语条
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { lpx2fp } from 'lib_common'

@Component
export default struct PlaySloganBar {
  build() {
    Text() {
      ImageSpan($r('app.media.img_play_slogan'))
        .width($r('app.string.lpx_52'))
        .height($r('app.string.lpx_36'))
        .verticalAlign(ImageSpanAlignment.CENTER)
      Span(' 你的emo，有剧可救｜幕屿')
        .fontSize(lpx2fp(36))
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.color_CCCCCC'))
    }
    .width(Constants.FULL_PARENT)
    .height($r('app.string.lpx_120'))
    .padding({ top: $r('app.string.lpx_34'), bottom: $r('app.string.lpx_34') })
    .backgroundColor($r('app.color.color_333333'))
    .textAlign(TextAlign.Center)
    .maxLines(1)
  }
}
