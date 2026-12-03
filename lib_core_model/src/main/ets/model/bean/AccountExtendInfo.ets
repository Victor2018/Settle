/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AccountExtendInfo
 * Author: Victor
 * Date: 2026/12/01 14:00
 * Description: 账户信息扩展
 * -----------------------------------------------------------------
 */

export class AccountExtendInfo {
  id?: number// id主键	integer(int64)
  createTime?: string// 创建时间	string(date-time)
  updateTime?: string// 更新时间	string(date-time)
  accountId?: number// 账户ID	integer(int64)
  userType?: string// 账户类型(1-个人账户 2-公司账户 3-个体户账户)	string
  accountType?: number// 账户类型：1-销售商，2-采购商，3-司机	integer(int32)
  userNm?: string// 姓名	string
  userIdType?: string// 证件类型(01-个人身份证,03-统一社会信用代码)	string
  userIdNo?: string// 证件号码	string
  userPhone?: string// 手机号	string
  companyName?: string// 公司名称	string
  socialCode?: string// 统一社会信用代码	string
  remark?: string// 备注（记录状态变更原因）	string
  deleteFlag?: boolean// 逻辑删除标记：0=未删除, 1=已删除	boolean
}
