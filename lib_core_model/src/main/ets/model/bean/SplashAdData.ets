/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SplashAdData
 * Author: Victor
 * Date: 2024/05/14 17:32
 * Description: 
 * -----------------------------------------------------------------
 */
import { SplashAdInfo } from './SplashAdInfo'

export class SplashAdData {
  list?: Array<SplashAdInfo>//广告集合
  pn?: number//创建时间戳
  ps?: string//创建时间
  total?: number//现有广告数量
}