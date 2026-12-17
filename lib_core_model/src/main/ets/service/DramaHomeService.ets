/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DramaHomeService
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 短剧首页接口声明
 * -----------------------------------------------------------------
 */
import { HashMap } from '@kit.ArkTS'
import { BaseRes, HttpClient } from 'lib_http'
import { DramaApi } from '../api/DramaApi'
import { PageListData } from '../model/bean/PageListData'
import { FollowItem } from '../model/bean/FollowItem'
import { DramaItemInfo } from '../model/bean/DramaItemInfo'
import DeviceUtil from '../utils/DeviceUtil'

export default class DramaHomeService {

  /** 剧单列表 */
  fetchDramaList(): Promise<BaseRes<PageListData<FollowItem>>> {
    return HttpClient.getByDomain<PageListData<FollowItem>>(DramaApi.BASE_URL, DramaApi.DRAMA_LIST)
  }

  /** 剧单列表下一页（nextPageUrl 为完整地址） */
  fetchDramaListNext(nextPageUrl: string): Promise<BaseRes<PageListData<FollowItem>>> {
    return HttpClient.getByDomain<PageListData<FollowItem>>(DramaApi.BASE_URL, nextPageUrl)
  }

  /** 首页推荐播放列表 */
  fetchHomePlaying(id: number): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    const params = new HashMap<string, string>()
    params.set('id', `${id}`)
    params.set('deviceModel', DeviceUtil.getDeviceName())
    params.set('udid', DramaApi.ACCESS_UDID)
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, DramaApi.HOME_PLAYING, params)
  }

  /** 首页推荐播放列表下一页（nextPageUrl 为完整地址，补必需访问标识） */
  fetchHomePlayingNext(nextPageUrl: string): Promise<BaseRes<PageListData<DramaItemInfo>>> {
    const params = new HashMap<string, string>()
    params.set('udid', DramaApi.ACCESS_UDID)
    return HttpClient.getByDomain<PageListData<DramaItemInfo>>(DramaApi.BASE_URL, nextPageUrl, params)
  }
}
