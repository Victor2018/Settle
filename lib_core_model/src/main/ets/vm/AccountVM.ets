/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AccountVM
 * Author: Victor
 * Date: 2026/11/30 10:00
 * Description: 账号管理业务：注销账号的请求组装与登录态清理；采购商钱包账户查询；
 *              响应分流与会话失效由 lib_http/datasource/AbsDS 统一处理
 * -----------------------------------------------------------------
 */
import { CancelAccountReq } from '../model/request/CancelAccountReq'
import { BuyerAccountData } from '../model/bean/BuyerAccountData'
import { UserInfo } from '../model/bean/UserInfo'
import AccountDS from '../datasource/AccountDS'
import AppModule from '../module/AppModule'

class AccountVM {

  /** 注销账号，只发请求不落地 */
  sendCancelAccountRequest(body: CancelAccountReq): Promise<void> {
    return AccountDS.cancelAccount(body)
  }

  /**
   * 注销账号并清理本地登录态：请求体组装 + 成功后的会话清理都收在这里
   * 页面只传手机号与验证码，注销成功后自行跳转登录页
   */
  async cancelAccountAndResetLogin(mobile: string, smsCode: string): Promise<void> {
    const body = new CancelAccountReq()
    body.mobile = mobile
    body.smsCode = smsCode
    await AccountDS.cancelAccount(body)
    // 账号已注销，本地会话立即失效（与服务端 401 失效同一收口）
    await AppModule.resetLoginData()
  }

  /** 查询采购商储值账户基础信息，只发请求不落地 */
  sendGetAccountInfoRequest(storeId: string): Promise<BuyerAccountData> {
    return AccountDS.getAccountInfo(storeId)
  }

  /**
   * 查询当前登录门店的钱包账户：门店 id 取自登录时落盘的用户信息，
   * 未取到门店时返回 null（页面按无数据处理，不发请求）
   */
  async queryLoginStoreAccount(): Promise<BuyerAccountData | null> {
    const userInfo: UserInfo = await AppModule.getUserInfo()
    const storeId: string = userInfo.loginStoreId ?? ''
    if (storeId.length === 0) {
      return null
    }
    return AccountDS.getAccountInfo(storeId)
  }
}

export default new AccountVM()
