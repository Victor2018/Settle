/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OrderCountData
 * Author: Victor
 * Date: 2026/12/01 10:00
 * Description: 采购订单数量统计
 * -----------------------------------------------------------------
 */

export class OrderCountData {
  waitPayCount?: number// 待付款数量	integer(int64)
  waitDeliverCount?: number// 待发货数量	integer(int64)
  waitReceiveCount?: number// 待收货数量	integer(int64)
  waitCommentCount?: number// 待评价数量	integer(int64)
  cancelledCount?: number// 已取消/关闭数量	integer(int64)
  afterSaleCount?: number// 售后数量	integer(int64)
  totalCount?: number// 全部订单数量	integer(int64)
}
