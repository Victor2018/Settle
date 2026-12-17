/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterService
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 短剧剧场接口声明
 * -----------------------------------------------------------------
 */
import { BaseRes, HttpClient } from 'lib_http'
import { DramaApi } from '../api/DramaApi'
import { TheaterApi } from '../api/TheaterApi'
import { PageListData } from '../model/bean/PageListData'
import { DramaItemInfo } from '../model/bean/DramaItemInfo'

export default class TheaterService {

  /** 找剧（分类榜单） */
  fetchRanking(): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, TheaterApi.RANKING)
  }

  /** 找剧下一页 */
  fetchRankingNext(nextPageUrl: string): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, nextPageUrl)
  }

  /** 找剧推荐 */
  fetchFound(): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, TheaterApi.FOUND)
  }

  /** 找剧推荐下一页 */
  fetchFoundNext(nextPageUrl: string): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, nextPageUrl)
  }

  /** 推荐榜 */
  fetchHotRecommend(): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, TheaterApi.HOT_RECOMMEND)
  }

  /** 推荐榜下一页 */
  fetchHotRecommendNext(nextPageUrl: string): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, nextPageUrl)
  }

  /** 热播榜 */
  fetchHotPlay(): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, TheaterApi.HOT_PLAY)
  }

  /** 热播榜下一页 */
  fetchHotPlayNext(nextPageUrl: string): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, nextPageUrl)
  }

  /** 新剧榜 */
  fetchHotNew(): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, TheaterApi.HOT_NEW)
  }

  /** 新剧榜下一页 */
  fetchHotNewNext(nextPageUrl: string): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, nextPageUrl)
  }

  /** 热搜榜 */
  fetchHotSearch(): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, TheaterApi.HOT_SEARCH)
  }

  /** 热搜榜下一页 */
  fetchHotSearchNext(nextPageUrl: string): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, nextPageUrl)
  }
}
