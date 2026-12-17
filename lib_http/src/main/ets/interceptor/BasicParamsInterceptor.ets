/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: BasicParamsInterceptor
 * Author: Victor
 * Date: 2026/11/27 14:00
 * Description: 基础参数拦截器，
 *              统一给所有请求补 Content-Type、客户端版本号、全局请求头与登录 token，
 *              业务层不再各自拼 header
 * -----------------------------------------------------------------
 */
import { HashMap } from '@kit.ArkTS'
import { ContentType } from '../core/ContentType'
import HttpConfig from '../HttpConfig'
import HttpLogger from '../utils/HttpLogger'

class BasicParamsInterceptor {
  private readonly TAG: string = 'BasicParamsInterceptor'

  readonly HEADER_CONTENT_TYPE: string = 'Content-Type'
  readonly HEADER_VERSION_CODE: string = 'VersionCode'
  readonly HEADER_TOKEN_KEY: string = 'ydj-token-front'
  readonly HEADER_DEVICE_UDID_KEY: string = 'DeviceUDid'
  readonly HEADER_DEVICE_NAME_KEY: string = 'DeviceName'
  readonly HEADER_CLIENT_SYS_KEY: string = 'client_sys'
  readonly HEADER_APP_TYPE_KEY: string = 'app_type'
  readonly VERSION_CODE: string = 'HARMONEY_1.0.0'

  /**
   * 基础头：内容类型 + 客户端版本号，普通请求与上传共用
   * @param isFormBody 是否为 x-www-form-urlencoded 表单请求
   */
  buildBase(isFormBody: boolean): HashMap<string, string> {
    const headerMap = new HashMap<string, string>()
    headerMap.set(this.HEADER_CONTENT_TYPE, isFormBody ? ContentType.FORM_URL_ENCODED : ContentType.JSON)
    headerMap.set(this.HEADER_VERSION_CODE, this.VERSION_CODE)
    return headerMap
  }

  /**
   * 完整请求头：基础头 + 全局请求头 + 登录 token
   * token 需异步读取本地登录信息，调用方必须 await
   * @param isFormBody        是否为 x-www-form-urlencoded 表单请求
   * @param useDefaultHeaders 是否注入默认请求头，false 时仅携带 Content-Type
   */
  async build(isFormBody: boolean, useDefaultHeaders: boolean = true): Promise<HashMap<string, string>> {
    const headerMap = new HashMap<string, string>()
    headerMap.set(this.HEADER_CONTENT_TYPE, isFormBody ? ContentType.FORM_URL_ENCODED : ContentType.JSON)
    if (!useDefaultHeaders) {
      return headerMap
    }
    headerMap.set(this.HEADER_VERSION_CODE, this.VERSION_CODE)
    // 全局头不覆盖基础头，避免调用方把 Content-Type 改错
    HttpConfig.getGlobalHeaders().forEach((value: string, key: string) => {
      if (!headerMap.hasKey(key)) {
        headerMap.set(key, value)
      }
    })
    try {
      const token: string = await HttpConfig.getToken()
      if (token) {
        headerMap.set(this.HEADER_TOKEN_KEY, token)
      }
    } catch (error) {
      HttpLogger.error(this.TAG, `build-token-error = ${error}`)
    }
    return headerMap
  }
}

export default new BasicParamsInterceptor()