/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SearchPage
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 搜索页：关键词输入、搜索历史与热搜榜
 * -----------------------------------------------------------------
 */
import {
  ApiError,
  Constants,
  DramaHomeVM,
  DramaItemInfo,
  FollowItem,
  PageListData,
  RouterModule,
  SearchKeywordEntity,
  SearchKeywordVM
} from 'lib_core_model'
import { DramaShowUtil, lpx2fp, NavigationUtils, ToastUtils } from 'lib_common'
import DramaUiUtil from '../utils/DramaUiUtil'

@Builder
export function SearchPageBuilder(name: string, param: Object) {
  SearchPage()
}

@Component
export struct SearchPage {
  navPathStack = RouterModule.get().navStack
  private TAG = 'SearchPage'
  private keywordVm: SearchKeywordVM = new SearchKeywordVM()
  @State keyword: string = ''
  @State historyList: SearchKeywordEntity[] = []
  @State hotList: FollowItem[] = []
  private readonly cardColors: Resource[] = [
    $r('app.color.color_33D32F2F'),
    $r('app.color.color_33FFA8F3'),
    $r('app.color.color_3300FF5F'),
    $r('app.color.color_332592FF')
  ]

  aboutToAppear(): void {
    this.loadHistory()
    this.loadHotList()
  }

  private async loadHistory(): Promise<void> {
    try {
      this.historyList = await this.keywordVm.getKeywords()
    } catch (err) {
      this.historyList = []
    }
  }

  private async loadHotList(): Promise<void> {
    try {
      const res: PageListData<FollowItem> = await DramaHomeVM.fetchDramaList()
      this.hotList = res.itemList ?? []
    } catch (err) {
      const error: ApiError = err as ApiError
      ToastUtils.show(error.message)
    }
  }

  /** 搜索动作：校验关键词、写入历史并刷新列表 */
  private searchAction(): void {
    const value: string = this.keyword.trim()
    if (value.length === 0) {
      ToastUtils.show('请输入搜索关键字')
      return
    }
    this.saveKeyword(value)
  }

  private async saveKeyword(value: string): Promise<void> {
    try {
      await this.keywordVm.insertKeyword(value)
      const all: SearchKeywordEntity[] = await this.keywordVm.getAll()
      if (all.length > 10) {
        const oldest: SearchKeywordEntity = all[all.length - 1]
        await this.keywordVm.deleteKeyword(oldest.keyword)
      }
      this.historyList = await this.keywordVm.getKeywords()
    } catch (err) {
      this.historyList = await this.keywordVm.getKeywords()
    }
  }

  private async clearHistory(): Promise<void> {
    try {
      await this.keywordVm.clearAll()
    } catch (err) {
      // 忽略本地存储异常，界面仍清空展示
    }
    this.historyList = []
  }

  private cardColor(index: number): Resource {
    return this.cardColors[index % this.cardColors.length]
  }

  private hotRankColor(index: number): Resource {
    if (index === 0) {
      return $r('app.color.color_FF1F1C')
    }
    if (index === 1) {
      return $r('app.color.color_FA7D00')
    }
    if (index === 2) {
      return $r('app.color.color_FFD424')
    }
    return $r('app.color.color_99000000')
  }

  private coverSrc(item: DramaItemInfo): string | Resource {
    const url: string = DramaUiUtil.coverUrlOf(item)
    return url.length > 0 ? url : $r('app.media.img_placeholder_vertical')
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          Row() {
            Image($r('app.media.ic_search'))
              .width($r('app.string.lpx_36'))
              .height($r('app.string.lpx_36'))
              .objectFit(ImageFit.Contain)
              .margin({ right: $r('app.string.lpx_8') })

            TextInput({ text: this.keyword, placeholder: '输入关键词搜索' })
              .layoutWeight(1)
              .height($r('app.string.lpx_68'))
              .padding(0)
              .backgroundColor($r('app.color.transparent'))
              .fontSize(lpx2fp(28))
              .fontColor($r('app.color.color_333333'))
              .placeholderColor($r('app.color.color_999999'))
              .placeholderFont({ size: lpx2fp(28) })
              .caretColor($r('app.color.color_FF5722'))
              .enterKeyType(EnterKeyType.Search)
              .onChange((value: string) => {
                this.keyword = value
              })
              .onSubmit((enterKey: EnterKeyType) => {
                this.searchAction()
              })

            if (this.keyword.length > 0) {
              Image($r('app.media.ic_search_cancel'))
                .width($r('app.string.lpx_36'))
                .height($r('app.string.lpx_36'))
                .objectFit(ImageFit.Contain)
                .margin({ left: $r('app.string.lpx_16'), right: $r('app.string.lpx_4') })
                .onClick(() => {
                  this.keyword = ''
                })
            }
          }
          .layoutWeight(1)
          .height($r('app.string.lpx_68'))
          .padding({ left: $r('app.string.lpx_22'), right: $r('app.string.lpx_22') })
          .backgroundColor($r('app.color.color_F5F5F5'))
          .borderRadius($r('app.string.lpx_34'))
          .alignItems(VerticalAlign.Center)

          Text('取消')
            .height($r('app.string.lpx_112'))
            .padding({
              top: $r('app.string.lpx_36'),
              bottom: $r('app.string.lpx_36'),
              left: $r('app.string.lpx_32'),
              right: $r('app.string.lpx_32')
            })
            .fontSize(lpx2fp(32))
            .fontColor($r('app.color.color_333333'))
            .textAlign(TextAlign.Center)
            .onClick(() => {
              NavigationUtils.back()
            })
        }
        .width(Constants.FULL_PARENT)
        .height($r('app.string.lpx_112'))
        .padding({ left: $r('app.string.lpx_32') })
        .alignItems(VerticalAlign.Center)

        Scroll() {
          Column() {
            if (this.historyList.length > 0) {
              this.HistorySection()
            }
            this.HotSection()
          }
          .width(Constants.FULL_PARENT)
          .padding({ bottom: $r('app.string.lpx_40') })
        }
        .layoutWeight(1)
        .width(Constants.FULL_PARENT)
        .align(Alignment.Top)
        .scrollBar(BarState.Off)
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .padding({ top: $r('app.string.lpx_80') })
      .backgroundColor($r('app.color.white'))
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack
    })
  }

  /** 搜索历史：标题行 + 流式标签 */
  @Builder
  HistorySection() {
    Column() {
      Row() {
        Text('搜索历史')
          .layoutWeight(1)
          .fontSize(lpx2fp(32))
          .fontColor($r('app.color.color_333333'))
        Image($r('app.media.ic_delete_search_keyword'))
          .width($r('app.string.lpx_40'))
          .height($r('app.string.lpx_40'))
          .objectFit(ImageFit.Contain)
          .onClick(() => {
            this.clearHistory()
          })
      }
      .width(Constants.FULL_PARENT)
      .padding({ left: $r('app.string.lpx_32'), right: $r('app.string.lpx_32') })
      .alignItems(VerticalAlign.Center)

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.historyList, (item: SearchKeywordEntity) => {
          Text(item.keyword)
            .fontSize(lpx2fp(24))
            .fontColor($r('app.color.color_777777'))
            .backgroundColor($r('app.color.color_EAEAEA'))
            .borderRadius($r('app.string.lpx_26'))
            .padding({
              top: $r('app.string.lpx_8'),
              bottom: $r('app.string.lpx_8'),
              left: $r('app.string.lpx_30'),
              right: $r('app.string.lpx_30')
            })
            .margin({ right: $r('app.string.lpx_10'), bottom: $r('app.string.lpx_20') })
            .onClick(() => {
              this.keyword = item.keyword
              this.searchAction()
            })
        }, (item: SearchKeywordEntity) => `${item.keyword}_${item.createDate}`)
      }
      .width(Constants.FULL_PARENT)
      .padding({ left: $r('app.string.lpx_32'), right: $r('app.string.lpx_32') })
      .margin({ top: $r('app.string.lpx_20') })
    }
    .width(Constants.FULL_PARENT)
    .margin({ top: $r('app.string.lpx_22') })
  }

  /** 热榜：横向滑动排行卡片 */
  @Builder
  HotSection() {
    Scroll() {
      Row() {
        ForEach(this.hotList, (group: FollowItem, groupIndex: number) => {
          this.HotCard(group, groupIndex)
        }, (group: FollowItem, index?: number) => `${group.data?.header?.id ?? 0}_${index}`)
      }
      .padding({ left: $r('app.string.lpx_20'), right: $r('app.string.lpx_20') })
      .alignItems(VerticalAlign.Top)
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width(Constants.FULL_PARENT)
    .margin({ top: $r('app.string.lpx_40') })
  }

  @Builder
  HotCard(group: FollowItem, groupIndex: number) {
    Column() {
      Text() {
        ImageSpan($r('app.media.ic_hot_fire'))
          .width($r('app.string.lpx_32'))
          .height($r('app.string.lpx_32'))
          .verticalAlign(ImageSpanAlignment.CENTER)
          .margin({ right: $r('app.string.lpx_8') })
        Span(group.data?.header?.description ?? '')
          .fontSize(lpx2fp(32))
          .fontColor($r('app.color.color_333333'))
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_80'))
      .padding({ left: $r('app.string.lpx_20'), right: $r('app.string.lpx_20') })
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
      .textAlign(TextAlign.Start)

      ForEach(group.data?.itemList ?? [], (item: DramaItemInfo, index: number) => {
        this.HotRow(item, index, group.data?.itemList ?? [])
      }, (item: DramaItemInfo, index?: number) => `${item.data?.id ?? 0}_${index}`)
    }
    .width($r('app.string.lpx_520'))
    .margin({ right: $r('app.string.lpx_20') })
    .borderRadius($r('app.string.lpx_24'))
    .clip(true)
    .padding({ bottom: $r('app.string.lpx_10') })
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [[this.cardColor(groupIndex), 0.0], [$r('app.color.white'), 1.0]]
    })
  }

  @Builder
  HotRow(item: DramaItemInfo, index: number, list: DramaItemInfo[]) {
    Row() {
      Stack({ alignContent: Alignment.TopStart }) {
        Image(this.coverSrc(item))
          .width($r('app.string.lpx_120'))
          .height($r('app.string.lpx_160'))
          .objectFit(ImageFit.Cover)
          .borderRadius($r('app.string.lpx_8'))
          .backgroundColor($r('app.color.color_CCCCCC'))

        Text(`${index + 1}`)
          .width($r('app.string.lpx_40'))
          .height($r('app.string.lpx_40'))
          .padding({ top: $r('app.string.lpx_6'), bottom: $r('app.string.lpx_6') })
          .textAlign(TextAlign.Center)
          .fontSize(lpx2fp(28))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.white'))
          .backgroundColor(this.hotRankColor(index))
          .borderRadius({ topLeft: $r('app.string.lpx_12'), bottomRight: $r('app.string.lpx_12') })
      }
      .width($r('app.string.lpx_120'))
      .height($r('app.string.lpx_160'))

      Column() {
        Text(DramaUiUtil.titleOf(item))
          .width(Constants.FULL_PARENT)
          .fontSize(lpx2fp(28))
          .fontColor($r('app.color.color_333333'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: $r('app.string.lpx_10') })

        Text(DramaUiUtil.categoryOf(item))
          .fontSize(lpx2fp(24))
          .fontColor($r('app.color.color_777777'))
          .maxLines(1)
          .margin({ top: $r('app.string.lpx_8') })

        Blank()

        Text() {
          ImageSpan($r('app.media.ic_fire_grey'))
            .width($r('app.string.lpx_24'))
            .height($r('app.string.lpx_24'))
            .verticalAlign(ImageSpanAlignment.CENTER)
            .margin({ right: $r('app.string.lpx_4') })
          Span(DramaShowUtil.formatPopularityNumber(item.data?.consumption?.shareCount))
            .fontSize(lpx2fp(28))
            .fontColor($r('app.color.color_777777'))
        }
        .margin({ bottom: $r('app.string.lpx_10') })
      }
      .height($r('app.string.lpx_160'))
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: $r('app.string.lpx_20') })
    }
    .width(Constants.FULL_PARENT)
    .padding($r('app.string.lpx_10'))
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      NavigationUtils.goPlay(list, index)
    })
  }
}
