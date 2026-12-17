/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DramaShowUtil
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 短剧展示工具：人气数值格式化（万 / 亿换算）
 * -----------------------------------------------------------------
 */
import AmountUtil from './AmountUtil'

class DramaShowUtil {
  /** 获取显示人气：0 时随机 800~1000，1 万以内原值，100 万以内保留两位 w，10 亿以内取整 w，否则 10亿 */
  formatPopularityNumber(goodsPopularity?: number): string {
    const popularity: number = goodsPopularity ?? 0
    if (popularity === 0) {
      const randomNum: number = Math.floor(Math.random() * 201) + 800
      return `${randomNum}`
    }
    if (popularity <= 10000) {
      return `${popularity}`
    }
    if (popularity <= 1000000) {
      return `${AmountUtil.getRoundUp(popularity / 10000, 2)}w`
    }
    if (popularity <= 1000000000) {
      return `${AmountUtil.getRoundUp(popularity / 10000, 0)}w`
    }
    return '10亿'
  }
}

export default new DramaShowUtil()
