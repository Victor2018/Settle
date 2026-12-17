/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DramaEntity
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 本地短剧记录（历史 / 追剧 / 喜欢 / 已购）
 * -----------------------------------------------------------------
 */
import { DramaItemInfo } from './DramaItemInfo'

export class DramaEntity {
  id: number = 0//短剧 id（与 DramaItemInfo.data.id 一致）
  userId: string = ''//用户 uid
  dramaItem?: DramaItemInfo//短剧数据
  playPosition: number = 0//播放进度（秒）
  isHistory: boolean = false//是否历史
  isFollowing: boolean = false//是否追剧
  isLiked: boolean = false//是否喜欢
  isPurchased: boolean = false//是否已购
  createDate: number = 0//创建时间戳（毫秒），排序用
}
