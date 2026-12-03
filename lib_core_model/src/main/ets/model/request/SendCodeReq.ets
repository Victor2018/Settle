/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SendCodeReq
 * Author: Victor
 * Date: 2026/11/20 14:28
 * Description: 
 * -----------------------------------------------------------------
 */
import { BaseReq } from "./BaseReq";
import { SendCodeType } from "../bean/SendCodeType";

export class SendCodeReq extends BaseReq {
  phone?: string//手机号
  type: string = SendCodeType.VERIFICATION//验证码类型,登录-VERIFICATION，修改密码-VERIFICATION_EDIT_PASSWORD,修改手机号-VERIFICATION_CHANGE_PHONE
}