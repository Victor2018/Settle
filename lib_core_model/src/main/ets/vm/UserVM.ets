/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: UserVM
 * Author: Victor
 * Date: 2026/11/26 10:00
 * Description: 用户信息业务：接口调用 + 用户信息落地；
 *              响应分流与会话失效由 lib_http/datasource/AbsDS 统一处理
 * -----------------------------------------------------------------
 */
import { UserInfo } from '../model/bean/UserInfo'
import UserDS from '../datasource/UserDS'
import AppModule from '../module/AppModule'

class UserVM {

  /** 查询当前登录用户信息，只返回数据，不落地 */
  sendUserInfoRequest(): Promise<UserInfo> {
    return UserDS.fetchUserInfo()
  }

  /**
   * 查询并落地用户信息：接口 → AppModule
   * 登录流程与"我的"等页面共用，避免各处重复写缓存
   */
  async queryUserInfoAndSave(): Promise<UserInfo> {
    const userInfo: UserInfo = await this.sendUserInfoRequest()
    await AppModule.setUserInfo(userInfo)
    return userInfo
  }
}

export default new UserVM()