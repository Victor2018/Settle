/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: UserService
 * Author: Victor
 * Date: 2026/11/26 10:00
 * Description: 用户信息接口
 * -----------------------------------------------------------------
 */
import { BaseRes, HttpClient } from 'lib_http'
import { UserInfo } from '../model/bean/UserInfo'
import { UserApi } from '../api/UserApi'

export default class UserService {

  /** 查询当前登录用户信息 */
  fetchUserInfo(): Promise<BaseRes<UserInfo>> {
    return HttpClient.get<UserInfo>(UserApi.USER_INFO)
  }
}