/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OldSysService
 * Author: Victor
 * Date: 2026/11/26 10:00
 * Description: 老系统接口：登录链路沿用表单 POST；首页与活动接口为 GET（见各方法注释）
 * -----------------------------------------------------------------
 */
import { HashMap } from '@kit.ArkTS'
import { BaseRes, HttpClient } from 'lib_http'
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
import { OldSysApi } from '../api/OldSysApi'
import DeviceUtil from '../utils/DeviceUtil'
import Md5Util from '../utils/Md5Util'

export default class OldSysService {

  /** 老系统验证码登录的固定设备标识 */
  private readonly EQUIPMENT_ID: string = '8be77972-5dbc-475c-b98d-0f7cc145c875'

  /** 查询启动广告 */
  findAllAds(site: string, flag: string): Promise<BaseRes<SplashAdData>> {
    const params = new HashMap<string, string>()
    params.set('site', site)
    params.set('flag', flag)
    // 广告接口不校验 UA，与旧实现保持一致
    return HttpClient.oldForm<SplashAdData>(OldSysApi.AD, params, false)
  }

  /** 发送短信验证码 */
  sendSms(phone: string): Promise<BaseRes<void>> {
    const params = new HashMap<string, string>()
    params.set('userType', '0')
    params.set('smsType', '2')
    params.set('telephone', phone)
    params.set('site', '95')
    return HttpClient.oldForm<void>(OldSysApi.SEND_SMS, params)
  }

  /** 验证码登录 */
  loginByCode(phone: string, code: string): Promise<BaseRes<OldLoginData>> {
    const params = this.buildLoginParams(phone, this.EQUIPMENT_ID)
    params.set('smsCode', code)
    return HttpClient.oldForm<OldLoginData>(OldSysApi.LOGIN, params)
  }

  /** 密码登录，密码按老系统规则做 MD5 */
  async loginByPassword(phone: string, password: string): Promise<BaseRes<OldLoginData>> {
    const deviceId: string = await DeviceUtil.getDeviceId()
    const params = this.buildLoginParams(phone, deviceId)
    params.set('password', Md5Util.encrypt(password))
    return HttpClient.oldForm<OldLoginData>(OldSysApi.LOGIN, params)
  }

  /** 老系统登录公共参数 */
  private buildLoginParams(phone: string, deviceId: string): HashMap<string, string> {
    const params = new HashMap<string, string>()
    params.set('sourceType', 'android')
    params.set('loginType', '0')
    params.set('isShowC', '0')
    params.set('equipmentIdentification', deviceId)
    params.set('uniqueId', deviceId)
    params.set('account', phone)
    return params
  }

  /** 首页轮播（GET），date 为 yyyy-MM-dd */
  findHomeBanners(site: string, date: string, fenceGid: string): Promise<BaseRes<OldHomeBannerPage>> {
    const params = new HashMap<string, string>()
    params.set('site', site)
    params.set('flag', '0')
    params.set('date', date)
    params.set('fenceGid', fenceGid)
    params.set('isShowC', '0')
    return HttpClient.oldGet<OldHomeBannerPage>(OldSysApi.HOME_ACTIVITY_LIST, params)
  }

  /** 金刚区一级分类（GET） */
  findHomeCategories(site: string): Promise<BaseRes<OldHomeCategory[]>> {
    const params = new HashMap<string, string>()
    params.set('site', site)
    return HttpClient.oldGet<OldHomeCategory[]>(OldSysApi.HOME_CATEGORY_LIST, params)
  }

  /** 金刚区功能位（POST 表单，iOS 侧即表单提交） */
  findHomeIcons(site: string, fenceGid: string): Promise<BaseRes<OldHomeIconPage>> {
    const params = new HashMap<string, string>()
    params.set('site', site)
    params.set('fenceGid', fenceGid)
    return HttpClient.oldForm<OldHomeIconPage>(OldSysApi.HOME_ICON_LIST, params)
  }

  /** 爆品 / 秒杀 / 清仓活动块（GET，接口路径自带 pageable=1） */
  findActivityProductShow(site: string, date: string, fenceGid: string): Promise<BaseRes<OldHomeActivityBlock[]>> {
    const params = new HashMap<string, string>()
    params.set('site', site)
    params.set('date', date)
    params.set('fenceGid', fenceGid)
    return HttpClient.oldGet<OldHomeActivityBlock[]>(OldSysApi.ACTIVITY_PRODUCT_SHOW, params)
  }

  /** 大集优选专区 tab（GET，site 直接拼在路径上） */
  findZoneMenus(site: string): Promise<BaseRes<OldHomeZoneMenu[]>> {
    return HttpClient.oldGet<OldHomeZoneMenu[]>(`${OldSysApi.SPECIAL_PRODUCT_MENU}${site}`)
  }

  /** 大集优选专区商品（GET，versionName 形如 V1.0.0） */
  findZoneProducts(site: string, specialZoneId: string, versionName: string): Promise<BaseRes<OldHomeZoneProduct[]>> {
    const params = new HashMap<string, string>()
    params.set('versionType', 'ios')
    params.set('site', site)
    params.set('specialZoneId', specialZoneId)
    params.set('versionName', versionName)
    return HttpClient.oldGet<OldHomeZoneProduct[]>(OldSysApi.SPECIAL_PRODUCT_SEARCH, params)
  }

  /** 全部菜品一级分类（GET，iOS 侧 NetworkManage 统一补 site/date/fenceGid/versionType） */
  findCategories(site: string, date: string, fenceGid: string): Promise<BaseRes<OldCategoryItem[]>> {
    const params = new HashMap<string, string>()
    params.set('site', site)
    params.set('date', date)
    params.set('fenceGid', fenceGid)
    params.set('versionType', 'Ios')
    return HttpClient.oldGet<OldCategoryItem[]>(OldSysApi.CATEGORY_LIST, params)
  }

  /**
   * 全部菜品商品分页（GET）。
   * 对齐 iOS：未勾选三级品种时走 categoryId + includeSubCategory=1；
   * 勾选后改为 cil 过滤（多值重复 key，只能拼在路径上），categoryId 取选中品种所属二级分类；
   * 选中二级分类的「全部」时只传该二级 categoryId、不带 includeSubCategory
   */
  findProductPage(query: OldProductQuery): Promise<BaseRes<OldProductPage>> {
    const chipIds: string[] = query.chipIds ?? []
    let path: string = ''
    if (chipIds.length > 0 || query.chipAll === true) {
      if (chipIds.length > 0) {
        const cil: string[] = []
        chipIds.forEach((id: string) => cil.push(`cil=${id}`))
        path = `${OldSysApi.PRODUCT_SEARCH_PAGE}?status=1&${cil.join('&')}&categoryId=${query.categoryId}`
      } else {
        path = `${OldSysApi.PRODUCT_SEARCH_PAGE}?status=1&categoryId=${query.categoryId}`
      }
    } else {
      path = `${OldSysApi.PRODUCT_SEARCH_PAGE}?status=1&categoryId=${query.categoryId}&includeSubCategory=1`
    }
    const params = new HashMap<string, string>()
    params.set('sort', query.sort)
    params.set('pn', `${query.page}`)
    params.set('ps', `${query.pageSize}`)
    params.set('date', query.date)
    params.set('userType', query.userType)
    params.set('fenceGid', query.fenceGid)
    params.set('site', query.site)
    params.set('versionType', 'Ios')
    // 零售 / 整件、精品 / 通货 互斥时才生效，两个都开等于不过滤
    if (query.retail !== query.wholeCase) {
      params.set('ipl', query.retail ? '0' : '1')
    }
    if (query.boutique !== query.common) {
      params.set('pcl', query.boutique ? '2' : '1')
    }
    if (query.isCanteen) {
      params.set('isCanteen', '1')
    }
    if (query.invoiceEligibility === true) {
      params.set('invoiceEligibility', '1')
    }
    return HttpClient.oldGet<OldProductPage>(path, params)
  }

  /** 经常买一级分类（POST 表单，空参） */
  findOftenBuyCategories(): Promise<BaseRes<OldOftenBuyCategory[]>> {
    return HttpClient.oldForm<OldOftenBuyCategory[]>(OldSysApi.OFTEN_BUY_CATEGORY1, new HashMap<string, string>())
  }

  /** 经常买三级分类（POST 表单，category1 为一级分类 buyOne_id） */
  findOftenBuyChips(category1: string): Promise<BaseRes<OldOftenBuyCategory[]>> {
    const params = new HashMap<string, string>()
    params.set('category1', category1)
    return HttpClient.oldForm<OldOftenBuyCategory[]>(OldSysApi.OFTEN_BUY_CATEGORY3, params)
  }

  /** 经常买商品（POST 表单，sort 取 ASC / DESC，category3 为三级分类 buyOne_id） */
  findOftenBuyProducts(category3: string, page: number, pageSize: number, sort: string,
    site: string): Promise<BaseRes<OldProductPage>> {
    const params = new HashMap<string, string>()
    params.set('category3', category3)
    params.set('pn', `${page}`)
    params.set('ps', `${pageSize}`)
    params.set('sort', sort)
    params.set('site', site)
    return HttpClient.oldForm<OldProductPage>(OldSysApi.OFTEN_BUY_PRODUCT, params)
  }

  /** 购物车刷新（GET，specIds 逗号分隔；customerId 销售商取 entityId、采购商取 loginUserId） */
  findCartRefresh(specIds: string, customerId: string, date: string,
    site: string): Promise<BaseRes<OldCartRefreshData>> {
    const params = new HashMap<string, string>()
    params.set('specIds', specIds)
    params.set('customerId', customerId)
    params.set('date', date)
    params.set('site', site)
    return HttpClient.oldGet<OldCartRefreshData>(OldSysApi.PRODUCT_FIND_ONE_BASE, params)
  }

  /** 商品详情（GET，personId 未登录传 "0"） */
  findProduct(id: string, site: string, date: string, personId: string): Promise<BaseRes<OldProduct>> {
    const params = new HashMap<string, string>()
    params.set('site', site)
    params.set('date', date)
    params.set('personId', personId)
    return HttpClient.oldGet<OldProduct>(`${OldSysApi.PRODUCT_FIND_ONE}${id}`, params)
  }

  /** 店铺详情（GET，personId 未登录传 "0"） */
  findStore(id: string, site: string, date: string, personId: string,
    userType: string): Promise<BaseRes<OldStoreDetail>> {
    const params = new HashMap<string, string>()
    params.set('site', site)
    params.set('date', date)
    params.set('personId', personId)
    params.set('userType', userType)
    return HttpClient.oldGet<OldStoreDetail>(`${OldSysApi.STORE_FIND_ONE}${id}`, params)
  }

  /** 商品评价前两条（GET，路径自带 productId/pn/ps） */
  findEvaluations(productId: string, site: string, date: string,
    fenceGid: string): Promise<BaseRes<OldEvaluatePage>> {
    const path: string = `${OldSysApi.PRODUCT_EVALUATION}?productId=${productId}&pn=1&ps=2`
    const params = new HashMap<string, string>()
    params.set('site', site)
    params.set('date', date)
    params.set('fenceGid', fenceGid)
    params.set('versionType', 'Ios')
    return HttpClient.oldGet<OldEvaluatePage>(path, params)
  }

  /** 商品可用券（GET，iOS 只传 productId，其余由 NetworkManage 自动补） */
  findVouchers(productId: string, site: string, date: string, fenceGid: string): Promise<BaseRes<OldVoucher[]>> {
    const params = new HashMap<string, string>()
    params.set('productId', productId)
    params.set('site', site)
    params.set('date', date)
    params.set('fenceGid', fenceGid)
    params.set('versionType', 'Ios')
    return HttpClient.oldGet<OldVoucher[]>(OldSysApi.PRODUCT_VOUCHER, params)
  }

  /** 商品图文详情（GET，personId/userType 未登录传 "-1"） */
  findProductDetail(productId: string, personId: string, userType: string,
    date: string): Promise<BaseRes<OldDetailContent[]>> {
    const params = new HashMap<string, string>()
    params.set('personId', personId)
    params.set('userType', userType)
    params.set('date', date)
    return HttpClient.oldGet<OldDetailContent[]>(`${OldSysApi.PRODUCT_DETAIL}${productId}`, params)
  }

  /** 店铺商品分类（GET） */
  findStoreCategories(storeId: string, site: string, date: string,
    fenceGid: string): Promise<BaseRes<OldStoreCategory[]>> {
    const params = new HashMap<string, string>()
    params.set('site', site)
    params.set('storeId', storeId)
    params.set('flag', '1')
    params.set('date', date)
    params.set('fenceGid', fenceGid)
    params.set('versionType', 'Ios')
    return HttpClient.oldGet<OldStoreCategory[]>(OldSysApi.STORE_CATEGORY_LIST, params)
  }

  /** 店铺商品分页（GET，路径自带 status/pn/ps/date，其余走查询参数） */
  findStoreProducts(query: OldStoreProductQuery): Promise<BaseRes<OldProductPage>> {
    const path: string =
      `${OldSysApi.STORE_PRODUCTS}${query.storeId}/products?status=1&pn=${query.page}&ps=${query.pageSize}&date=${query.date}`
    const params = new HashMap<string, string>()
    params.set('sort', query.sort)
    params.set('isAsc', query.isAsc)
    params.set('isP', query.isP)
    params.set('productCriteria', query.productCriteria)
    params.set('categoryId', query.categoryId)
    params.set('site', query.site)
    params.set('isHideOutOfStock', '1')
    params.set('isHideSaleStopped', '1')
    if (query.isSalesPromotionUser) {
      params.set('isShowSalesPromotionProduct', '1')
    }
    params.set('versionType', 'Ios')
    return HttpClient.oldGet<OldProductPage>(path, params)
  }

  /** 店铺关注（GET，type=1 表示收藏对象为店铺） */
  addStoreFavorite(storeId: string, personId: string, userType: string): Promise<BaseRes<void>> {
    return this.favoriteRequest(OldSysApi.FAVORITE_ADD, storeId, personId, userType)
  }

  /** 取消关注店铺（GET） */
  delStoreFavorite(storeId: string, personId: string, userType: string): Promise<BaseRes<void>> {
    return this.favoriteRequest(OldSysApi.FAVORITE_DEL, storeId, personId, userType)
  }

  private favoriteRequest(api: string, storeId: string, personId: string,
    userType: string): Promise<BaseRes<void>> {
    const params = new HashMap<string, string>()
    params.set('storeOrProdId', storeId)
    params.set('personId', personId)
    params.set('type', '1')
    params.set('userType', userType)
    return HttpClient.oldGet<void>(api, params)
  }
}