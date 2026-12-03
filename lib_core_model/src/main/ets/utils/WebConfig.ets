/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WebConfig
 * Author: Victor
 * Date: 2024/05/13 18:33
 * Description: 
 * -----------------------------------------------------------------
 */
import BuildProfile from 'BuildProfile'

export class WebConfig {
  static readonly DEV_BASE_URL = 'http://dev-gateway.51taodj.com/' //app开发环境
  static readonly TEST_BASE_URL = 'http://test01-k8s-gateway.51taodj.com/' //app测试环境
  static readonly BETA_BASE_URL = 'https://uat-k8s-gateway.51taodj.com/' //app beta环境
  static readonly ONLINE_BASE_URL = 'https://prod-gateway.51taodj.com/' //app线上环境

  static readonly OLD_DEV_BASE_URL = 'http://121.196.211.101:8001/' //app开发环境
  static readonly OLD_TEST_BASE_URL = 'http://121.196.211.101:8001/' //app测试环境
  static readonly OLD_BETA_BASE_URL = 'http://47.97.250.138:8001/' //app beta环境
  static readonly OLD_ONLINE_BASE_URL = 'http://www.51taodj.com:3001/' //app线上环境

  static readonly H5_DEV_BASE_URL = 'https://m-dev.taodaji.com.cn/' //app 内使用的 h5 开发环境
  static readonly H5_TEST_BASE_URL = 'https://m-test.taodaji.com.cn/' //app 内使用的 h5 测试环境
  static readonly H5_BETA_BASE_URL = 'https://m-uat.taodaji.com.cn/' //app 内使用的 h5 beta环境
  static readonly H5_ONLINE_BASE_URL = 'https://m.taodaji.com.cn/' //app 内使用的 h5 线上环境

  static readonly MODEL_DEV = 0
  static readonly MODEL_TEST = 1
  static readonly MODEL_BETA = 2
  static readonly MODEL_ONLINE = 3

  // 当前构建渠道，由工程级 build-profile.json5 中 products 的 buildProfileFields 注入
  // 切换渠道只需选择对应 product（dev / test / beta / online），无需修改代码
  static readonly BUILD_MODEL: number = BuildProfile.BUILD_MODEL_CODE
  static readonly BUILD_MODEL_NAME: string = BuildProfile.BUILD_MODEL

  static readonly PAGE_SIZE: number = 20

  getBaseUrl(isOldSystem: boolean = false): string {
    switch(WebConfig.BUILD_MODEL) {
      case WebConfig.MODEL_TEST: {
        return isOldSystem ? WebConfig.OLD_TEST_BASE_URL : WebConfig.TEST_BASE_URL
      }
      case WebConfig.MODEL_BETA: {
        return isOldSystem ? WebConfig.OLD_BETA_BASE_URL : WebConfig.BETA_BASE_URL
      }
      case WebConfig.MODEL_ONLINE: {
        return isOldSystem ? WebConfig.OLD_ONLINE_BASE_URL : WebConfig.ONLINE_BASE_URL
      }
      case WebConfig.MODEL_DEV:
      default: {
        return isOldSystem ? WebConfig.OLD_DEV_BASE_URL : WebConfig.DEV_BASE_URL
      }
    }
  }

  getH5BaseUrl(): string {
    switch(WebConfig.BUILD_MODEL) {
      case WebConfig.MODEL_TEST: {
        return WebConfig.H5_TEST_BASE_URL
      }
      case WebConfig.MODEL_BETA: {
        return WebConfig.H5_BETA_BASE_URL
      }
      case WebConfig.MODEL_ONLINE: {
        return WebConfig.H5_ONLINE_BASE_URL
      }
      case WebConfig.MODEL_DEV:
      default: {
        return WebConfig.H5_DEV_BASE_URL
      }
    }
  }

  getTopicUrl(skipText?: string): String {
    let topicUrl = `${this.getH5BaseUrl()}pageGenerator/${skipText}?deviceFrom=1`
    return topicUrl
  }
}

export default new WebConfig()