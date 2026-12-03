/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OrderService
 * Author: Victor
 * Date: 2026/12/01 10:00
 * Description: 采购商订单接口，只描述“调哪个接口、传什么参数”，
 *              成功/失败分流与业务处理由 vm/OrderVM 负责
 * -----------------------------------------------------------------
 */
import { BaseRes, HttpClient } from 'lib_http'
import { QueryOrderCountReq } from '../model/request/QueryOrderCountReq'
import { OrderCountData } from '../model/bean/OrderCountData'
import { OrderApi } from '../api/OrderApi'

export default class OrderService {

  /** 查询订单数量统计 */
  queryOrderCount(body: QueryOrderCountReq): Promise<BaseRes<OrderCountData>> {
    return HttpClient.post<OrderCountData>(OrderApi.QUERY_ORDER_COUNT, body)
  }
}
