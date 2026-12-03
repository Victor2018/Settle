/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OrderDS
 * Author: Victor
 * Date: 2026/12/01 10:00
 * Description: 采购商订单数据源：调 OrderService，分流由 AbsDS 统一完成
 * -----------------------------------------------------------------
 */
import { AbsDS } from 'lib_http'
import { QueryOrderCountReq } from '../model/request/QueryOrderCountReq'
import { OrderCountData } from '../model/bean/OrderCountData'
import ApiClient from '../service/ApiClient'

class OrderDS extends AbsDS {

  /** 查询订单数量统计 */
  queryOrderCount(body: QueryOrderCountReq): Promise<OrderCountData> {
    return this.dispatch(ApiClient.order().queryOrderCount(body))
  }
}

export default new OrderDS()
