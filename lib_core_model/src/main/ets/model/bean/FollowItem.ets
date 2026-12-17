/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: FollowItem
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 剧单 / 榜单列表项
 * -----------------------------------------------------------------
 */
import { FollowInfo } from './FollowInfo'

export class FollowItem {
  id?: number//id
  adIndex?: number//广告下标
  type?: string//类型
  tag?: string//标签
  data?: FollowInfo//数据
}
