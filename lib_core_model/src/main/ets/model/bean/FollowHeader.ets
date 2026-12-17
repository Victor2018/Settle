/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: FollowHeader
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 剧单 / 榜单头信息
 * -----------------------------------------------------------------
 */
import { FollowData } from './FollowData'

export class FollowHeader {
  id?: number//id
  uid?: number//作者 uid
  icon?: string//图标
  iconType?: string//图标类型
  title?: string//标题
  subTitle?: string//副标题
  description?: string//描述
  actionUrl?: string//跳转地址
  adTrack?: string//广告追踪
  ifPgc?: boolean//是否 PGC
  expert?: boolean//是否达人
  ifShowNotificationIcon?: boolean//是否展示提醒图标
  follow?: FollowData//关注信息
}
