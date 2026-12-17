/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: HomeRecommendList
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 首页推荐播放流：随机分类首屏加载、下拉刷新、滑到底部附近自动加载下一页，
 *              竖向整屏滑动播放；切走 Tab、被业务页覆盖或离开当前页时暂停并保存进度
 * -----------------------------------------------------------------
 */
import { ApiError, Constants, DramaHomeVM, DramaItemInfo, PageListData } from 'lib_core_model'
import {
  HOST_VISIBLE_STORAGE_KEY,
  NavigationUtils,
  TAB_ACTIVE_STORAGE_KEY,
  TabIds,
  ToastUtils
} from 'lib_common'
import { setHomeRecommendForeground, setHomeRecommendIndex } from '../model/HomeRecommendState'
import RecommendPlayCell from './RecommendPlayCell'

@Component
export default struct HomeRecommendList {
  private TAG = 'HomeRecommendList'
  private readonly CATEGORY_IDS: number[] = [2, 4, 6, 8, 10, 12, 14, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 38]
  @State items: DramaItemInfo[] = []
  @State currentIndex: number = 0
  @State isRefreshing: boolean = false
  /** 每次替换列表时自增，使列表项重建并刷新内容 */
  @State listVersion: number = 0
  /** 剧单 / 推荐子页是否选中，切到剧单时暂停播放 */
  @Prop @Watch('onPlayStateChange') pageVisible: boolean = true
  /** 当前激活的底部 Tab（带时间戳），切离首页时暂停播放 */
  @StorageLink(TAB_ACTIVE_STORAGE_KEY) @Watch('onPlayStateChange') activeBottomTab: string = ''
  /** 主页面是否可见：被播放页等业务页覆盖时为 false */
  @StorageLink(HOST_VISIBLE_STORAGE_KEY) @Watch('onPlayStateChange') hostVisible: boolean = true
  private swiperController: SwiperController = new SwiperController()
  private loading: boolean = false
  private currentPage: number = 1

  aboutToAppear(): void {
    this.syncPlayState()
    this.publishIndex(0)
    this.loadFirst()
  }

  aboutToDisappear(): void {
    setHomeRecommendForeground(false)
  }

  private randomCategoryId(): number {
    const index: number = Math.floor(Math.random() * this.CATEGORY_IDS.length)
    return this.CATEGORY_IDS[index]
  }

  /** 当前推荐列表是否处于前台可播放状态 */
  private isPageActive(): boolean {
    const activeTabId: string = this.activeBottomTab.split(':')[0]
    return this.pageVisible && this.hostVisible && activeTabId === TabIds.HOME
  }

  /** 同步推荐流前台可播放状态：子页选中、首页 Tab 激活且主页面可见时才播放 */
  private syncPlayState(): void {
    setHomeRecommendForeground(this.isPageActive())
  }

  onPlayStateChange(): void {
    this.syncPlayState()
  }

  /** 发布当前页索引并按需追加下一页 */
  private publishIndex(index: number): void {
    this.currentIndex = index
    setHomeRecommendIndex(index)
  }

  /** 首屏加载：随机分类拉取推荐播放列表并替换当前数据 */
  private async loadFirst(): Promise<void> {
    this.currentPage = 1
    await this.fetchList(false)
  }

  /** 下拉刷新：随机换一个分类重新拉取首屏 */
  private async refresh(): Promise<void> {
    this.currentPage = 1
    await this.fetchList(false)
    this.isRefreshing = false
  }

  /** 滑到尾部附近时追加下一页推荐内容 */
  private async loadMore(): Promise<void> {
    if (this.loading) {
      return
    }
    this.loading = true
    try {
      this.currentPage++
      await this.fetchList(true)
    } finally {
      this.loading = false
    }
  }

  /**
   * 拉取推荐播放列表
   * @param append true 追加到当前列表尾部，false 替换并回到第一页
   */
  private async fetchList(append: boolean): Promise<void> {
    try {
      const res: PageListData<DramaItemInfo> = await DramaHomeVM.fetchHomePlaying(this.randomCategoryId())
      const list: DramaItemInfo[] = res.itemList ?? []
      if (append) {
        if (list.length > 0) {
          this.items = this.items.concat(list)
        }
      } else {
        this.listVersion++
        this.items = list
        this.publishIndex(0)
      }
    } catch (err) {
      const error: ApiError = err as ApiError
      ToastUtils.show(error.message)
    }
  }

  build() {
    Refresh({ refreshing: $$this.isRefreshing }) {
      Swiper(this.swiperController) {
        ForEach(this.items, (item: DramaItemInfo, index: number) => {
          RecommendPlayCell({
            item: item,
            pageIndex: index,
            onPlayAll: (playPosition: number) => {
              NavigationUtils.goPlay(this.items, index, playPosition)
            }
          })
        }, (item: DramaItemInfo, index?: number) => `${this.listVersion}_${item.data?.id ?? 0}_${index}`)
      }
      .vertical(true)
      .index(this.currentIndex)
      .indicator(false)
      .loop(false)
      .cachedCount(1)
      .duration(300)
      .onChange((index: number) => {
        this.publishIndex(index)
        if (this.items.length > 0 && index >= this.items.length - 2) {
          this.loadMore()
        }
      })
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
    }
    .onRefreshing(() => {
      this.refresh()
    })
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.color_000000'))
  }
}
