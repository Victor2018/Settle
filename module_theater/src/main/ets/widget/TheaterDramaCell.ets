/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterDramaCell
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 剧场榜单列表项：海报、名次角标、标题、热度、类型标签与简介
 * -----------------------------------------------------------------
 */
import { Constants, DramaItemInfo } from 'lib_core_model'
import { DramaShowUtil, lpx2fp } from 'lib_common'
import TheaterUiUtil from '../utils/TheaterUiUtil'

@Component
export default struct TheaterDramaCell {
  @Prop item: DramaItemInfo = new DramaItemInfo()
  @Prop rankIndex: number = 0
  /** 是否展示热度数值 */
  @Prop showHeat: boolean = false
  /** 热搜榜使用搜索热度图标，其余使用火焰图标 */
  @Prop heatSearch: boolean = false
  /** 是否读取嵌套剧集数据 */
  @Prop nested: boolean = false
  /** 仅前 50 名展示名次角标 */
  @Prop limitRank: boolean = true
  onSelect: (item: DramaItemInfo, index: number) => void = () => {}

  private showRank(): boolean {
    return this.limitRank ? this.rankIndex < 50 : true
  }

  private coverSrc(): string | Resource {
    const url: string = TheaterUiUtil.coverUrlOf(this.item, this.nested)
    return url.length > 0 ? url : $r('app.media.img_placeholder_horizontal')
  }

  private rankColor(rankIndex: number): Resource {
    if (rankIndex === 0) {
      return $r('app.color.color_FF1F1C')
    }
    if (rankIndex === 1) {
      return $r('app.color.color_FA7D00')
    }
    if (rankIndex === 2) {
      return $r('app.color.color_FFD424')
    }
    return $r('app.color.color_99000000')
  }

  build() {
    Row() {
      Stack({ alignContent: Alignment.TopStart }) {
        Image(this.coverSrc())
          .width($r('app.string.lpx_180'))
          .height($r('app.string.lpx_220'))
          .objectFit(ImageFit.Cover)
          .borderRadius($r('app.string.lpx_8'))
          .backgroundColor($r('app.color.color_CCCCCC'))

        if (this.showRank()) {
          Text(`${this.rankIndex + 1}`)
            .width($r('app.string.lpx_40'))
            .height($r('app.string.lpx_40'))
            .padding({ top: $r('app.string.lpx_6'), bottom: $r('app.string.lpx_6') })
            .textAlign(TextAlign.Center)
            .fontSize(lpx2fp(28))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.white'))
            .backgroundColor(this.rankColor(this.rankIndex))
            .borderRadius({ topLeft: $r('app.string.lpx_12'), bottomRight: $r('app.string.lpx_12') })
        }
      }
      .width($r('app.string.lpx_180'))
      .height($r('app.string.lpx_220'))

      Column() {
        Row() {
          Text(TheaterUiUtil.titleOf(this.item, this.nested))
            .layoutWeight(1)
            .fontSize(lpx2fp(28))
            .fontColor($r('app.color.white'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          if (this.showHeat) {
            Text() {
              ImageSpan(this.heatSearch ? $r('app.media.ic_hot_search') : $r('app.media.ic_hot_fire'))
                .width($r('app.string.lpx_32'))
                .height($r('app.string.lpx_32'))
                .verticalAlign(ImageSpanAlignment.CENTER)
                .margin({ right: $r('app.string.lpx_4') })
              Span(DramaShowUtil.formatPopularityNumber(TheaterUiUtil.heatOf(this.item)))
                .fontSize(lpx2fp(28))
                .fontColor($r('app.color.color_FF5722'))
            }
            .margin({ left: $r('app.string.lpx_10') })
          }
        }
        .width(Constants.FULL_PARENT)
        .margin({ top: $r('app.string.lpx_10') })
        .alignItems(VerticalAlign.Center)

        Text(TheaterUiUtil.categoryOf(this.item, this.nested))
          .fontSize(lpx2fp(24))
          .fontColor($r('app.color.color_333333'))
          .backgroundColor($r('app.color.color_FAFAFA'))
          .borderRadius($r('app.string.lpx_8'))
          .padding({
            top: $r('app.string.lpx_2'),
            bottom: $r('app.string.lpx_2'),
            left: $r('app.string.lpx_8'),
            right: $r('app.string.lpx_8')
          })
          .margin({ top: $r('app.string.lpx_8') })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Blank()

        Text(TheaterUiUtil.descriptionOf(this.item, this.nested))
          .width(Constants.FULL_PARENT)
          .fontSize(lpx2fp(24))
          .fontColor($r('app.color.color_777777'))
          .maxLines(3)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ bottom: $r('app.string.lpx_10') })
      }
      .height($r('app.string.lpx_220'))
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: $r('app.string.lpx_20') })
    }
    .width(Constants.FULL_PARENT)
    .padding({
      top: $r('app.string.lpx_10'),
      bottom: $r('app.string.lpx_10'),
      left: $r('app.string.lpx_32'),
      right: $r('app.string.lpx_32')
    })
    .alignItems(VerticalAlign.Top)
    .onClick(() => {
      this.onSelect(this.item, this.rankIndex)
    })
  }
}
