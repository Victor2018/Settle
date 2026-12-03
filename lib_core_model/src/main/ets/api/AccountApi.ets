/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AccountApi
 * Author: Victor
 * Date: 2026/11/30 10:00
 * Description: 账号管理接口路径
 * -----------------------------------------------------------------
 */
export class AccountApi {
  /** 注销账号 */
  static readonly CANCEL_ACCOUNT = 'user/front/user/cancelAccount'
  /** 查询采购商储值账户基础信息（需传门店 id） */
  static readonly ACCOUNT_INFO = 'account/front/buyerRecharge/getAccountInfo'
}
