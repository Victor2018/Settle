/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: RouteContracts
 * Author: Victor
 * Date: 2026/11/27 11:27
 * Description: 全仓唯一的路由契约出口。每个契约 = 一个 RouterPath 常量 + 参数类型，
 *              页面跳转一律走 lib_common 的 NavigationUtils.goXxx()（内部按契约调用
 *              RouterModule.get().push / replace）；确无对应 goXxx() 时再直接用
 *              RouterModule.get().push(RouteContracts.Xxx, params)：
 *              - 无参路由声明为 Route<void>，传参直接编译报错
 *              - 有参路由参数类型由泛型锁定，传错类型编译报错
 *              新增页面：在 RouterPath 加常量 → 在各模块 router_map.json 注册 →
 *              在这里加一行契约，三处的 name 必须完全一致，漏改只会在运行时白屏。
 * -----------------------------------------------------------------
 */
import RouterPath from './RouterPath'
import { Route } from './Route'
import {
  OldProductDetailParams,
  OldStorePageParams,
  PlayPageParams,
  PosterPageParams,
  SmsVerifyPageParams,
  WebPageParams
} from './RouteParams'

export class RouteContracts {
  // ---------- 无参路由 ----------
  /** entry：闪屏页 */
  static readonly SplashPage = new Route<void>(RouterPath.SPLASH_PAGE)
  /** entry：定位城市页 */
  static readonly LocationCityPage = new Route<void>(RouterPath.LOCATION_CITY_PAGE)
  /** entry：选择城市页 */
  static readonly SelectCityPage = new Route<void>(RouterPath.SELECT_CITY_PAGE)
  /** entry：新系统主页 */
  static readonly MainPage = new Route<void>(RouterPath.MAIN_PAGE)
  /** module_old：老系统主页 */
  static readonly OldMainPage = new Route<void>(RouterPath.OLD_MAIN_PAGE)
  /** module_login：登录页（会话失效时也会跳转） */
  static readonly LoginPage = new Route<void>(RouterPath.LOGIN_PAGE)
  /** module_me：设置页 */
  static readonly SettingPage = new Route<void>(RouterPath.SETTING_PAGE)
  /** module_home：搜索页 */
  static readonly SearchPage = new Route<void>(RouterPath.SEARCH_PAGE)
  /** module_me：提现页 */
  static readonly WithdrawPage = new Route<void>(RouterPath.WITHDRAW_PAGE)
  /** module_me：账号设置页 */
  static readonly AccountSettingPage = new Route<void>(RouterPath.ACCOUNT_SETTING_PAGE)
  /** module_me：隐私设置页 */
  static readonly PrivacySettingPage = new Route<void>(RouterPath.PRIVACY_SETTING_PAGE)
  /** module_me：关于我们页 */
  static readonly AboutUsPage = new Route<void>(RouterPath.ABOUT_US_PAGE)

  // ---------- 有参路由 ----------
  /** lib_common：内嵌网页 */
  static readonly WebPage = new Route<WebPageParams>(RouterPath.WEB_PAGE)
  /** lib_common：图片预览 */
  static readonly PosterPage = new Route<PosterPageParams>(RouterPath.POSTER_PAGE)
  /** module_login：短信验证码页 */
  static readonly SmsVerifyPage = new Route<SmsVerifyPageParams>(RouterPath.SMS_VERIFY_PAGE)
  /** module_old：老系统商品详情 */
  static readonly OldProductDetailPage = new Route<OldProductDetailParams>(RouterPath.OLD_PRODUCT_DETAIL_PAGE)
  /** module_old：老系统销售商店铺页 */
  static readonly OldStorePage = new Route<OldStorePageParams>(RouterPath.OLD_STORE_PAGE)
  /** module_home：播放页 */
  static readonly PlayPage = new Route<PlayPageParams>(RouterPath.PLAY_PAGE)
}

export default RouteContracts