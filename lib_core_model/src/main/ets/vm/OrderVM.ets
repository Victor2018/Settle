/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OrderVM
 * Author: Victor
 * Date: 2026/12/01 10:00
 * Description: 采购商订单业务：订单数量统计的请求组装；
 *              响应分流与会话失效由 lib_http/datasource/AbsDS 统一处理
 * -----------------------------------------------------------------
 */
import { QueryOrderCountReq } from '../model/request/QueryOrderCountReq'
import { OrderCountData } from '../model/bean/OrderCountData'
import OrderDS from '../datasource/OrderDS'

class OrderVM {

  /** 查询订单数量统计，只发请求不落地 */
  sendQueryOrderCountRequest(body: QueryOrderCountReq): Promise<OrderCountData> {
    return OrderDS.queryOrderCount(body)
  }

  /** 查询全部订单数量统计（不限时间）：空请求体的组装收在这里，页面直接调 */
  sendOrderCountRequest(): Promise<OrderCountData> {
    return OrderDS.queryOrderCount(new QueryOrderCountReq())
  }

  /** 按时间范围查询订单数量统计：传空串表示不限时间，请求体组装收在这里 */
  queryOrderCountByTimeRange(startTime: string, endTime: string): Promise<OrderCountData> {
    const body = new QueryOrderCountReq()
    body.startTime = startTime
    body.endTime = endTime
    return OrderDS.queryOrderCount(body)
  }
}

export default new OrderVM()
