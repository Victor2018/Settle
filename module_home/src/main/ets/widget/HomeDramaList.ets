/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: HomeDramaList
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 首页剧单列表：分组标题 + 横滑海报卡片，支持下拉刷新与上拉加载更多
 * -----------------------------------------------------------------
 */
import { ApiError, Constants, DramaHomeVM, DramaItemInfo, FollowItem, PageListData } from 'lib_core_model'
import { LMList, LoadEndLayout, lpx2fp, NavigationUtils, RefreshConfig, ToastUtils } from 'lib_common'
import DramaUiUtil from '../utils/DramaUiUtil'

@Component
export default struct HomeDramaList {
  private TAG = 'HomeDramaList'
  @State refreshConfig: RefreshConfig<object> = new RefreshConfig<object>()
  /** 下一页地址，与上一次比较判断是否还有更多 */
  private nextPageUrl: string = ''

  aboutToAppear(): void {
    this.loadPage(true)
  }

  private async loadPage(isRefresh: boolean): Promise<void> {
    if (isRefresh) {
      this.refreshConfig.currentPage = 1
    }
    const requestUrl: string = isRefresh ? '' : this.nextPageUrl
    try {
      const res: PageListData<FollowItem> = await DramaHomeVM.fetchDramaList(requestUrl)
      const list: FollowItem[] = res.itemList ?? []
      const nextUrl: string = res.nextPageUrl ?? ''
      const hasMore: boolean = nextUrl.length > 0 && nextUrl !== this.nextPageUrl
      this.nextPageUrl = nextUrl
      const data: object[] = []
      list.forEach((item: FollowItem) => {
        data.push(item as object)
      })
      this.refreshConfig.setData(data, true)
      this.refreshConfig.hasMore = hasMore
    } catch (err) {
      const error: ApiError = err as ApiError
      ToastUtils.show(error.message)
      // 已有数据时保留当前列表，仅在无数据时进入失败视图
      if (this.refreshConfig.data.length === 0) {
        this.refreshConfig.setData([], false)
      }
    }
  }

  build() {
    Column() {
      LMList({
        refreshConfig: this.refreshConfig,
        itemLayout: (item: object, index: number) => {
          this.DramaGroup(item as FollowItem, index)
        },
        emptyLayout: () => {
          this.EmptyBuilder()
        },
        loadEndLayout: () => {
          this.LoadEndBuilder()
        },
        onRefresh: (): void => {
          this.loadPage(true)
        },
        onLoadMore: (): void => {
          this.loadPage(false)
        }
      })
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
    .padding({ top: $r('app.string.lpx_158') })
    .backgroundColor($r('app.color.color_000000'))
  }

  /** 剧单分组：标题 + 横滑卡片 */
  @Builder
  DramaGroup(item: FollowItem, groupIndex: number) {
    Column() {
      Text(item.data?.header?.description ?? '')
        .width(Constants.FULL_PARENT)
        .fontSize(lpx2fp(32))
        .fontColor($r('app.color.white'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .padding({ left: $r('app.string.lpx_32'), right: $r('app.string.lpx_32') })
        .margin({ top: groupIndex === 0 ? $r('app.string.lpx_20') : $r('app.string.lpx_40') })

      Scroll() {
        Row() {
          ForEach(item.data?.itemList ?? [], (drama: DramaItemInfo, index: number) => {
            this.DramaCard(drama, item.data?.itemList ?? [], index)
          }, (drama: DramaItemInfo, index?: number) => `${drama.data?.id ?? 0}_${index}`)
        }
        .padding({ left: $r('app.string.lpx_32'), right: $r('app.string.lpx_32') })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width(Constants.FULL_PARENT)
      .margin({ top: $r('app.string.lpx_20') })
    }
    .width(Constants.FULL_PARENT)
    .padding({ bottom: $r('app.string.lpx_10') })
    .alignItems(HorizontalAlign.Start)
  }

  /** 剧单卡片：海报 + 标题 */
  @Builder
  DramaCard(drama: DramaItemInfo, list: DramaItemInfo[], index: number) {
    Column() {
      Image(DramaUiUtil.coverUrlOf(drama).length > 0 ? DramaUiUtil.coverUrlOf(drama) : $r('app.media.img_placeholder_vertical'))
        .width($r('app.string.lpx_298'))
        .height($r('app.string.lpx_328'))
        .objectFit(ImageFit.Cover)
        .borderRadius({ topLeft: $r('app.string.lpx_12'), topRight: $r('app.string.lpx_12') })
        .backgroundColor($r('app.color.color_CCCCCC'))

      Text(DramaUiUtil.titleOf(drama))
        .width(Constants.FULL_PARENT)
        .padding({
          top: $r('app.string.lpx_10'),
          bottom: $r('app.string.lpx_10'),
          left: $r('app.string.lpx_10'),
          right: $r('app.string.lpx_10')
        })
        .fontSize(lpx2fp(28))
        .fontColor($r('app.color.color_333333'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .textAlign(TextAlign.Center)
    }
    .width($r('app.string.lpx_298'))
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_12'))
    .shadow({
      radius: 10,
      color: $r('app.color.color_1A000000'),
      offsetX: 0,
      offsetY: 4
    })
    .margin({ right: $r('app.string.lpx_32'), bottom: $r('app.string.lpx_5') })
    .onClick(() => {
      NavigationUtils.goPlay(list, index)
    })
  }

  @Builder
  EmptyBuilder() {
    Column() {
      Image($r('app.media.img_no_data'))
        .width($r('app.string.lpx_320'))
        .height($r('app.string.lpx_292'))
        .objectFit(ImageFit.Contain)
        .margin({ top: $r('app.string.lpx_200') })
      Text('暂无相关内容~')
        .fontSize(lpx2fp(28))
        .fontColor($r('app.color.color_999999'))
        .margin({ top: $r('app.string.lpx_40') })
    }
    .width(Constants.FULL_PARENT)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  LoadEndBuilder() {
    LoadEndLayout()
  }
}
