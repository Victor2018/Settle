/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: EpisodesSelectDialog
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 剧集选集底部弹窗：剧集信息、简介与选集切换、分页选集网格
 * -----------------------------------------------------------------
 */
import { LengthMetrics } from '@kit.ArkUI'
import { Constants, DramaItemInfo } from 'lib_core_model'
import { DialogHolder, lpx2fp } from 'lib_common'
import DramaUiUtil from '../utils/DramaUiUtil'

/** 选集弹窗参数 */
export class EpisodesSelectDialogParams {
  /** 当前短剧 */
  item: DramaItemInfo
  /** 当前播放集下标（从 0 开始） */
  currentPosition: number
  /** 选集回调，返回选中集下标（从 0 开始） */
  onSelect: (position: number) => void

  constructor(item: DramaItemInfo, currentPosition: number, onSelect: (position: number) => void) {
    this.item = item
    this.currentPosition = currentPosition
    this.onSelect = onSelect
  }
}

@Component
struct EpisodesSelectDialogContent {
  private readonly GROUP_SIZE: number = 30
  params: EpisodesSelectDialogParams = new EpisodesSelectDialogParams(new DramaItemInfo(), 0, () => {
  })
  /** 0：简介；1：选集（默认） */
  @State currentTab: number = 1
  @State currentEpisode: number = 0
  @State selectedGroup: number = 0

  aboutToAppear(): void {
    this.currentEpisode = this.params.currentPosition
    this.selectedGroup = Math.floor(this.params.currentPosition / this.GROUP_SIZE)
  }

  private episodeTotal(): number {
    return DramaUiUtil.episodeCountOf(this.params.item)
  }

  private groupList(): number[] {
    const list: number[] = []
    const count: number = Math.ceil(this.episodeTotal() / this.GROUP_SIZE)
    for (let i = 0; i < count; i++) {
      list.push(i)
    }
    return list
  }

  private groupTitle(group: number): string {
    const start: number = group * this.GROUP_SIZE + 1
    const end: number = Math.min((group + 1) * this.GROUP_SIZE, this.episodeTotal())
    return `${start}-${end}`
  }

  private episodesOf(group: number): number[] {
    const list: number[] = []
    const start: number = group * this.GROUP_SIZE + 1
    const end: number = Math.min((group + 1) * this.GROUP_SIZE, this.episodeTotal())
    for (let ep = start; ep <= end; ep++) {
      list.push(ep)
    }
    return list
  }

  private selectEpisode(episode: number): void {
    this.params.onSelect(episode - 1)
    episodesSelectDialog.close()
  }

  private coverSrc(): string | Resource {
    const url: string = DramaUiUtil.coverUrlOf(this.params.item)
    return url.length > 0 ? url : $r('app.media.img_placeholder_vertical')
  }

  @Builder
  TabLabel(title: string, index: number) {
    Column() {
      Text(title)
        .fontSize(this.currentTab === index ? lpx2fp(32) : lpx2fp(28))
        .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Regular)
        .fontColor(this.currentTab === index ? $r('app.color.color_333333') : $r('app.color.color_999999'))
    }
    .height($r('app.string.lpx_74'))
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      Row()
        .width($r('app.string.lpx_200'))
        .height($r('app.string.lpx_8'))
        .backgroundColor($r('app.color.color_F0F0F0'))
        .borderRadius($r('app.string.lpx_4'))

      Row() {
        Image(this.coverSrc())
          .width($r('app.string.lpx_120'))
          .height($r('app.string.lpx_160'))
          .objectFit(ImageFit.Cover)
          .borderRadius($r('app.string.lpx_8'))
          .backgroundColor($r('app.color.color_CCCCCC'))

        Column() {
          Column() {
            Text(DramaUiUtil.titleOf(this.params.item))
              .width(Constants.FULL_PARENT)
              .fontSize(lpx2fp(32))
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.color_333333'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Text() {
              ImageSpan($r('app.media.ic_hot_fire'))
                .width($r('app.string.lpx_20'))
                .height($r('app.string.lpx_20'))
                .verticalAlign(ImageSpanAlignment.CENTER)
                .margin({ right: $r('app.string.lpx_8') })
              Span('喜爱度评分9.8')
                .fontSize(lpx2fp(20))
                .fontColor($r('app.color.color_333333'))
            }
            .height($r('app.string.lpx_40'))
            .padding({
              top: $r('app.string.lpx_8'),
              bottom: $r('app.string.lpx_8'),
              left: $r('app.string.lpx_10'),
              right: $r('app.string.lpx_10')
            })
            .backgroundColor($r('app.color.color_F6F6F6'))
            .borderRadius($r('app.string.lpx_8'))
            .margin({ top: $r('app.string.lpx_20') })
          }
          .width(Constants.FULL_PARENT)
          .alignItems(HorizontalAlign.Start)

          Text(`${DramaUiUtil.categoryOf(this.params.item)} · 全${this.episodeTotal()}集`)
            .padding({
              top: $r('app.string.lpx_2'),
              bottom: $r('app.string.lpx_2'),
              left: $r('app.string.lpx_8'),
              right: $r('app.string.lpx_8')
            })
            .backgroundColor($r('app.color.color_FAFAFA'))
            .borderRadius($r('app.string.lpx_8'))
            .fontSize(lpx2fp(24))
            .fontColor($r('app.color.color_777777'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .height($r('app.string.lpx_160'))
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ left: $r('app.string.lpx_20') })
      }
      .width(Constants.FULL_PARENT)
      .alignItems(VerticalAlign.Top)
      .margin({ top: $r('app.string.lpx_20') })

      Tabs({ barPosition: BarPosition.Start, index: this.currentTab }) {
        TabContent() {
          Scroll() {
            Text(this.params.item.data?.description ?? '')
              .width(Constants.FULL_PARENT)
              .padding({ left: $r('app.string.lpx_20'), right: $r('app.string.lpx_20') })
              .fontSize(lpx2fp(28))
              .fontColor($r('app.color.color_777777'))
              .lineSpacing(LengthMetrics.lpx(8))
          }
          .width(Constants.FULL_PARENT)
          .height($r('app.string.lpx_676'))
          .align(Alignment.Top)
          .scrollBar(BarState.Off)
        }
        .tabBar(this.TabLabel('简介', 0))

        TabContent() {
          Column() {
            Scroll() {
              Row() {
                ForEach(this.groupList(), (group: number) => {
                  Text(this.groupTitle(group))
                    .fontSize(lpx2fp(28))
                    .fontColor(this.selectedGroup === group ? $r('app.color.color_FF5722') : $r('app.color.color_333333'))
                    .backgroundColor(this.selectedGroup === group ? $r('app.color.color_FFF1F2') : $r('app.color.color_F6F6F6'))
                    .borderRadius($r('app.string.lpx_16'))
                    .padding({
                      top: $r('app.string.lpx_30'),
                      bottom: $r('app.string.lpx_30'),
                      left: $r('app.string.lpx_24'),
                      right: $r('app.string.lpx_24')
                    })
                    .margin({ right: $r('app.string.lpx_10') })
                    .onClick(() => {
                      this.selectedGroup = group
                    })
                }, (group: number) => `${group}`)
              }
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width(Constants.FULL_PARENT)

            Grid() {
              ForEach(this.episodesOf(this.selectedGroup), (ep: number) => {
                GridItem() {
                  Text(`${ep}`)
                    .width(Constants.FULL_PARENT)
                    .height($r('app.string.lpx_56'))
                    .padding({ top: $r('app.string.lpx_8'), bottom: $r('app.string.lpx_8') })
                    .textAlign(TextAlign.Center)
                    .fontSize(lpx2fp(28))
                    .fontColor(ep === this.currentEpisode + 1 ? $r('app.color.color_FF5722') : $r('app.color.color_333333'))
                    .backgroundColor(ep === this.currentEpisode + 1 ? $r('app.color.color_FFF1F2') : $r('app.color.color_F6F6F6'))
                    .borderRadius($r('app.string.lpx_16'))
                    .onClick(() => {
                      this.selectEpisode(ep)
                    })
                }
              }, (ep: number) => `${ep}`)
            }
            .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr')
            .columnsGap($r('app.string.lpx_10'))
            .rowsGap($r('app.string.lpx_10'))
            .width(Constants.FULL_PARENT)
            .layoutWeight(1)
            .margin({ top: $r('app.string.lpx_20') })
            .scrollBar(BarState.Off)
          }
          .width(Constants.FULL_PARENT)
          .height($r('app.string.lpx_676'))
        }
        .tabBar(this.TabLabel('选集', 1))
      }
      .barMode(BarMode.Fixed)
      .barWidth($r('app.string.lpx_320'))
      .barHeight($r('app.string.lpx_74'))
      .scrollable(false)
      .animationDuration(0)
      .divider({ strokeWidth: 0 })
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_750'))
      .margin({ top: $r('app.string.lpx_20') })
      .onChange((index: number) => {
        this.currentTab = index
      })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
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
function EpisodesSelectDialogBuilder(params: EpisodesSelectDialogParams) {
  EpisodesSelectDialogContent({ params: params })
}

const episodesSelectDialog = new DialogHolder<EpisodesSelectDialogParams>(wrapBuilder(EpisodesSelectDialogBuilder))
export default episodesSelectDialog
