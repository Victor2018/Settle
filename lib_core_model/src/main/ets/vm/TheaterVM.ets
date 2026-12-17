/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterVM
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 短剧剧场业务：热榜四子榜、找剧分类榜单及其翻页请求
 * -----------------------------------------------------------------
 */
import { DramaItemInfo } from '../model/bean/DramaItemInfo'
import { HotType } from '../model/bean/HotType'
import { PageListData } from '../model/bean/PageListData'
import TheaterDS from '../datasource/TheaterDS'

class TheaterVM {

  /**
   * 获取热榜列表
   * @param type        热榜类型（见 HotType：推荐 / 热播 / 新剧 / 热搜）
   * @param nextPageUrl 为空取首屏，否则取该地址的下一页
   */
  fetchHotList(type: number, nextPageUrl?: string): Promise<PageListData<DramaItemInfo>> {
    const isNext: boolean = !!nextPageUrl && nextPageUrl.length > 0
    switch (type) {
      case HotType.PLAY:
        return isNext ? TheaterDS.fetchHotPlayNext(nextPageUrl ?? '') : TheaterDS.fetchHotPlay()
      case HotType.NEW:
        return isNext ? TheaterDS.fetchHotNewNext(nextPageUrl ?? '') : TheaterDS.fetchHotNew()
      case HotType.SEARCH:
        return isNext ? TheaterDS.fetchHotSearchNext(nextPageUrl ?? '') : TheaterDS.fetchHotSearch()
      case HotType.RECOMMEND:
      default:
        return isNext ? TheaterDS.fetchHotRecommendNext(nextPageUrl ?? '') : TheaterDS.fetchHotRecommend()
    }
  }

  /**
   * 获取找剧（分类榜单）列表
   * @param nextPageUrl 为空取首屏，否则取该地址的下一页
   */
  fetchRanking(nextPageUrl?: string): Promise<PageListData<DramaItemInfo>> {
    if (nextPageUrl && nextPageUrl.length > 0) {
      return TheaterDS.fetchRankingNext(nextPageUrl)
    }
    return TheaterDS.fetchRanking()
  }

  /**
   * 获取找剧推荐列表
   * @param nextPageUrl 为空取首屏，否则取该地址的下一页
   */
  fetchFound(nextPageUrl?: string): Promise<PageListData<DramaItemInfo>> {
    if (nextPageUrl && nextPageUrl.length > 0) {
      return TheaterDS.fetchFoundNext(nextPageUrl)
    }
    return TheaterDS.fetchFound()
  }
}

export default new TheaterVM()
