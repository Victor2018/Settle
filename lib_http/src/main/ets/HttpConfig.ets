/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: HttpConfig
 * Author: Victor
 * Date: 2026/11/27 14:00
 * Description: 网络层全局配置与宿主能力注入点
 *              1. TIME_OUT / logEnable：对应 ApiClient.TIME_OUT、ApiClient.logEnable
 *              2. 全局 header 表：对应 ApiClient.addHeader / getHttpHeaderParms
 *              3. HttpProvider：lib_http 不依赖任何业务模块，域名、token、老系统 UA、
 *                 会话失效处理都由宿主在 Ability.onCreate 里注入
 * -----------------------------------------------------------------
 */
import { HashMap } from '@kit.ArkTS'
import HttpLogger from './utils/HttpLogger'

/**
 * 宿主业务能力注入契约，避免 lib_http 反向依赖业务模块
 */
export interface HttpProvider {
  /** 按新旧系统返回请求域名 */
  getBaseUrl(isOldSystem: boolean): string
  /** 读取本地登录 token，未登录返回空串 */
  getToken(): Promise<string>
  /** 老系统接口携带的 user-agent */
  getUserAgent(): string
  /** 会话失效回调（401 登录失效 / 409 被踢下线 / 上传接口 2001~2003），跳转由宿主决定 */
  onSessionInvalid(code: string): void
  /** 老系统会话 Cookie（登录响应 Set-Cookie 下发），未获取时返回空串 */
  getOldCookie(): Promise<string>
  /** 保存老系统会话 Cookie，后续老系统请求以 Cookie 头携带 */
  saveOldCookie(cookie: string): void
}

class HttpConfig {
  /** 连接与读取超时 */
  TIME_OUT: number = 60000
  /** 是否打印请求/响应日志 */
  logEnable: boolean = true

  private readonly TAG: string = 'HttpConfig'
  private provider: HttpProvider | null = null
  /** 全局请求头表 */
  private globalHeaders: HashMap<string, string> = new HashMap<string, string>()

  /**
   * 注入宿主能力，必须在发起首个请求前调用
   * @param provider 宿主实现
   */
  init(provider: HttpProvider): void {
    this.provider = provider
  }

  getBaseUrl(isOldSystem: boolean = false): string {
    if (this.provider) {
      return this.provider.getBaseUrl(isOldSystem)
    }
    HttpLogger.error(this.TAG, 'provider is null, call HttpClient.init() in Ability.onCreate first')
    return ''
  }

  async getToken(): Promise<string> {
    if (!this.provider) {
      return ''
    }
    try {
      return await this.provider.getToken()
    } catch (error) {
      HttpLogger.error(this.TAG, `getToken-error = ${error}`)
      return ''
    }
  }

  getUserAgent(): string {
    if (this.provider) {
      return this.provider.getUserAgent()
    }
    return ''
  }

  /** 会话失效通知宿主，宿主自行决定清缓存与跳登录 */
  notifySessionInvalid(code: string): void {
    HttpLogger.error(this.TAG, `session invalid, code = ${code}`)
    if (this.provider) {
      this.provider.onSessionInvalid(code)
    }
  }

  async getOldCookie(): Promise<string> {
    if (!this.provider) {
      return ''
    }
    try {
      return await this.provider.getOldCookie()
    } catch (error) {
      HttpLogger.error(this.TAG, `getOldCookie-error = ${error}`)
      return ''
    }
  }

  saveOldCookie(cookie: string): void {
    if (this.provider) {
      this.provider.saveOldCookie(cookie)
    }
  }

  /** 追加全局请求头（渠道号、灰度标记等），对所有请求生效 */
  addHeader(key: string, value: string): void {
    this.globalHeaders.set(key, value)
  }

  removeHeader(key: string): void {
    this.globalHeaders.remove(key)
  }

  getGlobalHeaders(): HashMap<string, string> {
    return this.globalHeaders
  }
}

export default new HttpConfig()