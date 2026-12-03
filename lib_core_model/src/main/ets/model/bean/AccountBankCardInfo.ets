/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AccountBankCardInfo
 * Author: Victor
 * Date: 2026/12/01 14:00
 * Description: 账户绑定的银行卡信息
 * -----------------------------------------------------------------
 */

export class AccountBankCardInfo {
  cardId?: number// 银行卡ID	integer(int64)
  accountId?: number// 账户ID	integer(int64)
  accountType?: number// 账户类型，1-销售商，2-采购商，3-司机	integer(int32)
  userType?: string// 账户类型(1-个人账户 2-公司账户 3-个体户账户)	string
  openBankName?: string// 开户行	string
  bankName?: string// 银行名称	string
  acctNm?: string// 账户名称	string
  pan?: string// 银行卡号	string
  panNum?: string// 联行号	string
  bankPhone?: string// 银行预留手机号	string
  verifyStatus?: string// 验卡状态，1-验卡成功，2-验卡中，3-验卡失败	string
  whiteFlag?: string// 是否白名单，0-否，1-是	string
  userIdType?: string// 证件类型(01-个人身份证,03-统一社会信用代码)	string
  userIdNo?: string// 证件号码	string
}
