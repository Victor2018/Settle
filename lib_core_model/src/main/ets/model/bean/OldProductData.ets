/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OldProductData
 * Author: Victor
 * Date: 2026/12/01 18:00
 * Description: 老系统全部菜品 / 经常买 / 商品详情 / 店铺接口的数据模型
 *              （对应 iOS OptVegetablesViewController、HFBuyOftenCtrl、ZGoodsDetailVC、HFStoreDetailCtrl）。
 *              接口字段为下划线 / 驼峰混用，属性名与 JSON 保持一致，JsonUtils 反解时直接映射；
 *              老系统列表把规格放在 specs 数组里，价格展示统一按 specs[0] + levelType 规则计算。
 * -----------------------------------------------------------------
 */

/** 老系统商品规格，列表与详情共用 */
export class OldProductSpec {
  specId?: number
  productId?: number
  price?: number
  originalPrice?: number
  avgPrice?: number
  avgUnit?: string
  /** 一级单位（袋 / 箱） */
  level1Unit?: string
  level2Unit?: string
  level2Value?: number
  level3Unit?: string
  level3Value?: number
  /** 1 单价 / 2 两级 / 3 三级 */
  levelType?: number
  stock?: number
  /** 尝鲜价标记：与商品的 isSalesPromotionProduct 同时为 1 时按促销限购 */
  isSalesPromotionCustomer?: number
  /** 销售单位文案（部分接口放在规格上） */
  unit?: string
}

/** 老系统商品（列表 item 与详情主体共用，详情多几个专属字段） */
export class OldProduct {
  entityId?: number
  name?: string
  image?: string
  /** 商品属性 JSON 串，形如 [{"pName":"品牌","pValue":"xx"}] */
  productProperty?: string
  storeId?: number
  storeName?: string
  /** 店铺所在站点，加购时与登录用户 customerStationId 比较 */
  storeStation?: number
  /** 1 促销 / 3 热销 / 4 爆款（老系统标签口径） */
  productType?: number
  /** 1 通货 / 2 精品 */
  productCriteria?: number
  isCanteen?: number
  isSuperior?: number
  /** 1 整件商品 */
  isP?: number
  invoiceEligibility?: number
  credentialsImage?: string
  monthSaleNumbers?: number
  minPrice?: number
  maxPrice?: number
  unit?: string
  originPrice?: number
  allowPurchase?: number
  alreadyPurchase?: number
  isBSeckill?: number
  isBClearance?: number
  isSalesPromotionProduct?: number
  promotionalInventory?: number
  customerLimit?: number
  /** 1 表示该客户被限制购买 */
  isBlockCustomer?: number
  stock?: number
  availableVouchers?: number
  /** 低售后率活动标记 */
  isLowAfterSalesRate?: number
  isParticipateRules?: number
  lowAfterSalesRateOrderNum?: number
  specs?: OldProductSpec[]
  /** 详情专属：轮播图（gallery 为字符串数组） */
  gallery?: string[]
  /** 详情专属：月销 / 销量 */
  saleNumbers?: number
  description?: string
  /** 详情专属：商品详情 id（findOne 返回的 id，用于评价/详情接口） */
  id?: number
  /** 详情专属：所属店铺 id（findOne 返回，用于进店/店铺信息接口） */
  store?: number
  /** 商品状态：1 上架 */
  status?: number
  /** 秒杀日期 yyyy-MM-dd 与开始时刻 HH:mm（有值时详情页展示倒计时条） */
  date?: string
  time?: string
  /** 详情专属：是否已收藏 */
  isFavor?: boolean
  /** 详情专属：商品简称，非空时在名称下方以括号展示 */
  sbgetProductName?: string
  /** 经常买：该客户购买该商品的次数（常买卡「买过N次」） */
  purchaseCount?: number
  /** 经常买：店铺简称（常买卡副标题） */
  nickName?: string
  /** 可售状态：0 表示已失效（常买列表按失效样式展示） */
  productStatus?: number
  /** 店铺营业状态：0 正常营业（购物车失效判定） */
  storeStatus?: number
  /** 1 表示商品已停售（购物车失效判定） */
  isSaleStopped?: number
  /** 商品所在站点（购物车刷新后与登录站点比对，不符则移除） */
  siteId?: number
  /** 秒杀状态：1 即将开始 / 2 进行中 / 3 已结束 */
  seckillStatus?: number
  /** 购物车刷新（findOneBase）平铺规格字段：规格 id */
  specId?: number
  /** 平铺规格单价（接口可能返回数字或数字串，使用方需 Number() 归一） */
  price?: number
  levelType?: number
  level1Unit?: string
  level2Unit?: string
  level2Value?: number
  level3Unit?: string
  level3Value?: number
  /** 购物车刷新平铺返回的尝鲜价客户标记 */
  isSalesPromotionCustomer?: number
  /** 购物车刷新平铺返回的商品 id（区别于 entityId） */
  productId?: number
}

/** 商品分页壳，对应 findPageList / getOftenBuyProduct 的 data */
export class OldProductPage {
  total?: number
  pn?: number
  ps?: number
  items?: OldProduct[]
}

/** 购物车刷新结果，对应 /product/findOneBase 的 data */
export class OldCartRefreshData {
  /** 仍在售的商品（平铺规格字段），用最新价格 / 库存 / 状态回填本地购物车 */
  items?: OldProduct[]
  /** 已失效的规格 id，逗号分隔 */
  deleteSpecIds?: string
}

/** 全部菜品一级分类，对应 /product/findCategoryList */
export class OldCategoryItem {
  categoryId?: number
  categoryName?: string
  imageUrl?: string
  level?: number
  sort?: number
  children?: OldCategoryItem[]
}

/** 经常买左侧一级分类，对应 /product/getOftenBuyMenuCategory1 */
export class OldOftenBuyCategory {
  id?: number
  /** 一级分类主键，接口回传字段名 category1 */
  category1?: number
  entityId?: number
  name?: string
  categoryName?: string
}

/** 经常买顶部三级分类 chip，对应 /product/getOftenBuyMenuCategory3 */
export class OldOftenBuyChip {
  id?: number
  category3?: number
  entityId?: number
  name?: string
  categoryName?: string
}

/** 商品详情评价项，对应 /order/evaluation/pPageList 的 items */
export class OldEvaluate {
  entityId?: number
  customerId?: number
  customerName?: string
  customerLogo?: string
  createTime?: string
  creditContent?: string
  totalPj?: number
  /** 1 虚拟评价：展示真实用户 */
  isVirtual?: number
}

/** 评价分页壳 */
export class OldEvaluatePage {
  total?: number
  totalPj?: number
  items?: OldEvaluate[]
}

/** 商品可用券，对应 /coupons/findAvailableVoucher */
export class OldVoucher {
  entityId?: number
  /** 1 品类券 / 其他 商品券 */
  type?: number
  purchase_amount?: number
  amount?: number
  voucherName?: string
}

/** 商品详情图文段，对应 /product/findProductDetail/{id} */
export class OldDetailContent {
  /** 1 图片（description 为 url）/ 2 文字 */
  type?: number
  description?: string
  sort?: number
}

/** 店铺详情，对应 /store/findOne/{id} */
export class OldStoreDetail {
  entityId?: number
  id?: number
  name?: string
  logoImageUrl?: string
  favoriteCount?: number
  storeScore?: number
  /** 1 综合 / 2 专营 */
  storeType?: number
  invoiceEligibility?: number
  licenceDocurl?: string
  foodQualiynoImageUrl?: string
  idcardImageUrl?: string
  isFavor?: boolean
  storeStation?: number
  /** 1 表示该客户被限制在该店铺购买 */
  isBlockCustomer?: number
}

/** 店铺商品分类，对应 /product/findStoreCategoryList */
export class OldStoreCategory {
  categoryId?: number
  categoryName?: string
  children?: OldStoreCategory[]
}
