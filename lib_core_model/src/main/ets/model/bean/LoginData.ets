import { LoginExtData } from "./LoginExtData"
import { OldLoginData } from "./OldLoginData"

/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: LoginData
 * Author: Victor
 * Date: 2023/11/20 16:43
 * Description:
 * -----------------------------------------------------------------
 */
export class LoginData {
  token?: string //用户token
  userId?: string //userId
  userName?: string //userName
  needB2BFlag?: boolean
  newDeviceFlag?: boolean
  extInfo?: LoginExtData//额外信息
  oldLoginData?:OldLoginData
}