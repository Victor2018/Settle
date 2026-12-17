/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DramaHomeVM
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 短剧首页业务：剧单 / 推荐列表及其翻页请求
 * -----------------------------------------------------------------
 */
import { FollowItem } from '../model/bean/FollowItem'
import { DramaItemInfo } from '../model/bean/DramaItemInfo'
import { PageListData } from '../model/bean/PageListData'
import DramaHomeDS from '../datasource/DramaHomeDS'

class DramaHomeVM {

  /**
   * 获取剧单列表
   * @param nextPageUrl 为空取首屏，否则取该地址的下一页
   */
  fetchDramaList(nextPageUrl?: string): Promise<PageListData<FollowItem>> {
    if (nextPageUrl && nextPageUrl.length > 0) {
      return DramaHomeDS.fetchDramaListNext(nextPageUrl)
    }
    return DramaHomeDS.fetchDramaList()
  }

  /**
   * 获取首页推荐播放列表
   * @param id          分类 id
   * @param nextPageUrl 为空取首屏，否则取该地址的下一页
   */
  fetchHomePlaying(id: number, nextPageUrl?: string): Promise<PageListData<DramaItemInfo>> {
    if (nextPageUrl && nextPageUrl.length > 0) {
      return DramaHomeDS.fetchHomePlayingNext(nextPageUrl)
    }
    return DramaHomeDS.fetchHomePlaying(id)
  }
}

export default new DramaHomeVM()
