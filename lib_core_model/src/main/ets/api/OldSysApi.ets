/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: OldSysApi
 * Author: Victor
 * Date: 2023/3/1 16:36
 * Description: 
 * -----------------------------------------------------------------
 */

export class OldSysApi {
  static readonly AD = 'specialMerchants/findAllAds'
  static readonly SEND_SMS = 'common/sendSms'
  static readonly LOGIN = 'customer/login'

  // 首页与活动（老系统首页 HFYFHomeVC 对应的接口，均为 GET，findIcon 除外）
  static readonly HOME_ACTIVITY_LIST = 'specialActivities/findAll'
  static readonly HOME_CATEGORY_LIST = 'product/findHomePageCategoryList'
  static readonly HOME_ICON_LIST = 'specialMerchants/findIcon'
  static readonly ACTIVITY_PRODUCT_SHOW = 'specialActivitiesProducts/findActivityProductShow?pageable=1'
  static readonly SPECIAL_PRODUCT_MENU = 'product/listSpecialProductMenu/'
  static readonly SPECIAL_PRODUCT_SEARCH = 'product/listSpecialProductSearch'

  // 全部菜品 / 经常买 / 商品详情 / 店铺（对应 iOS OptVegetablesViewController、HFBuyOftenCtrl、ZGoodsDetailVC、HFStoreDetailCtrl）
  static readonly CATEGORY_LIST = 'product/findCategoryList'
  static readonly PRODUCT_SEARCH_PAGE = 'product/search/findPageList'
  static readonly OFTEN_BUY_CATEGORY1 = 'product/getOftenBuyMenuCategory1'
  static readonly OFTEN_BUY_CATEGORY3 = 'product/getOftenBuyMenuCategory3'
  static readonly OFTEN_BUY_PRODUCT = 'product/getOftenBuyProduct'
  static readonly PRODUCT_FIND_ONE = 'product/findOne/'
  /** 购物车刷新：GET product/findOneBase?specIds=&customerId=&date=&site= */
  static readonly PRODUCT_FIND_ONE_BASE = 'product/findOneBase'
  static readonly PRODUCT_DETAIL = 'product/findProductDetail/'
  static readonly PRODUCT_EVALUATION = 'order/evaluation/pPageList'
  static readonly PRODUCT_VOUCHER = 'coupons/findAvailableVoucher'
  static readonly STORE_FIND_ONE = 'store/findOne/'
  /** 店铺商品列表：store/{storeId}/products */
  static readonly STORE_PRODUCTS = 'store/'
  static readonly STORE_CATEGORY_LIST = 'product/findStoreCategoryList'
  /** 店铺关注 / 取消关注（GET，type=1 表示店铺） */
  static readonly FAVORITE_ADD = 'favorite/addFavorite'
  static readonly FAVORITE_DEL = 'favorite/delFavorite'
}
