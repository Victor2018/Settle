/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SplashVM
 * Author: Victor
 * Date: 2026/11/26 10:00
 * Description: 启动流程业务（城市站点选择）+ 选站结果落地
 * -----------------------------------------------------------------
 */
import { StationCityReq } from '../model/request/StationCityReq'
import { GetStationByLocationReq } from '../model/request/GetStationByLocationReq'
import { StationCityInfo } from '../model/bean/StationCityInfo'
import { StationInfo } from '../model/bean/StationInfo'
import SplashDS from '../datasource/SplashDS'
import AppModule from '../module/AppModule'

class SplashVM {

  /** 查询城市站点列表 */
  sendStationCityRequest(body: StationCityReq): Promise<StationCityInfo[]> {
    return SplashDS.listCityStation(body)
  }

  /** 按定位查询站点，只返回站点数据 */
  sendStationByLocationRequest(body: GetStationByLocationReq): Promise<StationInfo> {
    return SplashDS.getStationByLocation(body)
  }

  /**
   * 定位选站并落地结果：查询站点 → 保存系统标记与站点 id
   * @returns 系统标记（1 新系统 / 2 老系统 / 0 未开通），页面据此决定跳转
   */
  async queryStationByLocationAndSave(body: GetStationByLocationReq): Promise<number> {
    const data: StationInfo = await this.sendStationByLocationRequest(body)
    const systemFlag: number = data.systemFlag ?? 0
    await this.saveStationChoice(data.id, systemFlag)
    return systemFlag
  }

  /**
   * 保存选站结果（系统标记 + 站点 id），写盘收口在 AppModule.saveSiteChoice()
   * @param stationId  站点 id
   * @param systemFlag 系统标记：1 新系统 / 2 老系统
   */
  async saveStationChoice(stationId: string | undefined, systemFlag: number): Promise<void> {
    await AppModule.saveSiteChoice(systemFlag, `${stationId ?? ''}`)
  }
}

export default new SplashVM()