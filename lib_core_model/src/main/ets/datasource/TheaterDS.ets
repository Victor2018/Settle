/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterDS
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 短剧剧场数据源：热榜四子榜、找剧分类榜单及其翻页
 * -----------------------------------------------------------------
 */
import { AbsDS } from 'lib_http'
import { DramaItemInfo } from '../model/bean/DramaItemInfo'
import { PageListData } from '../model/bean/PageListData'
import ApiClient from '../service/ApiClient'

class TheaterDS extends AbsDS {

  /** 找剧（分类榜单） */
  fetchRanking(): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.theater().fetchRanking())
  }

  /** 找剧下一页 */
  fetchRankingNext(nextPageUrl: string): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.theater().fetchRankingNext(nextPageUrl))
  }

  /** 找剧推荐 */
  fetchFound(): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.theater().fetchFound())
  }

  /** 找剧推荐下一页 */
  fetchFoundNext(nextPageUrl: string): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.theater().fetchFoundNext(nextPageUrl))
  }

  /** 推荐榜 */
  fetchHotRecommend(): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.theater().fetchHotRecommend())
  }

  /** 推荐榜下一页 */
  fetchHotRecommendNext(nextPageUrl: string): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.theater().fetchHotRecommendNext(nextPageUrl))
  }

  /** 热播榜 */
  fetchHotPlay(): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.theater().fetchHotPlay())
  }

  /** 热播榜下一页 */
  fetchHotPlayNext(nextPageUrl: string): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.theater().fetchHotPlayNext(nextPageUrl))
  }

  /** 新剧榜 */
  fetchHotNew(): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.theater().fetchHotNew())
  }

  /** 新剧榜下一页 */
  fetchHotNewNext(nextPageUrl: string): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.theater().fetchHotNewNext(nextPageUrl))
  }

  /** 热搜榜 */
  fetchHotSearch(): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.theater().fetchHotSearch())
  }

  /** 热搜榜下一页 */
  fetchHotSearchNext(nextPageUrl: string): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.theater().fetchHotSearchNext(nextPageUrl))
  }
}

export default new TheaterDS()
