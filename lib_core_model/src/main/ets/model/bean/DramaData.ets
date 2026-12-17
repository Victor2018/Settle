/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DramaData
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 短剧核心数据
 * -----------------------------------------------------------------
 */
import { ConsumptionInfo } from './ConsumptionInfo'
import { AuthorInfo } from './AuthorInfo'
import { CoverInfo } from './CoverInfo'
import { DramaItemInfo } from './DramaItemInfo'

export class DramaData {
  dataType?: string//数据类型
  id?: number//id
  title?: string//标题
  description?: string//简介
  library?: string//库
  resourceType?: string//资源类型
  category?: string//分类
  playUrl?: string//播放地址
  duration?: number//时长（秒）
  releaseTime?: number//发布时间
  date?: string//日期
  descriptionEditor?: string//编辑简介
  consumption?: ConsumptionInfo//互动统计
  author?: AuthorInfo//作者
  cover?: CoverInfo//封面
  content?: DramaItemInfo//嵌套内容（新剧榜 / 找剧结构）
  itemList?: DramaItemInfo[]//剧集列表
}
