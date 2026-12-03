/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AuthDS
 * Author: Victor
 * Date: 2026/11/26 14:00
 * Description: 登录鉴权数据源：调 AuthService 并把响应收敛为业务数据，
 *              成功/失败分流与 401/409 处理由 AbsDS 统一完成
 * -----------------------------------------------------------------
 */
import { AbsDS } from 'lib_http'
import { SendCodeReq } from '../model/request/SendCodeReq'
import { LoginReq } from '../model/request/LoginReq'
import { LoginData } from '../model/bean/LoginData'
import ApiClient from '../service/ApiClient'

class AuthDS extends AbsDS {

  /** 发送登录验证码 */
  sendCode(body: SendCodeReq): Promise<void> {
    return this.dispatch(ApiClient.auth().sendCode(body))
  }

  /** 登录 */
  login(body: LoginReq): Promise<LoginData> {
    return this.dispatch(ApiClient.auth().login(body))
  }
}

export default new AuthDS()