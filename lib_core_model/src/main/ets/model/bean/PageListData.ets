/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PageListData
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 分页列表接口的通用业务载荷：列表数据 + 翻页地址 + 头部信息
 * -----------------------------------------------------------------
 */

export class PageListData<T> {
  count?: number//当前页条数
  total?: number//总条数
  refreshCount?: number//刷新条数
  lastStartId?: number//上一页起始 id
  nextPageUrl?: string//下一页完整地址，无下一页时为空
  adExist?: boolean//是否存在广告
  updateTime?: string//更新时间
  headerImage?: string//顶部头图
  itemList?: T[]//列表数据
}
