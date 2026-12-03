/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: LoginReq
 * Author: Victor
 * Date: 2023/12/08 16:51
 * Description: 
 * -----------------------------------------------------------------
 */
import { BaseReq } from './BaseReq';
import { AliPayLoginParm } from '../bean/AliPayLoginParm';
import { PasswordLoginParm } from '../bean/PasswordLoginParm';
import { PhoneCodeLoginParm } from '../bean/PhoneCodeLoginParm';
import { WechatLoginParm } from '../bean/WechatLoginParm';

export class LoginReq extends BaseReq {
  loginType?: number//登录方式：1=账号密码, 2=微信, 3=支付宝, 4=手机号
  loginIdentityType: number = 2//登录身份，1=销售商, 2=采购商, 3=司机
  phoneMode?: PhoneCodeLoginParm
  pwdMode?: PasswordLoginParm
  wxMode?: WechatLoginParm
  aliPayMode?: AliPayLoginParm
}