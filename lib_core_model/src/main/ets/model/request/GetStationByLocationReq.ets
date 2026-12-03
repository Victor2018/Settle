/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: GetStationByLocationReq
 * Author: Victor
 * Date: 2026/11/20 10:05
 * Description: 
 * -----------------------------------------------------------------
 */
import { BaseReq } from "./BaseReq"

export class GetStationByLocationReq extends BaseReq {
  longitude?: number
  latitude?: number
}