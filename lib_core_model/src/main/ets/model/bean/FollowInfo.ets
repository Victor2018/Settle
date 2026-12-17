/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: FollowInfo
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 剧单 / 榜单体内数据
 * -----------------------------------------------------------------
 */
import { FollowHeader } from './FollowHeader'
import { DramaItemInfo } from './DramaItemInfo'

export class FollowInfo {
  count?: number//条目数
  dataType?: string//数据类型
  adTrack?: string//广告追踪
  footer?: string//底部文案
  header?: FollowHeader//头部信息
  itemList?: DramaItemInfo[]//短剧列表
}
