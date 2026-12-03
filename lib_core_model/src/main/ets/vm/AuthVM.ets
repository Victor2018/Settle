/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AuthVM
 * Author: Victor
 * Date: 2026/11/26 10:00
 * Description: 登录鉴权业务：接口调用 + 新系统登录会话落地；
 *              响应分流与会话失效由 lib_http/datasource/AbsDS 统一处理
 * -----------------------------------------------------------------
 */
import { SendCodeReq } from '../model/request/SendCodeReq'
import { LoginReq } from '../model/request/LoginReq'
import { LoginData } from '../model/bean/LoginData'
import { PasswordLoginParm } from '../model/bean/PasswordLoginParm'
import { PhoneCodeLoginParm } from '../model/bean/PhoneCodeLoginParm'
import { UserInfo } from '../model/bean/UserInfo'
import AuthDS from '../datasource/AuthDS'
import UserDS from '../datasource/UserDS'
import AppModule from '../module/AppModule'
import Md5Util from '../utils/Md5Util'

class AuthVM {

  /** 发送登录验证码 */
  sendCodeRequest(body: SendCodeReq): Promise<void> {
    return AuthDS.sendCode(body)
  }

  /** 账号密码登录 / 验证码登录，只返回登录数据，不落地会话 */
  sendLoginRequest(body: LoginReq): Promise<LoginData> {
    return AuthDS.login(body)
  }

  /**
   * 新系统登录并落地会话：登录 → 存登录态 → 拉取并存用户信息 → 写系统标记与选站 id
   * 登录页与验证码页共用，页面只保留提示与跳转。
   * 用户信息走 UserDS 这一下行依赖，不调同级 UserVM（避免 VM 之间横向依赖）；
   * 系统标记与选站 id 的写盘收口在 AppModule.saveSiteChoice()
   */
  async loginAndSave(body: LoginReq): Promise<void> {
    const loginData: LoginData = await this.sendLoginRequest(body)
    // 必须先落地登录态：下一步查用户信息时网络层要从 AppModule 取 token
    await AppModule.setLoginData(loginData)
    const userInfo: UserInfo = await UserDS.fetchUserInfo()
    await AppModule.setUserInfo(userInfo)
    await AppModule.saveSiteChoice(1, `${userInfo.loginStationId ?? ''}`)
  }

  /**
   * 账号密码登录并落地会话（loginType=1）
   * 密码按服务端约定做 MD5，页面不再持有加密细节与请求体组装
   */
  async loginByPassword(phone: string, password: string): Promise<void> {
    const pwdMode = new PasswordLoginParm()
    pwdMode.account = phone
    pwdMode.password = Md5Util.encrypt(password)
    const body = new LoginReq()
    body.loginType = 1
    body.pwdMode = pwdMode
    await this.loginAndSave(body)
  }

  /**
   * 手机验证码登录并落地会话（loginType=4）
   * 与账号密码登录共用同一套会话落地流程，页面只传手机号与验证码
   */
  async loginByPhoneCode(phone: string, code: string): Promise<void> {
    const phoneMode = new PhoneCodeLoginParm()
    phoneMode.phone = phone
    phoneMode.smsCode = code
    const body = new LoginReq()
    body.loginType = 4
    body.phoneMode = phoneMode
    await this.loginAndSave(body)
  }
}

export default new AuthVM()