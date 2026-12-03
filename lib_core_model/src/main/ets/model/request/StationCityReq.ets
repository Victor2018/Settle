/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: StationCityReq
 * Author: Victor
 * Date: 2026/11/27 14:48
 * Description: 站点城市请求参数：id 与新老系统标记
 * -----------------------------------------------------------------
 */

import { BaseReq } from "./BaseReq"

export class StationCityReq extends BaseReq {
  id?: number
  systemFlag?: number//系统标记：1-新系统 2-老系统
}