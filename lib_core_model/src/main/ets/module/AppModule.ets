/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AppModule
 * Author: Victor
 * Date: 2026/11/27 13:29
 * Description: 应用级状态模块（由原 AppConfig 与 loginModule 合并）
 *
 *   登录态单一数据源：
 *   - 权威值：内存快照 loginData
 *   - 发布：AppStorage 的 Constants.LOGIN_DATA_STORAGE_KEY 键，UI 用 @StorageLink 订阅
 *   - 持久化：preference 的 Constants.LOGIN_DATA_KEY
 *   用户信息持久化：preference 的 Constants.USER_INFO_DATA_KEY
 *
 *   登录态写入只有两个入口：登录成功 setLoginData()、退出/会话失效 resetLoginData()；
 *   任何页面都不再自行读盘或持有副本，登录/退出后所有订阅方立即刷新。
 *
 *   启动环境（系统标记 SYS_FLAG_KEY / 选站 id CHOOSE_SITE_ID_KEY）同样收口在本模块：
 *   登录、老系统登录、定位选站三处都调 saveSiteChoice()，页面与 VM 不再直接写盘。
 * -----------------------------------------------------------------
 */
import { HttpConfig, JsonUtils } from 'lib_http'
import { LoginData } from '../model/bean/LoginData'
import { UserInfo } from '../model/bean/UserInfo'
import { Constants } from '../utils/Constants'
import PreferenceUtil from '../utils/PreferenceUtil'
import Logger from '../utils/Logger'

class AppModule {
  private readonly TAG: string = 'AppModule'

  /** 内存快照：运行时权威值，非 UI 代码直接同步读取 */
  private loginData: LoginData | null = null

  /** 内存是否已有权威值（读盘完成或已被 setLoginData/resetLoginData 写入），避免重复读盘与回写覆盖 */
  private loaded: boolean = false

  /** 进行中的初始化任务，并发调用复用同一个 Promise */
  private initTask?: Promise<void>

  /**
   * 从 preference 载入登录态并发布到 AppStorage，由 EntryAbility.onCreate 触发一次。
   * 重复调用安全：已载入直接返回，初始化进行中则等待同一任务
   */
  async init(): Promise<void> {
    if (this.loaded) {
      return
    }
    if (!this.initTask) {
      this.initTask = this.loadFromStorage()
    }
    await this.initTask
  }

  /** 同步读取当前登录态，未登录返回 null */
  get(): LoginData | null {
    return this.loginData
  }

  /** 是否已登录：老系统登录只写入 oldLoginData，不能用 token 判空 */
  isLogin(): boolean {
    return this.loginData !== null
  }

  /** token，未登录或老系统登录时为空串；网络层取 token 不再读盘 */
  getToken(): string {
    return this.loginData?.token ?? ''
  }

  /** 登录成功落地：内存 → AppStorage → preference，订阅方立即刷新，持久化异步完成 */
  async setLoginData(data: LoginData): Promise<void> {
    this.loginData = data
    this.loaded = true
    this.notifyLoginDataChanged()
    try {
      await PreferenceUtil.put(Constants.LOGIN_DATA_KEY, JsonUtils.toJSONString(data))
    } catch (err) {
      Logger.error(this.TAG, `setLoginData failed: ${JSON.stringify(err)}`)
    }
  }

  /** 退出登录 / 会话失效：先清内存与 AppStorage（UI 立即变为未登录），再清磁盘 */
  async resetLoginData(): Promise<void> {
    this.loginData = null
    this.loaded = true
    this.notifyLoginDataChanged()
    // 老系统会话 Cookie 与登录态同生命周期，换账号时不能带上旧会话
    HttpConfig.saveOldCookie('')
    try {
      await PreferenceUtil.put(Constants.LOGIN_DATA_KEY, '')
    } catch (err) {
      Logger.error(this.TAG, `resetLoginData failed: ${JSON.stringify(err)}`)
    }
  }

  /** 用户信息落地：写 preference 的 USER_INFO_DATA_KEY */
  async setUserInfo(data: UserInfo) {
    let value = await PreferenceUtil.put(Constants.USER_INFO_DATA_KEY, JsonUtils.toJSONString(data))
    return value
  }

  /** 读取本地用户信息，未写入过或报文非法时返回空对象（不是 null，调用方可直接取字段） */
  async getUserInfo(): Promise<UserInfo> {
    let value = await PreferenceUtil.getString(Constants.USER_INFO_DATA_KEY)
    const info: UserInfo | '' = JsonUtils.parseObject<UserInfo>(value)
    return info === '' ? new UserInfo() : info
  }

  /**
   * 启动环境写入：系统标记（1 新系统 / 2 老系统）与选站 id 一起落地
   * 登录、老系统登录、定位选站三处共用，VM 不再各自 import PreferenceUtil 写盘
   */
  async saveSiteChoice(systemFlag: number, siteId: string): Promise<void> {
    await PreferenceUtil.put(Constants.SYS_FLAG_KEY, systemFlag)
    await PreferenceUtil.put(Constants.CHOOSE_SITE_ID_KEY, siteId)
  }

  /** 系统标记：未选站时返回 0，调用方按「未开通」处理并走选站引导 */
  async getSystemFlag(): Promise<number> {
    return PreferenceUtil.getNumber(Constants.SYS_FLAG_KEY, 0)
  }

  /** 当前选站 id，未选站返回空串，调用方自行兜底 */
  async getChooseSiteId(): Promise<string> {
    return PreferenceUtil.getString(Constants.CHOOSE_SITE_ID_KEY)
  }

  /** 通知登录态变化：把当前值重置到 AppStorage，整对象替换才会触发 @StorageLink 刷新 */
  private notifyLoginDataChanged(): void {
    AppStorage.setOrCreate(Constants.LOGIN_DATA_STORAGE_KEY, this.loginData)
  }

  private async loadFromStorage(): Promise<void> {
    try {
      const value = await PreferenceUtil.getString(Constants.LOGIN_DATA_KEY)
      // 读盘期间已完成登录/登出时，内存值更新，磁盘结果作废
      if (this.loaded) {
        return
      }
      // 读盘结果统一走 JsonUtils 反解，空串（未登录 / 报文非法）按未登录处理
      const parsed: LoginData | '' = JsonUtils.parseObject<LoginData>(value)
      this.loginData = parsed === '' ? null : parsed
    } catch (err) {
      Logger.error(this.TAG, `load loginData failed: ${JSON.stringify(err)}`)
      this.loginData = null
    }
    this.loaded = true
    this.notifyLoginDataChanged()
  }
}

export default new AppModule()