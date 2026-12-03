/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OldHomeData
 * Author: Victor
 * Date: 2026/12/01 10:00
 * Description: 老系统首页与活动接口的数据模型（对应 iOS HFYFHomeVC 及其单元格）。
 *              接口字段为下划线命名，属性名保持一致，JsonUtils 反解时直接映射；
 *              页面只读这些字段，不做二次转换。
 * -----------------------------------------------------------------
 */

/** 首页轮播项，对应 /specialActivities/findAll 的 items */
export class OldHomeBanner {
  entity_id?: number
  name?: string
  /** 原图 */
  image?: string
  /** 新版图，iOS 取该字段展示 */
  new_image?: string
  inner_image?: string
  /** 0 充值 1 商品 2 店铺 3 活动页 4 H5 */
  type?: number
  storeId?: number
  productId?: number
  url?: string
  sort?: number
  url_type?: number
  url_id?: number
}

/** 轮播分页壳 */
export class OldHomeBannerPage {
  total?: number
  items?: OldHomeBanner[]
}

/** 金刚区一级分类，对应 /product/findHomePageCategoryList */
export class OldHomeCategory {
  categoryId?: number
  name?: string
  imageUrl?: string
  level?: number
  typeId?: number
}

/** 金刚区功能位，对应 /specialMerchants/findIcon（食堂菜等，本地服务不进金刚区） */
export class OldHomeIconEntry {
  createdAt?: string
  entityId?: number
  imageUrl?: string
  /** type=1 商品 id / type=2 店铺 id / type=4 H5 地址 / type=5 兑吧接口地址 */
  info?: string
  order?: number
  title?: string
  type?: number
  websiteId?: number
}

/** 金刚区功能位分页壳 */
export class OldHomeIconPage {
  items?: OldHomeIconEntry[]
  total?: number
}

/** 商品规格 */
export class OldHomeProductSpec {
  specId?: number
  productId?: number
  price?: number
  originalPrice?: number
  avgPrice?: number
  avgUnit?: string
  level1Unit?: string
  level2Unit?: string
  level2Value?: number
  level3Unit?: string
  level3Value?: number
  levelType?: number
  stock?: number
}

/**
 * 活动商品，爆品 / 秒杀 / 清仓共用。
 * 秒杀商品带 date/time（开始时间）与 seckillPrice；清仓商品带 clearancePrice 与 preShow（0 价格隐藏）
 */
export class OldHomeProduct {
  entityId?: number
  name?: string
  image?: string
  /** 专区商品列表使用的展图字段（iOS 右列取该图） */
  customerExhibitionImage?: string
  price?: number
  minPrice?: number
  maxPrice?: number
  originalPrice?: number
  originPrice?: number
  seckillPrice?: number
  clearancePrice?: number
  preShow?: number
  stock?: number
  allowPurchase?: number
  alreadyPurchase?: number
  date?: string
  time?: string
  unit?: string
  specs?: OldHomeProductSpec[]
}

/** 商品分页壳 */
export class OldHomeProductPage {
  total?: number
  items?: OldHomeProduct[]
}

/** 秒杀场次（取第一个的 date/time 作为倒计时基准） */
export class OldHomeSeckillTime {
  date?: string
  time?: string
}

/** 清仓日期信息，clearanceTime 为整场开始时间，开始前显示 N点场倒计时 */
export class OldHomeClearanceDate {
  clearanceDate?: string
  clearanceTime?: string
}

/** 活动块的 item 节点 */
export class OldHomeActivityItem {
  total?: number
  /** 爆品商品 */
  items?: OldHomeProduct[]
  /** 秒杀商品 */
  seckillProds?: OldHomeProductPage
  /** 清仓商品 */
  clearanceProds?: OldHomeProductPage
  dateTimes?: OldHomeSeckillTime[]
  clearanceDateMap?: OldHomeClearanceDate
}

/** 活动块，type：1 爆品 2 秒杀 3 清仓 */
export class OldHomeActivityBlock {
  name?: string
  type?: number
  item?: OldHomeActivityItem
}

/** 大集优选左侧专区 tab，对应 /product/listSpecialProductMenu/{site}，JSON 主键为 id */
export class OldHomeZoneMenu {
  id?: number
  sort?: number
  special_name?: string
  special_describe?: string
  specialZoneId?: number
  website_id?: number
}

/** 大集优选右侧商品分组，对应 /product/listSpecialProductSearch */
export class OldHomeZoneProduct {
  categoryId?: number
  catalogCategoryName?: string
  specialProducts?: OldHomeProduct[]
  isSelect?: boolean
}
