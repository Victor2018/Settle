/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: StationInfo
 * Author: Victor
 * Date: 2026/11/19 13:52
 * Description: 
 * -----------------------------------------------------------------
 */

export class StationInfo {
  id?: string
  stationName?: string
  stationCode?: string
  abbreviation?: string
  businessCoverage?: string
  stationType?: number
  address?: string
  longitude?: number
  latitude?: number
  provinceCode?: string
  cityCode?: string
  systemFlag?: number//对应系统标记：1-新；2-旧
  showPriceFlag?: boolean
  createTime?: string//创建时间
  sort?: number//排序号
  stationModel?: number//站点模式
}