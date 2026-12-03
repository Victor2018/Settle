/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: CancelAccountReq
 * Author: Victor
 * Date: 2026/11/30 10:00
 * Description: 注销账号请求参数
 * -----------------------------------------------------------------
 */
import { BaseReq } from "./BaseReq"

export class CancelAccountReq extends BaseReq {
  mobile?: string//手机号
  smsCode?: string//验证码
}
