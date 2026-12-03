/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OldSysVM
 * Author: Victor
 * Date: 2026/11/26 10:00
 * Description: 老系统业务：广告、短信、验证码登录、密码登录，以及老系统登录会话落地
 * -----------------------------------------------------------------
 */
import { SplashAdData } from '../model/bean/SplashAdData'
import { OldLoginData } from '../model/bean/OldLoginData'
import { LoginData } from '../model/bean/LoginData'
import OldSysDS from '../datasource/OldSysDS'
import AppModule from '../module/AppModule'

class OldSysVM {

  /** 查询启动广告 */
  sendSplashAdRequest(site: string, flag: string): Promise<SplashAdData> {
    return OldSysDS.findAllAds(site, flag)
  }

  /** 发送短信验证码 */
  sendSmsRequest(phone: string): Promise<void> {
    return OldSysDS.sendSms(phone)
  }

  /** 老系统验证码登录，只返回登录数据，不落地会话 */
  sendCodeLoginRequest(phone: string, code: string): Promise<OldLoginData> {
    return OldSysDS.loginByCode(phone, code)
  }

  /** 老系统密码登录，只返回登录数据，不落地会话 */
  sendPasswordLoginRequest(phone: string, password: string): Promise<OldLoginData> {
    return OldSysDS.loginByPassword(phone, password)
  }

  /** 验证码登录并落地老系统会话，页面只保留提示与跳转 */
  async loginByCodeAndSave(phone: string, code: string): Promise<void> {
    const data: OldLoginData = await this.sendCodeLoginRequest(phone, code)
    await this.saveOldLogin(data)
  }

  /** 密码登录并落地老系统会话，页面只保留提示与跳转 */
  async loginByPasswordAndSave(phone: string, password: string): Promise<void> {
    const data: OldLoginData = await this.sendPasswordLoginRequest(phone, password)
    await this.saveOldLogin(data)
  }

  /**
   * 老系统登录态落地：写系统标记与选站 id，并按 LoginData 结构包装后持久化
   * @param data 老系统登录返回数据
   */
  private async saveOldLogin(data: OldLoginData): Promise<void> {
    await AppModule.saveSiteChoice(2, `${data.site ?? ''}`)
    const loginData = new LoginData()
    loginData.oldLoginData = data
    await AppModule.setLoginData(loginData)
  }
}

export default new OldSysVM()