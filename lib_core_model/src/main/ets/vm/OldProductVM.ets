/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OldProductVM
 * Author: Victor
 * Date: 2026/12/01 18:40
 * Description: 老系统全部菜品 / 经常买 / 商品详情 / 店铺的业务编排。
 *              站点、围栏、登录相关参数的老系统规则全部收口在这里：
 *              - site：选站 id → 登录数据 site → 95（与 OldHomeVM 一致）
 *              - fenceGid：已登录且 isC != 1 时传空，否则取登录数据 fengid
 *              - userType / personId：未登录分别传 "" / "0"，详情图文详情接口例外传 "-1"
 *              - 日期统一 yyyy-MM-dd，每页 10 条（与 iOS 一致）
 *              数组一律归一成空数组，页面不用判空
 * -----------------------------------------------------------------
 */
import {
  OldCartRefreshData,
  OldCategoryItem,
  OldDetailContent,
  OldEvaluate,
  OldEvaluatePage,
  OldOftenBuyCategory,
  OldProduct,
  OldProductPage,
  OldStoreCategory,
  OldStoreDetail,
  OldVoucher
} from '../model/bean/OldProductData'
import OldSysDS from '../datasource/OldSysDS'
import AppModule from '../module/AppModule'

/** 全部菜品列表查询：筛选面板的交互状态由页面持有，业务参数在这里补齐 */
export interface OldDishListParams {
  /** 一级分类 id */
  categoryId: string
  /** 筛选面板勾选的三级品种 entityId；非空时以 chipCategoryId 作为 categoryId 走 cil 过滤 */
  chipIds: string[]
  /** 筛选面板选中了「全部」：只按 chipCategoryId 过滤，不带 includeSubCategory */
  chipAll: boolean
  /** chipIds / chipAll 使用的二级分类 id */
  chipCategoryId: string
  /** 排序串，形如 {'popularity':1} */
  sort: string
  retail: boolean
  wholeCase: boolean
  boutique: boolean
  common: boolean
  /** 数电筛选 */
  invoiceEligibility: boolean
  /** 食堂菜入口固定 isCanteen=1 */
  isCanteen: boolean
  page: number
}

/** 店铺商品列表查询 */
export interface OldStoreListParams {
  storeId: string
  /** num / evaluation / price / new */
  sort: string
  /** 1 升序 / 0 降序 */
  isAsc: string
  isP: string
  productCriteria: string
  categoryId: string
  page: number
}

class OldProductVM {
  /** 每页条数，与 iOS 的 ps=10 一致 */
  readonly PAGE_SIZE: number = 10

  /** 全部菜品一级分类 */
  async requestCategories(): Promise<OldCategoryItem[]> {
    const list = await OldSysDS.findCategories(await this.resolveSiteId(), this.today(), this.resolveFenceGid())
    return Array.isArray(list) ? list : []
  }

  /** 全部菜品商品分页 */
  async requestDishPage(params: OldDishListParams): Promise<OldProductPage> {
    const useChips: boolean = params.chipIds.length > 0 || params.chipAll
    const page = await OldSysDS.findProductPage({
      categoryId: useChips ? params.chipCategoryId : params.categoryId,
      chipIds: params.chipIds,
      chipAll: params.chipAll,
      sort: params.sort,
      retail: params.retail,
      wholeCase: params.wholeCase,
      boutique: params.boutique,
      common: params.common,
      invoiceEligibility: params.invoiceEligibility,
      isCanteen: params.isCanteen,
      page: params.page,
      pageSize: this.PAGE_SIZE,
      site: await this.resolveSiteId(),
      date: this.today(),
      userType: this.userType(),
      fenceGid: this.resolveFenceGid()
    })
    return page ?? ({} as OldProductPage)
  }

  /** 经常买一级分类（未登录不请求，由页面直接走空态） */
  async requestOftenBuyCategories(): Promise<OldOftenBuyCategory[]> {
    const list = await OldSysDS.findOftenBuyCategories()
    return Array.isArray(list) ? list : []
  }

  /** 经常买三级分类 */
  async requestOftenBuyChips(category1: string): Promise<OldOftenBuyCategory[]> {
    const list = await OldSysDS.findOftenBuyChips(category1)
    return Array.isArray(list) ? list : []
  }

  /**
   * 经常买商品：sort ASC 从当前 chip 向上补，DESC 向下补（补足逻辑由页面驱动）
   * @param category3 三级分类 buyOne_id
   * @param ascending true 取 ASC（当前 chip 之前的常买商品）
   */
  async requestOftenBuyProducts(category3: string, page: number,
    ascending: boolean): Promise<OldProductPage> {
    const pageData = await OldSysDS.findOftenBuyProducts(category3, page, this.PAGE_SIZE,
      ascending ? 'ASC' : 'DESC', await this.loginSiteId())
    return pageData ?? ({} as OldProductPage)
  }

  /**
   * 购物车刷新：customerId 销售商取 entityId、采购商取 loginUserId（对齐 iOS loadProductMessage），
   * 返回在售商品的最新字段与失效规格 id，回填由 OldCartStore 完成
   */
  async requestCartRefresh(specIds: string): Promise<OldCartRefreshData> {
    const old = AppModule.get()?.oldLoginData
    const customerId: string = old?.userType === 1 ? `${old?.entityId ?? ''}` : `${old?.loginUserId ?? ''}`
    const data = await OldSysDS.findCartRefresh(specIds, customerId, this.today(), await this.resolveSiteId())
    return data ?? ({} as OldCartRefreshData)
  }

  /** 商品详情 */
  async requestProduct(id: string): Promise<OldProduct | null> {
    return await OldSysDS.findProduct(id, await this.resolveSiteId(), this.today(), this.personId('0'))
  }

  /** 店铺详情 */
  async requestStore(id: string): Promise<OldStoreDetail | null> {
    return await OldSysDS.findStore(id, await this.resolveSiteId(), this.today(), this.personId('0'), this.userType())
  }

  /** 商品评价前两条 */
  async requestEvaluations(productId: string): Promise<OldEvaluate[]> {
    const page: OldEvaluatePage =
      await OldSysDS.findEvaluations(productId, await this.resolveSiteId(), this.today(), this.resolveFenceGid())
    return Array.isArray(page?.items) ? page.items : []
  }

  /** 商品详情评价总数（接口把 total 挂在分页壳上） */
  async requestEvaluationPage(productId: string): Promise<OldEvaluatePage> {
    const page: OldEvaluatePage =
      await OldSysDS.findEvaluations(productId, await this.resolveSiteId(), this.today(), this.resolveFenceGid())
    return page ?? ({} as OldEvaluatePage)
  }

  /** 商品可用券 */
  async requestVouchers(productId: string): Promise<OldVoucher[]> {
    const list = await OldSysDS.findVouchers(productId, await this.resolveSiteId(), this.today(), this.resolveFenceGid())
    return Array.isArray(list) ? list : []
  }

  /** 商品图文详情 */
  async requestProductDetail(productId: string): Promise<OldDetailContent[]> {
    const list = await OldSysDS.findProductDetail(productId, this.personId('-1'), this.userTypeOr('-1'), this.today())
    return Array.isArray(list) ? list : []
  }

  /** 店铺商品分类 */
  async requestStoreCategories(storeId: string): Promise<OldStoreCategory[]> {
    const list =
      await OldSysDS.findStoreCategories(storeId, await this.resolveSiteId(), this.today(), this.resolveFenceGid())
    return Array.isArray(list) ? list : []
  }

  /** 店铺商品分页 */
  async requestStorePage(params: OldStoreListParams): Promise<OldProductPage> {
    const page = await OldSysDS.findStoreProducts({
      storeId: params.storeId,
      sort: params.sort,
      isAsc: params.isAsc,
      isP: params.isP,
      productCriteria: params.productCriteria,
      categoryId: params.categoryId,
      page: params.page,
      pageSize: this.PAGE_SIZE,
      site: await this.resolveSiteId(),
      date: this.today(),
      isSalesPromotionUser: AppModule.get()?.oldLoginData?.userType === 1
    })
    return page ?? ({} as OldProductPage)
  }

  /** 店铺关注 / 取消关注 */
  async requestStoreFavorite(storeId: string, add: boolean): Promise<void> {
    const personId: string = this.personId('0')
    const userType: string = this.userTypeOr('0')
    if (add) {
      await OldSysDS.addStoreFavorite(storeId, personId, userType)
    } else {
      await OldSysDS.delStoreFavorite(storeId, personId, userType)
    }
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

  /** 经常买接口的 site 取登录站点（iOS 用 getLoginSite），未登录回退到选站 id */
  private async loginSiteId(): Promise<string> {
    const site: number | undefined = AppModule.get()?.oldLoginData?.site
    return site === undefined ? await this.resolveSiteId() : `${site}`
  }

  /** 围栏参数：已登录且 isC != 1 时传空，与 iOS isgid 规则一致 */
  private resolveFenceGid(): string {
    const old = AppModule.get()?.oldLoginData
    if (old !== undefined && old.isC !== 1) {
      return ''
    }
    return old?.fengid ?? ''
  }

  /** 登录用户 id，未登录按调用方给的默认值 */
  private personId(fallback: string): string {
    const entityId: number | undefined = AppModule.get()?.oldLoginData?.entityId
    return entityId === undefined ? fallback : `${entityId}`
  }

  /** 登录用户类型，未登录传空串（详情图文接口传 "-1"） */
  private userType(): string {
    return this.userTypeOr('')
  }

  private userTypeOr(fallback: string): string {
    const userType: number | undefined = AppModule.get()?.oldLoginData?.userType
    return userType === undefined ? fallback : `${userType}`
  }

  /** 当天日期 yyyy-MM-dd，与老系统 date 参数格式一致 */
  private today(): string {
    const now = new Date()
    const month: string = `${now.getMonth() + 1}`.padStart(2, '0')
    const day: string = `${now.getDate()}`.padStart(2, '0')
    return `${now.getFullYear()}-${month}-${day}`
  }
}

export default new OldProductVM()
