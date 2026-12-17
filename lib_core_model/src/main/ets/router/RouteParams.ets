/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: RouteParams
 * Author: Victor
 * Date: 2026/11/27 11:27
 * Description: Navigation 具名路由（NavPathStack）跳转时携带的参数模型。
 *              与 RouteContracts 同目录：路由名 + 参数类型统一在 lib_core_model
 *              声明，业务模块只引用不定义，避免契约分散。
 * -----------------------------------------------------------------
 */
import { PhoneModifyType } from '../model/bean/PhoneModifyType'
import { DramaItemInfo } from '../model/bean/DramaItemInfo'

/** WebPage（lib_common）路由参数 */
export class WebPageParams {
  title: string | Resource = ''
  url: string | Resource = ''
}

/** PosterPage（lib_common）路由参数 */
export class PosterPageParams {
  data: Array<string> = []
  pageIndex: number = 0
}

/** SmsVerifyPage（module_login）路由参数 */
export class SmsVerifyPageParams {
  phone: string = ''
  modifyType?: PhoneModifyType
}

/** OldProductDetailPage（module_old）路由参数 */
export class OldProductDetailParams {
  productId: string = ''
}

/** OldStorePage（module_old）路由参数 */
export class OldStorePageParams {
  storeId: string = ''
}

/** PlayPage（module_home）路由参数 */
export class PlayPageParams {
  /** 待播放的剧集列表 */
  data: DramaItemInfo[] = []
  /** 当前播放位置 */
  position: number = 0
  /** 当前播放进度（秒） */
  playPosition: number = 0
}