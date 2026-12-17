/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DramaHomeDS
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 短剧首页数据源：剧单 / 推荐列表及其翻页
 * -----------------------------------------------------------------
 */
import { AbsDS } from 'lib_http'
import { FollowItem } from '../model/bean/FollowItem'
import { DramaItemInfo } from '../model/bean/DramaItemInfo'
import { PageListData } from '../model/bean/PageListData'
import ApiClient from '../service/ApiClient'

class DramaHomeDS extends AbsDS {

  /** 剧单列表 */
  fetchDramaList(): Promise<PageListData<FollowItem>> {
    return this.dispatch(ApiClient.dramaHome().fetchDramaList())
  }

  /** 剧单列表下一页 */
  fetchDramaListNext(nextPageUrl: string): Promise<PageListData<FollowItem>> {
    return this.dispatch(ApiClient.dramaHome().fetchDramaListNext(nextPageUrl))
  }

  /** 首页推荐播放列表 */
  fetchHomePlaying(id: number): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.dramaHome().fetchHomePlaying(id))
  }

  /** 首页推荐播放列表下一页 */
  fetchHomePlayingNext(nextPageUrl: string): Promise<PageListData<DramaItemInfo>> {
    return this.dispatch(ApiClient.dramaHome().fetchHomePlayingNext(nextPageUrl))
  }
}

export default new DramaHomeDS()
