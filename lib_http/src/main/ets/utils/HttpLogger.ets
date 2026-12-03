/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: HttpLogger
 * Author: Victor
 * Date: 2026/11/27 14:00
 * Description: lib_http 自带日志，直接走 hilog，不依赖任何业务模块的 Logger
 * -----------------------------------------------------------------
 */
import hilog from '@ohos.hilog'

class HttpLogger {
  private readonly domain: number = 0xFF00

  info(tag: string, message: string): void {
    hilog.info(this.domain, tag, '%{public}s', message)
  }

  error(tag: string, message: string): void {
    hilog.error(this.domain, tag, '%{public}s', message)
  }
}

export default new HttpLogger()