/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SellerStoreInfo
 * Author: Victor
 * Date: 2026/11/24 16:40
 * Description: 
 * -----------------------------------------------------------------
 */

export class SellerStoreInfo {
  storeId?: string//	销售商门店ID	integer(int64)
  storeType?: number//	销售商门店类型 0专营店 1综合店	integer(int32)
  storeName?: string//	销售商门店名称	string
  storeAddress?: string//	门店地址-用户手输入地址	string
  roleCodes?: string//	角色编码	string
  roleNames?: string//	角色名称	string
  businessStatus?: number//	经营状态 1筹备中 2营业中 3打样中 4暂停营业 5已冻结	integer(int32)
  isRequiredB2bCertification?: number//	是否必须B2B认证 0-否 1-是	integer(int32)
  b2bStatus?: number//	B2B认证状态 0-未认证 1-已认证	integer(int32)
}