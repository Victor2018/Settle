/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OldProductQuery
 * Author: Victor
 * Date: 2026/12/01 18:20
 * Description: 老系统商品列表查询参数。
 *              OldProductQuery 对应全部菜品 findPageList：
 *              - chipIds 非空表示筛选面板勾选了三级品种，走 cil 过滤且不带 includeSubCategory
 *              - retail/wholeCase、boutique/common 两两互斥：只有一个为 true 时才拼 ipl/pcl，
 *                两个都 true（默认）或都 false 时不拼，与 iOS OptVegetablesViewController 一致
 *              OldStoreProductQuery 对应店铺商品 /store/{id}/products：
 *              sort 取 num / evaluation / price / new，isAsc 0/1，isP 与 productCriteria 默认 -1
 * -----------------------------------------------------------------
 */

export interface OldProductQuery {
  /** 一级分类 id；chipIds 非空时作为二级分类 id（cil 过滤的 categoryId） */
  categoryId: string
  /** 筛选面板勾选的三级品种 entityId 列表 */
  chipIds?: string[]
  /** 筛选面板选中了某二级分类的「全部」：只按二级 categoryId 过滤，不带 includeSubCategory */
  chipAll?: boolean
  /** 数电 chip：invoiceEligibility=1 */
  invoiceEligibility?: boolean
  /** 排序串，形如 {'popularity':1}，见 OldProductVM 的默认排序 */
  sort: string
  /** 零售（默认开） */
  retail: boolean
  /** 整件（默认开） */
  wholeCase: boolean
  /** 精品（默认开） */
  boutique: boolean
  /** 通货（默认开） */
  common: boolean
  /** 食堂菜入口：接口固定 isCanteen=1 */
  isCanteen: boolean
  page: number
  pageSize: number
  site: string
  date: string
  /** 未登录传空串 */
  userType: string
  fenceGid: string
}

export interface OldStoreProductQuery {
  storeId: string
  /** num 销量 / evaluation 口碑 / price 价格 / new 新品 */
  sort: string
  /** 1 升序 / 0 降序 */
  isAsc: string
  /** 1 整件 / 0 零售 / -1 全部 */
  isP: string
  /** 1 通货 / 2 精品 / -1 全部 */
  productCriteria: string
  /** 空串表示全部分类 */
  categoryId: string
  page: number
  pageSize: number
  site: string
  date: string
  /** 供应商（userType=1）额外传 isShowSalesPromotionProduct=1 */
  isSalesPromotionUser: boolean
}
