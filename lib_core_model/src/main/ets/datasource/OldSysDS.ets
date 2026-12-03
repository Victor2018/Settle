/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OldSysDS
 * Author: Victor
 * Date: 2026/11/26 14:00
 * Description: 老系统数据源：广告、短信、登录、首页与活动，分流由 AbsDS 统一完成
 * -----------------------------------------------------------------
 */
import { AbsDS } from 'lib_http'
import { SplashAdData } from '../model/bean/SplashAdData'
import { OldLoginData } from '../model/bean/OldLoginData'
import {
  OldHomeActivityBlock,
  OldHomeBannerPage,
  OldHomeCategory,
  OldHomeIconPage,
  OldHomeZoneMenu,
  OldHomeZoneProduct
} from '../model/bean/OldHomeData'
import {
  OldCartRefreshData,
  OldCategoryItem,
  OldDetailContent,
  OldEvaluatePage,
  OldOftenBuyCategory,
  OldProduct,
  OldProductPage,
  OldStoreCategory,
  OldStoreDetail,
  OldVoucher
} from '../model/bean/OldProductData'
import { OldProductQuery, OldStoreProductQuery } from '../model/request/OldProductQuery'
import ApiClient from '../service/ApiClient'

class OldSysDS extends AbsDS {

  /** 查询启动广告 */
  findAllAds(site: string, flag: string): Promise<SplashAdData> {
    return this.dispatch(ApiClient.oldSys().findAllAds(site, flag))
  }

  /** 发送短信验证码 */
  sendSms(phone: string): Promise<void> {
    return this.dispatch(ApiClient.oldSys().sendSms(phone))
  }

  /** 验证码登录 */
  loginByCode(phone: string, code: string): Promise<OldLoginData> {
    return this.dispatch(ApiClient.oldSys().loginByCode(phone, code))
  }

  /** 密码登录 */
  loginByPassword(phone: string, password: string): Promise<OldLoginData> {
    return this.dispatch(ApiClient.oldSys().loginByPassword(phone, password))
  }

  /** 首页轮播 */
  findHomeBanners(site: string, date: string, fenceGid: string): Promise<OldHomeBannerPage> {
    return this.dispatch(ApiClient.oldSys().findHomeBanners(site, date, fenceGid))
  }

  /** 金刚区一级分类 */
  findHomeCategories(site: string): Promise<OldHomeCategory[]> {
    return this.dispatch(ApiClient.oldSys().findHomeCategories(site))
  }

  /** 金刚区功能位 */
  findHomeIcons(site: string, fenceGid: string): Promise<OldHomeIconPage> {
    return this.dispatch(ApiClient.oldSys().findHomeIcons(site, fenceGid))
  }

  /** 爆品 / 秒杀 / 清仓活动块 */
  findActivityProductShow(site: string, date: string, fenceGid: string): Promise<OldHomeActivityBlock[]> {
    return this.dispatch(ApiClient.oldSys().findActivityProductShow(site, date, fenceGid))
  }

  /** 大集优选专区 tab */
  findZoneMenus(site: string): Promise<OldHomeZoneMenu[]> {
    return this.dispatch(ApiClient.oldSys().findZoneMenus(site))
  }

  /** 大集优选专区商品 */
  findZoneProducts(site: string, specialZoneId: string, versionName: string): Promise<OldHomeZoneProduct[]> {
    return this.dispatch(ApiClient.oldSys().findZoneProducts(site, specialZoneId, versionName))
  }

  /** 全部菜品一级分类 */
  findCategories(site: string, date: string, fenceGid: string): Promise<OldCategoryItem[]> {
    return this.dispatch(ApiClient.oldSys().findCategories(site, date, fenceGid))
  }

  /** 全部菜品商品分页 */
  findProductPage(query: OldProductQuery): Promise<OldProductPage> {
    return this.dispatch(ApiClient.oldSys().findProductPage(query))
  }

  /** 经常买一级分类 */
  findOftenBuyCategories(): Promise<OldOftenBuyCategory[]> {
    return this.dispatch(ApiClient.oldSys().findOftenBuyCategories())
  }

  /** 经常买三级分类 */
  findOftenBuyChips(category1: string): Promise<OldOftenBuyCategory[]> {
    return this.dispatch(ApiClient.oldSys().findOftenBuyChips(category1))
  }

  /** 经常买商品 */
  findOftenBuyProducts(category3: string, page: number, pageSize: number, sort: string,
    site: string): Promise<OldProductPage> {
    return this.dispatch(ApiClient.oldSys().findOftenBuyProducts(category3, page, pageSize, sort, site))
  }

  /** 购物车刷新 */
  findCartRefresh(specIds: string, customerId: string, date: string, site: string): Promise<OldCartRefreshData> {
    return this.dispatch(ApiClient.oldSys().findCartRefresh(specIds, customerId, date, site))
  }

  /** 商品详情 */
  findProduct(id: string, site: string, date: string, personId: string): Promise<OldProduct> {
    return this.dispatch(ApiClient.oldSys().findProduct(id, site, date, personId))
  }

  /** 店铺详情 */
  findStore(id: string, site: string, date: string, personId: string, userType: string): Promise<OldStoreDetail> {
    return this.dispatch(ApiClient.oldSys().findStore(id, site, date, personId, userType))
  }

  /** 商品评价前两条 */
  findEvaluations(productId: string, site: string, date: string, fenceGid: string): Promise<OldEvaluatePage> {
    return this.dispatch(ApiClient.oldSys().findEvaluations(productId, site, date, fenceGid))
  }

  /** 商品可用券 */
  findVouchers(productId: string, site: string, date: string, fenceGid: string): Promise<OldVoucher[]> {
    return this.dispatch(ApiClient.oldSys().findVouchers(productId, site, date, fenceGid))
  }

  /** 商品图文详情 */
  findProductDetail(productId: string, personId: string, userType: string,
    date: string): Promise<OldDetailContent[]> {
    return this.dispatch(ApiClient.oldSys().findProductDetail(productId, personId, userType, date))
  }

  /** 店铺商品分类 */
  findStoreCategories(storeId: string, site: string, date: string, fenceGid: string): Promise<OldStoreCategory[]> {
    return this.dispatch(ApiClient.oldSys().findStoreCategories(storeId, site, date, fenceGid))
  }

  /** 店铺商品分页 */
  findStoreProducts(query: OldStoreProductQuery): Promise<OldProductPage> {
    return this.dispatch(ApiClient.oldSys().findStoreProducts(query))
  }

  /** 关注店铺 */
  addStoreFavorite(storeId: string, personId: string, userType: string): Promise<void> {
    return this.dispatch(ApiClient.oldSys().addStoreFavorite(storeId, personId, userType))
  }

  /** 取消关注店铺 */
  delStoreFavorite(storeId: string, personId: string, userType: string): Promise<void> {
    return this.dispatch(ApiClient.oldSys().delStoreFavorite(storeId, personId, userType))
  }
}

export default new OldSysDS()