/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SessionManager
 * Author: Victor
 * Date: 2026/11/26 10:00
 * Description: 会话状态统一处理：登录失效（401）与被踢下线（409）的唯一入口。
 *              AbsDS 与 HttpCore 上传都调这里，真正「清登录缓存 + 回主干 + 进登录页」
 *              由宿主注入的 HttpProvider.onSessionInvalid 执行 —— lib_http 不能反向依赖
 *              RouterModule，所以只负责识别状态码并上报
 * -----------------------------------------------------------------
 */
import HttpConfig from './HttpConfig'
import HttpResponseParser from './core/HttpResponseParser'
import HttpLogger from './utils/HttpLogger'

class SessionManager {
  private readonly TAG: string = 'SessionManager'

  /** 登录失效（401）：上报宿主，由宿主清本地登录缓存后强制进入登录页 */
  handleLoginExpired(): void {
    HttpLogger.error(this.TAG, 'token is null or has expired, notify host to redirect')
    HttpConfig.notifySessionInvalid(HttpResponseParser.CODE_TOKEN_EXPIRED)
  }

  /** 账号被踢下线（409） */
  handleKickedOff(): void {
    HttpLogger.error(this.TAG, 'account is kicked off, notify host to redirect')
    HttpConfig.notifySessionInvalid(HttpResponseParser.CODE_KICKED_OFF)
  }
}

export default new SessionManager()