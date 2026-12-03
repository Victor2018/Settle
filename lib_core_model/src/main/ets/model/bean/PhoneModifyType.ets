/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PhoneModifyType
 * Author: Victor
 * Date: 2026/11/27 14:48
 * Description: 短信验证码验证场景枚举（SmsVerifyPageParams 依赖）。
 *              原在 lib_common/model，随路由参数模型下沉到 lib_core_model，
 *              lib_common 仍通过 Index.ets 保持同名导出。
 * -----------------------------------------------------------------
 */

export enum PhoneModifyType {
  CONTACT_PHONE,//常用联系人手机号修改
  LEGAL_PERSON_PHONE,//法人手机号修改
  ACCOUNT_PHONE,//账号与安全手机号修改
  ACCOUNT_PHONE_PWD,//通过手机号修改密码
  CODE_LOGIN,//手机号验证码登录
  FORGET_PASSWORD,//忘记密码
  BIND_WECHAT_PHONE,//绑定微信手机号
  ADD_BANK_CARD,//添加银行卡验证
  BANK_CARD_REACTIVATE,//银行卡重新激活验证
}