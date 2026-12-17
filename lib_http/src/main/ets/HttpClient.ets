/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: HttpClient
 * Author: Victor
 * Date: 2026/11/27 14:00
 * Description: 网络请求唯一入口
 *              1. init()：注入宿主能力（域名 / token / UA / 会话失效），Ability.onCreate 调一次
 *              2. addHeader / removeHeader：全局请求头，对所有请求生效
 *              3. get / post：新系统接口，JSON 提交
 *              4. oldGet：老系统 GET 接口，自动切老系统域名、补 UA、拼查询参数
 *              5. oldForm：老系统表单接口，自动切老系统域名、补 UA、x-www-form-urlencoded
 *              6. getByDomain：指定域名 GET 请求，可控制是否注入默认请求头
 *              7. upload：图片上传
 *              本类是唯一允许 new Request 的位置，Service 只调它，不直接接触 Request 与 HttpCore
 * -----------------------------------------------------------------
 */
import http from '@ohos.net.http'
import { HashMap } from '@kit.ArkTS'
import Request from './core/Request'
import HttpCore from './core/HttpCore'
import HttpConfig, { HttpProvider } from './HttpConfig'
import UploadImgRequest from './core/UploadImgRequest'
import { BaseRes } from './model/BaseRes'
import { UploadUrlInfo } from './core/UploadUrlInfo'

class HttpClient {
  /**
   * 注入宿主能力，必须在发起首个请求前调用
   * @param provider 宿主实现（域名、token、老系统 UA、会话失效处理）
   */
  init(provider: HttpProvider): void {
    HttpConfig.init(provider)
  }

  /**
   * 追加全局请求头，对所有请求生效
   * @param key   头名称
   * @param value 头内容
   */
  addHeader(key: string, value: string): void {
    HttpConfig.addHeader(key, value)
  }

  removeHeader(key: string): void {
    HttpConfig.removeHeader(key)
  }

  /**
   * GET 请求
   * @param url    接口路径，取自 api/ 下的常量类
   * @param params 查询参数，拼接到 url 查询串
   */
  get<T>(url: string, params?: HashMap<string, string>): Promise<BaseRes<T>> {
    const request = new Request()
    request.url = url
    request.method = http.RequestMethod.GET
    if (params) {
      request.setQueryParams(Array.from(params.keys()), Array.from(params.values()))
    }
    return HttpCore.send<T>(request)
  }

  /**
   * POST 请求
   * @param url  接口路径，取自 api/ 下的常量类
   * @param body 请求体，以 JSON 方式提交
   */
  post<T>(url: string, body?: Object): Promise<BaseRes<T>> {
    const request = new Request()
    request.url = url
    request.method = http.RequestMethod.POST
    if (body) {
      request.setBody(body)
    }
    return HttpCore.send<T>(request)
  }

  /**
   * 老系统 GET 请求的唯一入口：老系统首页轮播、分类、活动等接口只接受 GET（POST 返回 404），
   * 域名与 UA 规则同 oldForm
   * @param url           接口路径，取自 api/OldSysApi
   * @param params        查询参数
   * @param withUserAgent 老系统部分接口校验 UA，按接口传入
   */
  oldGet<T>(url: string, params?: HashMap<string, string>, withUserAgent: boolean = true): Promise<BaseRes<T>> {
    const request = new Request()
    request.isOldSystem = true
    request.url = url
    request.method = http.RequestMethod.GET
    if (withUserAgent) {
      request.addHeader(['user-agent'], [HttpConfig.getUserAgent()])
    }
    if (params) {
      request.setQueryParams(Array.from(params.keys()), Array.from(params.values()))
    }
    return HttpCore.send<T>(request)
  }

  /**
   * 老系统表单请求的唯一入口：自动切换老系统域名、按需补 user-agent、以 x-www-form-urlencoded 提交
   * @param url           接口路径，取自 api/OldSysApi
   * @param params        表单参数
   * @param withUserAgent 老系统部分接口校验 UA，广告接口不需要，按接口传入
   */
  oldForm<T>(url: string, params: HashMap<string, string>, withUserAgent: boolean = true): Promise<BaseRes<T>> {
    const request = new Request()
    request.isOldSystem = true
    request.url = url
    request.method = http.RequestMethod.POST
    if (withUserAgent) {
      request.addHeader(['user-agent'], [HttpConfig.getUserAgent()])
    }
    request.setFormBody(params)
    return HttpCore.send<T>(request)
  }

  /**
   * 指定域名 GET 请求：域名由调用方传入，url 支持接口路径或接口返回的完整绝对地址
   * @param domain            接口域名，url 为绝对地址时可传空串
   * @param url               接口路径，取自 api/ 下的常量类
   * @param params            查询参数，拼接到 url 查询串
   * @param useDefaultHeaders 是否注入版本号 / 全局头 / token，默认 false 仅携带 Content-Type
   */
  getByDomain<T>(domain: string, url: string, params?: HashMap<string, string>,
    useDefaultHeaders: boolean = false): Promise<BaseRes<T>> {
    const request = new Request()
    request.baseUrl = domain
    request.useDefaultHeaders = useDefaultHeaders
    request.url = url
    request.method = http.RequestMethod.GET
    if (params) {
      request.setQueryParams(Array.from(params.keys()), Array.from(params.values()))
    }
    return HttpCore.send<T>(request)
  }

  /**
   * 图片上传
   * @param context       页面或 Ability 上下文，用于取缓存目录
   * @param uploadRequest 上传请求，调用方先塞 url 与 uploadPaths
   * @returns 失败时也 resolve 失败 BaseRes（不 reject），调用方只按 code 处理
   */
  upload(context: Context, uploadRequest: UploadImgRequest): Promise<BaseRes<UploadUrlInfo>> {
    return HttpCore.upload(context, uploadRequest)
  }
}

export default new HttpClient()