/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: UserDS
 * Author: Victor
 * Date: 2026/11/26 14:00
 * Description: 用户信息数据源：调 UserService，分流由 AbsDS 统一完成
 * -----------------------------------------------------------------
 */
import { AbsDS } from 'lib_http'
import { UserInfo } from '../model/bean/UserInfo'
import ApiClient from '../service/ApiClient'

class UserDS extends AbsDS {

  /** 查询当前登录用户信息 */
  fetchUserInfo(): Promise<UserInfo> {
    return this.dispatch(ApiClient.user().fetchUserInfo())
  }
}

export default new UserDS()