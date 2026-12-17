/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: MeDramaCell
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 我的页记录卡片：海报、标题与集数条，点击进入播放页续播
 * -----------------------------------------------------------------
 */
import { Constants, DramaItemInfo } from 'lib_core_model'
import { lpx2fp, NavigationUtils } from 'lib_common'
import MeUiUtil from '../utils/MeUiUtil'

@Component
export default struct MeDramaCell {
  @Prop drama: DramaItemInfo = new DramaItemInfo()
  /** 上次播放进度（秒） */
  @Prop playPosition: number = 0
  /** 是否每行最后一项：最后一项不带右边距 */
  @Prop isRowEnd: boolean = false

  build() {
    Column() {
      Image(MeUiUtil.coverUrlOf(this.drama).length > 0 ? MeUiUtil.coverUrlOf(this.drama) : $r('app.media.img_no_data'))
        .width(Constants.FULL_PARENT)
        .height($r('app.string.lpx_220'))
        .objectFit(ImageFit.Cover)
        .borderRadius({ topLeft: $r('app.string.lpx_12'), topRight: $r('app.string.lpx_12') })
        .backgroundColor($r('app.color.color_CCCCCC'))

      Text(MeUiUtil.titleOf(this.drama))
        .width(Constants.FULL_PARENT)
        .padding({
          top: $r('app.string.lpx_8'),
          bottom: $r('app.string.lpx_8'),
          left: $r('app.string.lpx_10'),
          right: $r('app.string.lpx_10')
        })
        .fontSize(lpx2fp(28))
        .fontColor($r('app.color.color_333333'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Text(MeUiUtil.episodeLabelOf(this.drama))
        .width(Constants.FULL_PARENT)
        .padding({
          top: $r('app.string.lpx_8'),
          bottom: $r('app.string.lpx_8'),
          left: $r('app.string.lpx_10'),
          right: $r('app.string.lpx_10')
        })
        .backgroundColor($r('app.color.color_FAFAFA'))
        .borderRadius($r('app.string.lpx_8'))
        .fontSize(lpx2fp(24))
        .fontColor($r('app.color.color_777777'))
    }
    .width($r('app.string.lpx_222'))
    .padding({ bottom: $r('app.string.lpx_10') })
    .backgroundColor($r('app.color.color_F6F6F6'))
    .borderRadius($r('app.string.lpx_12'))
    .margin({
      right: this.isRowEnd ? 0 : $r('app.string.lpx_20'),
      bottom: $r('app.string.lpx_20')
    })
    .onClick(() => {
      NavigationUtils.goPlay([this.drama], 0, this.playPosition)
    })
  }
}
