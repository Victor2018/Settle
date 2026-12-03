/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: BuyStoreInfo
 * Author: Victor
 * Date: 2026/11/24 16:39
 * Description: 
 * -----------------------------------------------------------------
 */

export class BuyStoreInfo {
  storeId?: number// 采购商门店ID	integer(int64)
  storeName?: string// 采购商门店名称	string
  address?: string// 门店地址-用户手输入地址	string
  roleCodes?: string// 角色编码	string
  roleNames?: string// 角色名称	string
  needB2bCertificationFlag?: number// 是否需要B2B认证 1：是；0：否	integer(int32)
  b2bCertificationStatus?: number// B2B认证状态 1-已认证 2-未认证	integer(int32)
  needB2BFlag?: boolean// 是否弹 B2B认证 的标识	boolean
  storeStatus?: number// 门店状态 1-正常 2-已关闭	integer(int32)
  auditStatus?: number// 门店审核状态 0-待审核 1-审核驳回 2-审核通过	integer(int32)
  stationId?: string// 站点ID	integer(int64)
}