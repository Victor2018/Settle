/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AuthService
 * Author: Victor
 * Date: 2026/11/26 10:00
 * Description: 登录鉴权接口，只描述“调哪个接口、传什么参数”，
 *              成功/失败分流与业务处理由 vm/AuthVM 负责
 * -----------------------------------------------------------------
 */
import { BaseRes, HttpClient } from 'lib_http'
import { SendCodeReq } from '../model/request/SendCodeReq'
import { LoginReq } from '../model/request/LoginReq'
import { LoginData } from '../model/bean/LoginData'
import { AuthApi } from '../api/AuthApi'

export default class AuthService {

  /** 发送验证码 */
  sendCode(body: SendCodeReq): Promise<BaseRes<void>> {
    return HttpClient.post<void>(AuthApi.SEND_CODE, body)
  }

  /** 登录 */
  login(body: LoginReq): Promise<BaseRes<LoginData>> {
    return HttpClient.post<LoginData>(AuthApi.LOGIN, body)
  }
}