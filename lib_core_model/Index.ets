/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: Index
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 核心模型层对外统一出口：路由契约、服务、数据源、ViewModel、接口常量与模型
 * -----------------------------------------------------------------
 */

/*
 * lib_core_model 对外统一出口，业务模块可以从这里取核心模型层的公共能力。
 *
 * 收口范围：
 *   1. 路由与契约：RouterModule / RouterPath、Route / RouteContracts、路由参数模型（RouteParams、PhoneModifyType）
 *   2. 网络注入与应用状态：HttpProviderImpl（向 lib_http 注入域名 / token / UA）、AppModule（登录态单一数据源）
 *   3. 接口声明层：ApiClient 与各 Service
 *   4. 数据源层：各 DS（VM 只依赖这一层）
 *   5. ViewModel 层：各业务 VM（页面只依赖这一层）
 *   6. 接口路径常量：api/ 下的 XxxApi
 *   7. 响应壳与数据模型：BaseRes（唯一实现在 lib_http）、BaseReq、model/bean、model/request
 *   8. 全局单例与工具类：WebConfig / Logger / Constants / PreferenceUtil / DeviceUtil / 加解密
 *
 * 导出分组顺序（自上而下）：路由与契约 → 网络注入与应用状态 → Service → DS → VM → 接口常量 → 模型 → 工具。
 *
 * 业务侧统一从本文件导入（import { Xxx } from 'lib_core_model'），不再写深路径；
 * 模块内部文件之间仍用相对路径，避免自引用成环。新增公共能力时先在本文件补一行导出。
 *
 * 注意：UI 相关与业务无关的通用工具类（尺寸换算 / 吐司 / 权限 / 定位 / 位图 / 选图）
 * 与 AppContext（应用上下文持有者）已下沉到 lib_common/utils，从 'lib_common' 导入；
 * 本层只保留核心模型链路自身依赖的工具类（PreferenceUtil 自持上下文，不依赖 AppContext）。
 */

// 网络失败载体：唯一实现在 lib_http/model/ApiError，这里是对业务侧（页面 / 对话框）的统一引用出口。
// 分层约定：UI 层只依赖 lib_core_model，不再直接 import 'lib_http'，避免跨层引用传输层类型
// （导入 / 导出顺序：工程内包在前，相对路径在后）
export { ApiError } from 'lib_http'

// 路由：全局 NavPathStack 与路由名常量
export { default as RouterModule } from './src/main/ets/router/RouterModule'
export { default as RouterPath } from './src/main/ets/router/RouterPath'
// 路由契约层：跳转传 RouteContracts 中的契约对象（路由名 + 参数类型），参数模型与验证场景枚举一并下沉
export { Route } from './src/main/ets/router/Route'
export { default as RouteContracts } from './src/main/ets/router/RouteContracts'
export {
  OldProductDetailParams,
  OldStorePageParams,
  WebPageParams,
  PosterPageParams,
  SmsVerifyPageParams,
  PlayPageParams
} from './src/main/ets/router/RouteParams'
export { PhoneModifyType } from './src/main/ets/model/bean/PhoneModifyType'

// 网络注入实现：向 lib_http 提供域名 / token / 老系统 UA / 会话失效动作
export { default as HttpProviderImpl } from './src/main/ets/module/HttpProviderImpl'

// 应用级状态模块：登录态单一数据源（内存 + AppStorage(Constants.LOGIN_DATA_STORAGE_KEY) + preference，组件用 @StorageLink 订阅）+ 用户信息持久化
export { default as AppModule } from './src/main/ets/module/AppModule'

// 接口声明层：ApiClient 持有各 Service，公开层按需直接导出 Service 类
export { default as ApiClient } from './src/main/ets/service/ApiClient'
export { default as AuthService } from './src/main/ets/service/AuthService'
export { default as UserService } from './src/main/ets/service/UserService'
export { default as AccountService } from './src/main/ets/service/AccountService'
export { default as SplashService } from './src/main/ets/service/SplashService'
export { default as CaptchaService } from './src/main/ets/service/CaptchaService'
export { default as OldSysService } from './src/main/ets/service/OldSysService'
export { default as OrderService } from './src/main/ets/service/OrderService'
export { default as DramaHomeService } from './src/main/ets/service/DramaHomeService'
export { default as TheaterService } from './src/main/ets/service/TheaterService'

// 数据源层：DS 单例，VM 只依赖这一层
export { default as AuthDS } from './src/main/ets/datasource/AuthDS'
export { default as UserDS } from './src/main/ets/datasource/UserDS'
export { default as AccountDS } from './src/main/ets/datasource/AccountDS'
export { default as SplashDS } from './src/main/ets/datasource/SplashDS'
export { default as CaptchaDS } from './src/main/ets/datasource/CaptchaDS'
export { default as OldSysDS } from './src/main/ets/datasource/OldSysDS'
export { default as OrderDS } from './src/main/ets/datasource/OrderDS'
export { default as DramaHomeDS } from './src/main/ets/datasource/DramaHomeDS'
export { default as TheaterDS } from './src/main/ets/datasource/TheaterDS'

// ViewModel 层：业务编排单例，页面只依赖这一层
export { default as AuthVM } from './src/main/ets/vm/AuthVM'
export { default as UserVM } from './src/main/ets/vm/UserVM'
export { default as AccountVM } from './src/main/ets/vm/AccountVM'
export { default as HomeVM } from './src/main/ets/vm/HomeVM'
export { default as SplashVM } from './src/main/ets/vm/SplashVM'
export { default as CaptchaVM } from './src/main/ets/vm/CaptchaVM'
export { default as OldSysVM } from './src/main/ets/vm/OldSysVM'
export { default as OrderVM } from './src/main/ets/vm/OrderVM'
export { default as OldHomeVM } from './src/main/ets/vm/OldHomeVM'
export { default as OldProductVM } from './src/main/ets/vm/OldProductVM'
export { OldDishListParams, OldStoreListParams } from './src/main/ets/vm/OldProductVM'
export { default as DramaHomeVM } from './src/main/ets/vm/DramaHomeVM'
export { default as TheaterVM } from './src/main/ets/vm/TheaterVM'
export { default as DramaLocalVM } from './src/main/ets/vm/DramaLocalVM'
export { default as SearchKeywordVM } from './src/main/ets/vm/SearchKeywordVM'

// 接口路径常量
export { AuthApi } from './src/main/ets/api/AuthApi'
export { UserApi } from './src/main/ets/api/UserApi'
export { AccountApi } from './src/main/ets/api/AccountApi'
export { SplashApi } from './src/main/ets/api/SplashApi'
export { CaptchaApi } from './src/main/ets/api/CaptchaApi'
export { HomeApi } from './src/main/ets/api/HomeApi'
export { OldSysApi } from './src/main/ets/api/OldSysApi'
export { HtmlApi } from './src/main/ets/api/HtmlApi'
export { OrderApi } from './src/main/ets/api/OrderApi'
export { DramaApi } from './src/main/ets/api/DramaApi'
export { TheaterApi } from './src/main/ets/api/TheaterApi'
export { DramaHtmlApi } from './src/main/ets/api/DramaHtmlApi'

// 请求 / 响应壳：BaseRes 的唯一实现在 lib_http（报文由网络层反解），本层直接再导出，
// 业务侧不写 lib_http 深路径；BaseReq 与各请求体同在 model/request 下，不再单独占一层
// （导入 / 导出顺序：工程内包在前，相对路径在后）
export { BaseRes } from 'lib_http'
export { BaseReq } from './src/main/ets/model/request/BaseReq'

// 业务数据模型
export { AdData } from './src/main/ets/model/bean/AdData'
export { AdInfo } from './src/main/ets/model/bean/AdInfo'
export { GoodsInfo } from './src/main/ets/model/bean/GoodsInfo'
export { SmsParm } from './src/main/ets/model/bean/SmsParm'
export { SplashAdData } from './src/main/ets/model/bean/SplashAdData'
export { SplashAdInfo } from './src/main/ets/model/bean/SplashAdInfo'

// 实体 bean
export { AccountBankCardInfo } from './src/main/ets/model/bean/AccountBankCardInfo'
export { AccountExtendInfo } from './src/main/ets/model/bean/AccountExtendInfo'
export { AliPayLoginParm } from './src/main/ets/model/bean/AliPayLoginParm'
export { BuyerAccountData } from './src/main/ets/model/bean/BuyerAccountData'
export { BuyStoreInfo } from './src/main/ets/model/bean/BuyStoreInfo'
export { CaptchaCodeCheckData } from './src/main/ets/model/bean/CaptchaCodeCheckData'
export { CaptchaCodeData } from './src/main/ets/model/bean/CaptchaCodeData'
export { CaptchaPoint } from './src/main/ets/model/bean/CaptchaPoint'
export { CaptchaType } from './src/main/ets/model/bean/CaptchaType'
export { DeviceInfo } from './src/main/ets/model/bean/DeviceInfo'
export { LatLng } from './src/main/ets/model/bean/LatLng'
export { LoginData } from './src/main/ets/model/bean/LoginData'
export { LoginExtData } from './src/main/ets/model/bean/LoginExtData'
export { OldLoginData } from './src/main/ets/model/bean/OldLoginData'
export { OrderCountData } from './src/main/ets/model/bean/OrderCountData'
export {
  OldHomeActivityBlock,
  OldHomeActivityItem,
  OldHomeBanner,
  OldHomeBannerPage,
  OldHomeCategory,
  OldHomeClearanceDate,
  OldHomeIconEntry,
  OldHomeIconPage,
  OldHomeProduct,
  OldHomeProductPage,
  OldHomeProductSpec,
  OldHomeSeckillTime,
  OldHomeZoneMenu,
  OldHomeZoneProduct
} from './src/main/ets/model/bean/OldHomeData'
export {
  OldCartRefreshData,
  OldCategoryItem,
  OldDetailContent,
  OldEvaluate,
  OldEvaluatePage,
  OldOftenBuyCategory,
  OldProduct,
  OldProductPage,
  OldProductSpec,
  OldStoreCategory,
  OldStoreDetail,
  OldVoucher
} from './src/main/ets/model/bean/OldProductData'
export { OrgInfo } from './src/main/ets/model/bean/OrgInfo'
export { PasswordLoginParm } from './src/main/ets/model/bean/PasswordLoginParm'
export { PhoneCodeLoginParm } from './src/main/ets/model/bean/PhoneCodeLoginParm'
export { SellerInfo } from './src/main/ets/model/bean/SellerInfo'
export { SellerStoreInfo } from './src/main/ets/model/bean/SellerStoreInfo'
export { SendCodeType } from './src/main/ets/model/bean/SendCodeType'
export { StationCityInfo } from './src/main/ets/model/bean/StationCityInfo'
export { StationInfo } from './src/main/ets/model/bean/StationInfo'
export { UserInfo } from './src/main/ets/model/bean/UserInfo'
export { WechatLoginParm } from './src/main/ets/model/bean/WechatLoginParm'
// 短剧业务实体
export { ConsumptionInfo } from './src/main/ets/model/bean/ConsumptionInfo'
export { AuthorInfo } from './src/main/ets/model/bean/AuthorInfo'
export { CoverInfo } from './src/main/ets/model/bean/CoverInfo'
export { DramaData } from './src/main/ets/model/bean/DramaData'
export { DramaItemInfo } from './src/main/ets/model/bean/DramaItemInfo'
export { DramaEntity } from './src/main/ets/model/bean/DramaEntity'
export { SearchKeywordEntity } from './src/main/ets/model/bean/SearchKeywordEntity'
export { FollowData } from './src/main/ets/model/bean/FollowData'
export { FollowHeader } from './src/main/ets/model/bean/FollowHeader'
export { FollowInfo } from './src/main/ets/model/bean/FollowInfo'
export { FollowItem } from './src/main/ets/model/bean/FollowItem'
export { HotType } from './src/main/ets/model/bean/HotType'
export { PageListData } from './src/main/ets/model/bean/PageListData'

// 请求参数
export { CaptchaCodeCheckReq } from './src/main/ets/model/request/CaptchaCodeCheckReq'
export { CancelAccountReq } from './src/main/ets/model/request/CancelAccountReq'
export { GetStationByLocationReq } from './src/main/ets/model/request/GetStationByLocationReq'
export { LoginReq } from './src/main/ets/model/request/LoginReq'
export { QueryOrderCountReq } from './src/main/ets/model/request/QueryOrderCountReq'
export { SendCodeReq } from './src/main/ets/model/request/SendCodeReq'
export { StationCityReq } from './src/main/ets/model/request/StationCityReq'

// 全局单例：日志、路由环境（核心链路与服务层共用，不可下沉到 lib_common）
export { default as WebConfig } from './src/main/ets/utils/WebConfig'
export { default as Logger } from './src/main/ets/utils/Logger'
export { default as PreferenceUtil } from './src/main/ets/utils/PreferenceUtil'
export { default as DeviceUtil } from './src/main/ets/utils/DeviceUtil'
export { Constants } from './src/main/ets/utils/Constants'

// 工具类：加解密（Service / VM 内部依赖，保留在本层）
export { default as Md5Util } from './src/main/ets/utils/Md5Util'
export { default as AESCipherUtil } from './src/main/ets/utils/AESCipherUtil'