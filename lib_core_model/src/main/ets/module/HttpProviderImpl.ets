/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: HttpProviderImpl
 * Author: Victor
 * Date: 2026/11/27 14:30
 * Description: lib_http 的 HttpProvider 业务实现：把域名、token、老系统 UA 与会话失效处理
 *              注入网络层，lib_http 因此不需要反向依赖 lib_core_model。
 *              会话失效的实际动作（清本地登录缓存 + 回主干 + 进登录页）放在这里，
 *              因为跳转依赖 RouterModule，属于业务能力
 * -----------------------------------------------------------------
 */
import { HttpProvider } from 'lib_http'
import WebConfig from '../utils/WebConfig'
import AppModule from './AppModule'
import DeviceUtil from '../utils/DeviceUtil'
import RouterModule from '../router/RouterModule'
import RouteContracts from '../router/RouteContracts'
import PreferenceUtil from '../utils/PreferenceUtil'
import { Constants } from '../utils/Constants'
import Logger from '../utils/Logger'

class HttpProviderImpl implements HttpProvider {
  private readonly TAG: string = 'HttpProviderImpl'

  /** 老系统会话 Cookie 内存快照：首次读盘后驻留，避免每个老系统请求都读盘 */
  private oldCookie: string = ''
  private oldCookieLoaded: boolean = false

  /** 域名：新系统与老系统各一套，由 WebConfig 按构建环境决定 */
  getBaseUrl(isOldSystem: boolean): string {
    return WebConfig.getBaseUrl(isOldSystem)
  }

  /** token：登录态单一数据源同步读取，未登录返回空串，网络层据此决定是否带 token 头 */
  async getToken(): Promise<string> {
    // 首次请求可能早于 EntryAbility 的初始化完成，这里等待同一个载入任务（幂等）
    await AppModule.init()
    return AppModule.getToken()
  }

  /** 老系统接口校验的 UA，按厂商/型号/系统/ROM 拼接 */
  getUserAgent(): string {
    return DeviceUtil.getOldSysHttpUserAgent()
  }

  /** 老系统会话 Cookie：首次读盘后驻留内存；退出登录时由 AppModule 置空并落盘 */
  async getOldCookie(): Promise<string> {
    if (this.oldCookieLoaded) {
      return this.oldCookie
    }
    try {
      const value: string = await PreferenceUtil.getString(Constants.OLD_COOKIE_KEY)
      this.oldCookie = typeof value === 'string' ? value : ''
    } catch (err) {
      Logger.error(this.TAG, `getOldCookie failed: ${JSON.stringify(err)}`)
    }
    this.oldCookieLoaded = true
    return this.oldCookie
  }

  saveOldCookie(cookie: string): void {
    this.oldCookie = cookie
    this.oldCookieLoaded = true
    PreferenceUtil.put(Constants.OLD_COOKIE_KEY, cookie).catch((err: Error) => {
      Logger.error(this.TAG, `saveOldCookie failed: ${JSON.stringify(err)}`)
    })
  }

  /**
   * 会话失效（401 登录失效 / 409 被踢下线）：清本地登录缓存 → 回 Navigation 主干 → 强制进登录页，
   * 登录页只保留一个实例，避免多次失效叠加出多个页面
   * @param code 网络层归一化后的状态码
   */
  onSessionInvalid(code: string): void {
    Logger.error(this.TAG, `onSessionInvalid-code = ${code}`)
    // 先清内存与 AppStorage，订阅登录态的页面立即变为未登录；磁盘清理异步进行
    AppModule.resetLoginData().catch((err: Error) => {
      Logger.error(this.TAG, `reset login state failed: ${JSON.stringify(err)}`)
    })
    // 这里直接调 RouterModule 而不走 lib_common 的 NavigationUtils：lib_core_model 不能反向依赖 lib_common
    RouterModule.get().backOtherThenMainPage()
    RouterModule.get().push(RouteContracts.LoginPage, undefined, LaunchMode.POP_TO_SINGLETON)
  }
}

export default new HttpProviderImpl()