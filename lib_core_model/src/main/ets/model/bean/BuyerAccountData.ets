/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: BuyerAccountData
 * Author: Victor
 * Date: 2026/12/01 14:00
 * Description: 采购商储值账户基础信息
 * -----------------------------------------------------------------
 */
import { AccountExtendInfo } from "./AccountExtendInfo"
import { AccountBankCardInfo } from "./AccountBankCardInfo"

export class BuyerAccountData {
  accountId?: number// 账户ID	integer(int64)
  storeId?: number// 门店Id	integer(int64)
  userId?: string// 中信用户Id	string
  userNm?: string// 中信用户名称	string
  balance?: number// 可用余额	number
  accountStatus?: string// 账户状态（NORMAL：正常；FROZEN：冻结；CLOSED：注销）	string
  extend?: AccountExtendInfo// 账户信息扩展
  bindCardFlag?: boolean// 是否绑卡标志(true已绑卡， false未绑卡)	boolean
  bindCardStatus?: number// 绑卡状态（1-钱包开通中未绑卡；2-已开通钱包已绑卡；3-已开通钱包未绑卡）	integer(int32)
  reopenFlag?: boolean// 是否重新开通标记：false=否, true=是	boolean
  bankCard?: AccountBankCardInfo// 银行卡信息
}
