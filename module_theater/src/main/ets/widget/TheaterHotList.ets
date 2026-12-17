/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterHotList
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 热榜子榜列表：按子榜类型请求分页数据并渲染榜单条目
 * -----------------------------------------------------------------
 */
import { ApiError, Constants, DramaItemInfo, HotType, PageListData, TheaterVM } from 'lib_core_model'
import { LMList, LoadEndLayout, lpx2fp, NavigationUtils, RefreshConfig, ToastUtils } from 'lib_common'
import TheaterDramaCell from './TheaterDramaCell'

@Component
export default struct TheaterHotList {
  /** 本列表对应的子榜类型 */
  @Prop hotType: number = HotType.RECOMMEND
  /** 当前子榜是否选中：选中时才加载数据 */
  @Prop @Watch('onActiveChange') active: boolean = true
  @State refreshConfig: RefreshConfig<object> = new RefreshConfig<object>()
  private TAG = 'TheaterHotList'
  /** 下一页地址，与上一次比较判断是否还有更多 */
  private nextPageUrl: string = ''
  /** 请求序号：丢弃过期响应 */
  private requestId: number = 0
  /** 是否已发起过首次加载 */
  private hasLoaded: boolean = false

  aboutToAppear(): void {
    if (this.active) {
      this.loadPage(true)
    }
  }

  onActiveChange(): void {
    if (this.active && !this.hasLoaded) {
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
      const res: PageListData<DramaItemInfo> = await TheaterVM.fetchHotList(this.hotType, requestUrl)
      if (token !== this.requestId) {
        return
      }
      let list: DramaItemInfo[] = res.itemList ?? []
      if (this.hotType === HotType.NEW) {
        list = list.filter((item: DramaItemInfo) => item.type !== 'textCard')
      }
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
          this.HotItemLayout(item as DramaItemInfo, index)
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

  /** 热榜榜单条目：自定义组件需在 @Builder 内创建，直接写在回调里不会被编译为组件构建 */
  @Builder
  HotItemLayout(item: DramaItemInfo, index: number) {
    TheaterDramaCell({
      item: item,
      rankIndex: index,
      showHeat: this.hotType !== HotType.RECOMMEND,
      heatSearch: this.hotType === HotType.SEARCH,
      nested: this.hotType === HotType.NEW,
      limitRank: true,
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
