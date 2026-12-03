/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: LogInterceptor
 * Author: Victor
 * Date: 2026/11/27 14:00
 * Description: 请求/响应日志拦截器受 HttpConfig.logEnable 统一开关控制
 * -----------------------------------------------------------------
 */
import HttpConfig from '../HttpConfig'
import Request from '../core/Request'
import JsonUtils from '../utils/JsonUtils'
import HttpLogger from '../utils/HttpLogger'

class LogInterceptor {
  private readonly TAG: string = 'LogInterceptor'

  logRequest(request: Request): void {
    if (!HttpConfig.logEnable) {
      return
    }
    HttpLogger.info(this.TAG, '------------------------------ request ------------------------------')
    HttpLogger.info(this.TAG, `url = ${request.getRequestUrl()}`)
    HttpLogger.info(this.TAG, `method = ${request.method}`)
    HttpLogger.info(this.TAG, `query = ${request.query}`)
    HttpLogger.info(this.TAG, `header = ${JsonUtils.mapToJson(request.header)}`)
    HttpLogger.info(this.TAG, `body = ${JSON.stringify(request.body)}`)
    HttpLogger.info(this.TAG, `formBodyStr = ${request.formBodyStr}`)
  }

  logResponse(url: string, responseCode: number, result: string): void {
    if (!HttpConfig.logEnable) {
      return
    }
    HttpLogger.info(this.TAG, '------------------------------ response ------------------------------')
    HttpLogger.info(this.TAG, `url = ${url}`)
    HttpLogger.info(this.TAG, `responseCode = ${responseCode}`)
    HttpLogger.info(this.TAG, `result = ${result}`)
  }
}

export default new LogInterceptor()