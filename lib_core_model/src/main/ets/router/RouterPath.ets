/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: RouterPath
 * Author: Victor
 * Date: 2023/3/3 11:55
 * Description: Navigation 具名路由名常量表，与各模块 resources/base/profile/router_map.json
 *              中注册的 name 一一对应，改名时两处必须同步，否则跳转后白屏。
 *              这里只放 Navigation 具名路由；窗口根容器的文件路径（loadContent 用的
 *              'pages/NavigationHost'）不属于路由名，已移到 EntryAbility。
 *              业务代码不直接引用本类，统一通过 RouteContracts 中的契约对象跳转。
 * -----------------------------------------------------------------
 */
export default class RouterPath {
  static readonly SPLASH_PAGE = 'SplashPage'
  static readonly LOCATION_CITY_PAGE = 'LocationCityPage'
  static readonly SELECT_CITY_PAGE = 'SelectCityPage'
  static readonly MAIN_PAGE = 'MainPage'
  static readonly WEB_PAGE = 'WebPage'
  static readonly POSTER_PAGE = 'PosterPage'
  static readonly LOGIN_PAGE = 'LoginPage'
  static readonly SMS_VERIFY_PAGE = 'SmsVerifyPage'
  static readonly SETTING_PAGE = 'SettingPage'
  static readonly OLD_MAIN_PAGE = 'OldMainPage'
  static readonly OLD_PRODUCT_DETAIL_PAGE = 'OldProductDetailPage'
  static readonly OLD_STORE_PAGE = 'OldStorePage'
  static readonly SEARCH_PAGE = 'SearchPage'
  static readonly PLAY_PAGE = 'PlayPage'
  static readonly WITHDRAW_PAGE = 'WithdrawPage'
  static readonly ACCOUNT_SETTING_PAGE = 'AccountSettingPage'
  static readonly PRIVACY_SETTING_PAGE = 'PrivacySettingPage'
  static readonly ABOUT_US_PAGE = 'AboutUsPage'
}