/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DramaItemInfo
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 短剧列表项包装（type + data）
 * -----------------------------------------------------------------
 */
import { DramaData } from './DramaData'

export class DramaItemInfo {
  type?: string//卡片类型
  id?: number//id
  adIndex?: number//广告下标
  data?: DramaData//短剧数据
}
