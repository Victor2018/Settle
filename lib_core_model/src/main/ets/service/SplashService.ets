/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SplashService
 * Author: Victor
 * Date: 2026/11/26 10:00
 * Description: 启动流程相关接口（城市站点）
 * -----------------------------------------------------------------
 */
import { BaseRes, HttpClient } from 'lib_http'
import { StationCityReq } from '../model/request/StationCityReq'
import { GetStationByLocationReq } from '../model/request/GetStationByLocationReq'
import { StationCityInfo } from '../model/bean/StationCityInfo'
import { StationInfo } from '../model/bean/StationInfo'
import { SplashApi } from '../api/SplashApi'

export default class SplashService {

  /** 查询城市站点列表 */
  listCityStation(body: StationCityReq): Promise<BaseRes<StationCityInfo[]>> {
    return HttpClient.post<StationCityInfo[]>(SplashApi.CITY_STATION, body)
  }

  /** 按定位查询站点 */
  getStationByLocation(body: GetStationByLocationReq): Promise<BaseRes<StationInfo>> {
    return HttpClient.post<StationInfo>(SplashApi.GET_STATION_BY_LOCATION, body)
  }
}