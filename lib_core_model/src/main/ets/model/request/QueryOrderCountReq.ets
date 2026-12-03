/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: QueryOrderCountReq
 * Author: Victor
 * Date: 2026/12/01 10:00
 * Description: 查询订单数量统计请求参数
 * -----------------------------------------------------------------
 */
import { BaseReq } from "./BaseReq"

export class QueryOrderCountReq extends BaseReq {
  startTime?: string//开始时间
  endTime?: string//结束时间
}
