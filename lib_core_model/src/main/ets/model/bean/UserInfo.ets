import { BuyStoreInfo } from "./BuyStoreInfo"
import { OrgInfo } from "./OrgInfo"
import { SellerInfo } from "./SellerInfo"
import { SellerStoreInfo } from "./SellerStoreInfo"

/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: UserInfo
 * Author: Victor
 * Date: 2023/11/27 12?:24
 * Description:
 * -----------------------------------------------------------------
 */
@Observed
export class UserInfo {
  loginType?: number//	登录方式：1=账号密码, 2=微信, 3=支付宝, 4=手机号	integer(int32)
  deviceType?: number//	设备平台：0-未知，1=Android, 2=ios,3-鸿蒙	integer(int32)
  deviceId?: string//	设备ID	string
  deviceName?: string//	设备名称	string
  userId?: string//	用户ID	integer(int64)
  account?: string//	账号名称	string
  email?: string//  	邮箱	string
  phone?: string//  	手机号	string
  avatar?: string//  	头像	string
  password?: string//  	密码	string
  nickName?: string//  	昵称	string
  sex?: number//      	用户性别（0表示未定义，1表示男性，2表示女性）	string
  socialBindFlag?: number//	第三方绑定标记	integer(int32)
  status?: number//	账号状态：0=待激活，1=启用, 2=禁用，3=注销	integer(int32)
  realAuthStatus?: number//	实名认证状态：0=未实名, 1=已实名	integer(int32)
  identityTypeList?: number[]//	身份类型：1=销售商, 2=采购商, 3=司机	array	integer(int32)
  loginIdentityType?: number//	登录身份,1=销售商, 2=采购商, 3=司机,4-代仓代配	integer(int32)
  loginStoreId?: string//	登录门店ID	integer(int64)
  loginStationId?: string//	登录站点ID	integer(int64)
  loginSellerId?: string//	登录销售商ID	integer(int64)
  orgType?: number//	（采购商组织）组织类型，1-单店，2-总部,3-混合	integer(int32)
  loginOrgId?: string//	登录采购商组织ID	integer(int64)
  roleCodeList?: string[]//	角色编码列表	array	string
  loginTime?: string//	登录时间	string(date-time)
  newDeviceFlag?: boolean//	是否是新设备	boolean
  trustedDeviceFlag?: boolean//	是否信任设备	boolean
  trustedDeviceToken?: string//	信任设备的token	string
  orgInfo?: OrgInfo
  buyStoreList?: BuyStoreInfo[]
  sellerStoreList?: SellerStoreInfo[]
  sellerInfo?: SellerInfo
}