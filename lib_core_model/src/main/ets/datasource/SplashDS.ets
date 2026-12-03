/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SplashDS
 * Author: Victor
 * Date: 2026/11/26 14:00
 * Description: 启动流程数据源（城市站点），分流由 AbsDS 统一完成
 * -----------------------------------------------------------------
 */
import { AbsDS } from 'lib_http'
import { StationCityReq } from '../model/request/StationCityReq'
import { GetStationByLocationReq } from '../model/request/GetStationByLocationReq'
import { StationCityInfo } from '../model/bean/StationCityInfo'
import { StationInfo } from '../model/bean/StationInfo'
import ApiClient from '../service/ApiClient'

class SplashDS extends AbsDS {

  /** 查询城市站点列表 */
  listCityStation(body: StationCityReq): Promise<StationCityInfo[]> {
    return this.dispatch(ApiClient.splash().listCityStation(body))
  }

  /** 按定位查询站点 */
  getStationByLocation(body: GetStationByLocationReq): Promise<StationInfo> {
    return this.dispatch(ApiClient.splash().getStationByLocation(body))
  }
}

export default new SplashDS()