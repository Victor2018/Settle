/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: Request
 * Author: Victor
 * Date: 2024/05/13 18:04
 * Description: 请求参数组装：url 查询串、body、表单体、请求头与 HttpRequestOptions。
 *              域名、token 等业务信息由 HttpConfig 注入，本类不感知任何业务模块
 * -----------------------------------------------------------------
 */
import { http } from '@kit.NetworkKit'
import { HashMap } from '@kit.ArkTS'
import HttpConfig from '../HttpConfig'
import BasicParamsInterceptor from '../interceptor/BasicParamsInterceptor'
import JsonUtils from '../utils/JsonUtils'
import HttpLogger from '../utils/HttpLogger'

export default class Request {
  private TAG: string = 'Request'
  isOldSystem: boolean = false
  /** 自定义请求域名：非空时优先于 HttpConfig 注入的默认域名；url 为绝对地址时忽略 */
  baseUrl: string = ''
  /** 是否注入默认请求头（版本号 / 全局头 / token）：false 时仅携带 Content-Type */
  useDefaultHeaders: boolean = true
  url: string = ''
  query: string = ''
  method: http.RequestMethod = http.RequestMethod.GET
  header: HashMap<string, string> = new HashMap<string, string>()
  body: HashMap<string, string | number> | null | object = null

  // 是否为 x-www-form-urlencoded 表单体（对应 Retrofit @FormUrlEncoded + @Field）
  isFormBody: boolean = false
  // 表单体字符串，形如 site=1&flag=2
  formBodyStr: string = ''

  /**
   * 组装请求头
   * 基础头依赖异步读取的登录信息（token），必须在发起请求前 await 调用，
   * 否则异步回填尚未完成，请求会丢掉 token
   */
  async prepareHeader(): Promise<void> {
    try {
      const headerMap = await BasicParamsInterceptor.build(this.isFormBody, this.useDefaultHeaders)
      headerMap.forEach((value: string, key: string) => {
        this.header.set(key, value)
      })
      // 老系统会话靠 Cookie 维持（登录响应 Set-Cookie 下发），新系统走 token 头
      if (this.isOldSystem) {
        const cookie: string = await HttpConfig.getOldCookie()
        if (cookie.length > 0) {
          this.header.set('Cookie', cookie)
        }
      }
    } catch (error) {
      HttpLogger.error(this.TAG, `prepareHeader-error = ${error}`)
    }
  }

  addHeader(keys: string[], values: string[]): void {
    try {
      for (let i = 0; i <= keys.length - 1; i++) {
        let key = keys[i]
        let value = values[i]
        this.header.set(key, value)
      }
    } catch (error) {
      HttpLogger.error(this.TAG, `addHeader-error = ${error}`)
    }
  }

  /**
   * get 请求参数拼接
   * @param keys
   * @param values
   */
  setQueryParams(keys: string[], values: string[]): void {
    let queryUrl: string = '?'
    for (let i = 0; i <= keys.length - 1; i++) {
      let key = keys[i]
      let value = values[i]
      if (key != null && value != null) {
        if (i === keys.length - 1) {
          queryUrl += `${key}=${value}`
        } else {
          queryUrl += `${key}=${value}&`
        }
      }
    }
    this.query += queryUrl
  }

  setPathParams(values: string[]): void {
    let queryUrl: string = ''
    for (let i = 0; i <= values.length - 1; i++) {
      let value = values[i]

      if (value != null) {
        if (i === values.length - 1) {
          queryUrl += `${value}`
        } else {
          queryUrl += `${value}/`
        }
      }
    }
    this.query += queryUrl
  }

  /**
   * post 请求 body 参数设置
   * @param keys
   * @param values
   */
  setBodyParams(keys: string[], values: string[]): void {
    let result = new HashMap<string, string>()
    try {
      for (let i = 0; i <= keys.length - 1; i++) {
        let key = keys[i]
        let value = values[i]
        if (key != null && value != null) {
          result.set(key, value)
        }
      }
    } catch (error) {
      HttpLogger.error(this.TAG, `setBodyParams-error = ${error}`)
    }

    this.body = result
  }

  /**
   * 对应 Retrofit @FormUrlEncoded + @Field：参数以表单方式放入请求体
   */
  setFormBodyParams(keys: string[], values: string[]): void {
    let parts: string[] = []
    for (let i = 0; i <= keys.length - 1; i++) {
      let key = keys[i]
      let value = values[i]
      if (key != null && value != null) {
        parts.push(`${key}=${encodeURIComponent(value)}`)
      }
    }
    this.isFormBody = true
    this.formBodyStr = parts.join('&')
    this.body = null
  }

  setFormBody(params: HashMap<string, string>): void {
    try {
      let keys = params.keys()
      let values = params.values()
      this.setFormBodyParams(Array.from(keys), Array.from(values))
    } catch (error) {
      HttpLogger.error(this.TAG, `setFormBody-error = ${error}`)
    }
  }

  /**
   * post 请求 body 参数设置
   * @param extraData 请求体对象，以 JSON 方式提交
   */
  setBody(extraData: HashMap<string, string | number> | object): void {
    this.body = extraData
  }

  getRequestUrl(): string {
    // 绝对地址不再拼域名，也不做二次编码
    const isAbsolute: boolean = this.url.startsWith('http://') || this.url.startsWith('https://')
    let baseUrl: string = this.url
    if (!isAbsolute) {
      const domain: string = this.baseUrl.length > 0
        ? this.baseUrl
        : HttpConfig.getBaseUrl(this.isOldSystem)
      baseUrl = `${domain}${this.url}`
    }
    if (this.query) {
      // 老系统部分接口路径自带查询串（如 findActivityProductShow?pageable=1），此时参数用 & 拼接
      const separator: string = baseUrl.includes('?') ? '&' : '?'
      const fullUrl: string = `${baseUrl}${separator}${this.query.substring(1)}`
      return isAbsolute ? fullUrl : encodeURI(fullUrl)
    }
    return isAbsolute ? baseUrl : encodeURI(baseUrl)
  }

  buildOptions(): http.HttpRequestOptions {
    let options: http.HttpRequestOptions = {
      readTimeout: HttpConfig.TIME_OUT,
      connectTimeout: HttpConfig.TIME_OUT,
      method: this.method,
      header: JsonUtils.mapToRecord(this.header),
      expectDataType: http.HttpDataType.STRING
    }
    // 空表单（如经常买一级分类）不设置 extraData：http 模块对空字符串 body 直接抛 401 参数错误
    if (this.isFormBody) {
      if (this.formBodyStr.length > 0) {
        options.extraData = this.formBodyStr
      }
    } else if (this.body !== null) {
      options.extraData = JsonUtils.toJSONString(this.body)
    }
    return options
  }
}