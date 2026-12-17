/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterFoundList
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 找剧分类列表：按分类刷新分页榜单并渲染条目
 * -----------------------------------------------------------------
 */
import { ApiError, Constants, DramaItemInfo, PageListData, TheaterVM } from 'lib_core_model'
import { LMList, LoadEndLayout, lpx2fp, NavigationUtils, RefreshConfig, ToastUtils } from 'lib_common'
import { THEATER_FOUND_INDEX_KEY } from '../utils/TheaterFoundState'
import TheaterDramaCell from './TheaterDramaCell'

@Component
export default struct TheaterFoundList {
  /** 本列表对应的分类索引 */
  @Prop categoryIndex: number = 0
  /** 当前选中的分类索引：与本列表分类一致时才加载数据 */
  @StorageLink(THEATER_FOUND_INDEX_KEY) @Watch('onActiveChange') activeIndex: number = 0
  @State refreshConfig: RefreshConfig<object> = new RefreshConfig<object>()
  private TAG = 'TheaterFoundList'
  /** 下一页地址，与上一次比较判断是否还有更多 */
  private nextPageUrl: string = ''
  /** 请求序号：丢弃过期响应 */
  private requestId: number = 0
  /** 是否已发起过首次加载 */
  private hasLoaded: boolean = false

  aboutToAppear(): void {
    if (this.activeIndex === this.categoryIndex) {
      this.loadPage(true)
    }
  }

  onActiveChange(): void {
    if (this.activeIndex === this.categoryIndex && !this.hasLoaded) {
      this.loadPage(true)
    }
  }

  private async loadPage(isRefresh: boolean): Promise<void> {
    this.hasLoaded = true
    if (isRefresh) {
      this.refreshConfig.currentPage = 1
    }
    const requestUrl: string = isRefresh ? '' : this.nextPageUrl
    const token: number = ++this.requestId
    try {
      const res: PageListData<DramaItemInfo> = await TheaterVM.fetchRanking(requestUrl)
      if (token !== this.requestId) {
        return
      }
      const list: DramaItemInfo[] = (res.itemList ?? []).filter((item: DramaItemInfo) => item.type !== 'textCard')
      const nextUrl: string = res.nextPageUrl ?? ''
      const hasMore: boolean = nextUrl.length > 0 && nextUrl !== this.nextPageUrl
      this.nextPageUrl = nextUrl
      const data: object[] = []
      list.forEach((item: DramaItemInfo) => {
        data.push(item as object)
      })
      this.refreshConfig.setData(data, true)
      this.refreshConfig.hasMore = hasMore
    } catch (err) {
      if (token !== this.requestId) {
        return
      }
      const error: ApiError = err as ApiError
      ToastUtils.show(error.message)
      if (this.refreshConfig.data.length === 0) {
        this.refreshConfig.setData([], false)
      }
    }
  }

  private openDrama(position: number): void {
    const list: DramaItemInfo[] = []
    this.refreshConfig.data.forEach((item: object) => {
      list.push(item as DramaItemInfo)
    })
    NavigationUtils.goPlay(list, position)
  }

  build() {
    Column() {
      LMList({
        refreshConfig: this.refreshConfig,
        itemLayout: (item: object, index: number) => {
          this.FoundItemLayout(item as DramaItemInfo, index)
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
    .padding({ top: $r('app.string.lpx_10'), bottom: $r('app.string.lpx_10') })
  }

  /** 找剧榜单条目：自定义组件需在 @Builder 内创建，直接写在回调里不会被编译为组件构建 */
  @Builder
  FoundItemLayout(item: DramaItemInfo, index: number) {
    TheaterDramaCell({
      item: item,
      rankIndex: index,
      showHeat: true,
      heatSearch: false,
      nested: true,
      limitRank: false,
      onSelect: (drama: DramaItemInfo, position: number): void => {
        this.openDrama(position)
      }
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
