/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OldHomeVM
 * Author: Victor
 * Date: 2026/12/01 11:00
 * Description: 老系统首页与活动业务：轮播、金刚区、活动块、大集优选专区。
 *              站点与围栏参数的老系统规则收口在这里：
 *              - site：选站 id，缺省回退登录数据里的 site，再回退 '95'
 *              - fenceGid：已登录且 isC != 1 时传空（与 iOS isgid 规则一致），否则取登录数据 fengid
 *              - date：当天 yyyy-MM-dd
 *              返回数组方法一律把空壳归一成空数组，页面不用判空
 * -----------------------------------------------------------------
 */
import {
  OldHomeActivityBlock,
  OldHomeBanner,
  OldHomeCategory,
  OldHomeIconEntry,
  OldHomeZoneMenu,
  OldHomeZoneProduct
} from '../model/bean/OldHomeData'
import OldSysDS from '../datasource/OldSysDS'
import AppModule from '../module/AppModule'

class OldHomeVM {

  /** 首页轮播 */
  async requestBanners(): Promise<OldHomeBanner[]> {
    const page = await OldSysDS.findHomeBanners(await this.resolveSiteId(), this.today(), this.resolveFenceGid())
    return Array.isArray(page?.items) ? page.items : []
  }

  /** 金刚区一级分类 */
  async requestCategories(): Promise<OldHomeCategory[]> {
    const list = await OldSysDS.findHomeCategories(await this.resolveSiteId())
    return Array.isArray(list) ? list : []
  }

  /** 金刚区功能位（食堂菜等，本地服务由页面过滤） */
  async requestIcons(): Promise<OldHomeIconEntry[]> {
    const page = await OldSysDS.findHomeIcons(await this.resolveSiteId(), this.resolveFenceGid())
    return Array.isArray(page?.items) ? page.items : []
  }

  /** 爆品 / 秒杀 / 清仓活动块 */
  async requestActivityBlocks(): Promise<OldHomeActivityBlock[]> {
    const list = await OldSysDS.findActivityProductShow(await this.resolveSiteId(), this.today(), this.resolveFenceGid())
    return Array.isArray(list) ? list : []
  }

  /** 大集优选专区 tab */
  async requestZoneMenus(): Promise<OldHomeZoneMenu[]> {
    const list = await OldSysDS.findZoneMenus(await this.resolveSiteId())
    return Array.isArray(list) ? list : []
  }

  /** 大集优选专区商品分组，versionName 形如 V1.0.0，由页面从应用信息取 */
  async requestZoneProducts(specialZoneId: string, versionName: string): Promise<OldHomeZoneProduct[]> {
    const list = await OldSysDS.findZoneProducts(await this.resolveSiteId(), specialZoneId, versionName)
    return Array.isArray(list) ? list : []
  }

  /** 老系统站点：选站 id → 登录数据 site → 95 */
  private async resolveSiteId(): Promise<string> {
    const chooseSiteId: string = await AppModule.getChooseSiteId()
    if (chooseSiteId.length > 0) {
      return chooseSiteId
    }
    const site: number | undefined = AppModule.get()?.oldLoginData?.site
    return site === undefined ? '95' : `${site}`
  }

  /** 围栏参数：已登录且 isC != 1 时传空，与 iOS isgid 规则一致 */
  private resolveFenceGid(): string {
    const old = AppModule.get()?.oldLoginData
    if (old !== undefined && old.isC !== 1) {
      return ''
    }
    return old?.fengid ?? ''
  }

  /** 当天日期 yyyy-MM-dd，与老系统 date 参数格式一致 */
  private today(): string {
    const now = new Date()
    const month: string = `${now.getMonth() + 1}`.padStart(2, '0')
    const day: string = `${now.getDate()}`.padStart(2, '0')
    return `${now.getFullYear()}-${month}-${day}`
  }
}

export default new OldHomeVM()
