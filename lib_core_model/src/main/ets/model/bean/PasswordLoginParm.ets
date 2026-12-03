/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PasswordLoginParm
 * Author: Victor
 * Date: 2026/11/20 14:18
 * Description: 
 * -----------------------------------------------------------------
 */

export class PasswordLoginParm {
  account?: string//账号名称
  password?: string//密码(登录密码非明文传输，当前旧系统使用md5加密，建议依旧使用md5加密)
}