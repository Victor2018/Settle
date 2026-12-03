/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AmountUtil
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 金额工具：四舍五入、去尾零与格式化输出
 * -----------------------------------------------------------------
 */

class AmountUtil {
  getRoundUp(value?: number, digit?: number) {
    return value ? value.toFixed(digit) : '0'
  }

  getRoundUpNoZero(value?: number, digit?: number): string {
    if (!value) {
      return '0'
    }
    //四舍五入并去除多余的0
    let result: number = parseFloat(value.toFixed(digit))
    //添加千分位符号
    return result.toLocaleString()
  }
}

export default new AmountUtil()