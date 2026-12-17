/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: ApiClient
 * Author: Victor
 * Date: 2026/11/26 10:00
 * Description: 应用级 API 客户端，统一持有各业务 Service，实例在构造时创建一次、全工程复用同一对象，
 *              DS 通过 ApiClient.auth() / user() / account() / splash() / captcha() / oldSys() / order() 取实例
 *              请求发送由 HttpClient 负责（ApiClient → Service → HttpClient 单向依赖，
 *              避免 Service 反向依赖 ApiClient 形成循环）
 * -----------------------------------------------------------------
 */
import AuthService from './AuthService'
import UserService from './UserService'
import AccountService from './AccountService'
import SplashService from './SplashService'
import CaptchaService from './CaptchaService'
import OldSysService from './OldSysService'
import OrderService from './OrderService'
import DramaHomeService from './DramaHomeService'
import TheaterService from './TheaterService'

class ApiClient {

  /** 各业务 Service 单例，只在这里创建一次，所有 DS 共用 */
  private authService: AuthService = new AuthService()
  private userService: UserService = new UserService()
  private accountService: AccountService = new AccountService()
  private splashService: SplashService = new SplashService()
  private captchaService: CaptchaService = new CaptchaService()
  private oldSysService: OldSysService = new OldSysService()
  private orderService: OrderService = new OrderService()
  private dramaHomeService: DramaHomeService = new DramaHomeService()
  private theaterService: TheaterService = new TheaterService()

  /** 登录鉴权接口 */
  auth(): AuthService {
    return this.authService
  }

  /** 用户信息接口 */
  user(): UserService {
    return this.userService
  }

  /** 账号管理接口 */
  account(): AccountService {
    return this.accountService
  }

  /** 启动页 / 站点接口 */
  splash(): SplashService {
    return this.splashService
  }

  /** 图形验证码接口 */
  captcha(): CaptchaService {
    return this.captchaService
  }

  /** 老系统接口 */
  oldSys(): OldSysService {
    return this.oldSysService
  }

  /** 采购商订单接口 */
  order(): OrderService {
    return this.orderService
  }

  /** 短剧首页接口 */
  dramaHome(): DramaHomeService {
    return this.dramaHomeService
  }

  /** 短剧剧场接口 */
  theater(): TheaterService {
    return this.theaterService
  }
}

export default new ApiClient()