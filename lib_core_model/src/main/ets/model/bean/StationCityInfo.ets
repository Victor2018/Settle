/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: StationCityInfo
 * Author: Victor
 * Date: 2026/11/19 13:50
 * Description: 
 * -----------------------------------------------------------------
 */
import { StationInfo } from "./StationInfo"

export class StationCityInfo {
  cityCode?: string
  cityName?: string
  stationList?: StationInfo[]//JSON.parse 反解出来的是数组，不能使用 @kit.ArkTS 的 List
}