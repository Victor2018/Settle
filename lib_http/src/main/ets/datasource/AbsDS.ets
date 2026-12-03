/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AbsDS
 * Author: Victor
 * Date: 2026/11/26 14:00
 * Description: DataSource 基类，只做两件事：
 *              1. 提供 dispatch，把 Service 返回的 BaseRes 收敛为业务 Promise（成功 resolve，失败 reject ApiError）
 *              2. 统一会话失效处理（401 登录失效、409 被踢下线）
 *              归属于 lib_http：分流所依赖的 BaseRes / ApiError / SessionManager 全在网络层内，
 *              业务侧各 DS 继承它即可，无需重复写 Promise 样板
 *
 * 数据层分层约定（自上而下，禁止跨层反向依赖）：
 *   页面 Page      只做渲染与事件转发，不组装请求
 *   VM             业务流程、参数校验、结果落地；只依赖 DS，不出现 Request / http / HttpCore / Service
 *   DS             接口调用 + 响应分流（本类提供基类），对外返回业务数据 Promise<T>
 *   Service        接口声明，路径取自 api/ 常量、参数在此组装；返回 BaseRes<T>
 *   ApiClient      应用级 API 客户端（lib_core_model/service/ApiClient），统一持有并分发各 Service
 *   HttpClient     lib_http 请求入口（lib_http/HttpClient），唯一 new Request 的位置
 *   HttpCore       lib_http 传输与报文反解（lib_http/core/HttpCore + HttpResponseParser）
 * -----------------------------------------------------------------
 */
import { BaseRes } from '../model/BaseRes'
import { ApiError } from '../model/ApiError'
import SessionManager from '../SessionManager'
import HttpResponseParser from '../core/HttpResponseParser'
import HttpLogger from '../utils/HttpLogger'

abstract class AbsDS {
  readonly TAG: string = 'AbsDS'

  /**
   * 统一请求出口：子类只声明调哪个接口（ApiClient.xxx().yyy()），Promise 样板与失败分流由基类收口
   * @param pending Service 返回的原始响应
   */
  protected dispatch<T>(pending: Promise<BaseRes<T>>): Promise<T> {
    return new Promise<T>((resolve: Function, reject: Function) => {
      pending.then((response: BaseRes<T>) => {
        this.handleResponse(response, resolve, reject)
      }).catch((error: Object) => {
        this.handleError(error, reject)
      })
    })
  }

  /**
   * 统一处理接口响应，所有子类 DS 的请求都走这里，避免各自重复判断
   * 报文反解、状态码归一化由 HttpResponseParser 统一完成，这里只负责成功/失败分流
   * @param response HttpCore 返回的响应体
   * @param resolve  Promise 的 resolve
   * @param reject   Promise 的 reject
   */
  protected handleResponse<T>(response: BaseRes<T>, resolve: Function, reject: Function): void {
    HttpLogger.error(this.TAG, `handleResponse-response.code = ${response.code}`)
    switch (response.code) {
      case HttpResponseParser.CODE_SUCCESS:
        HttpLogger.error(this.TAG, 'handleResponse-CODE_SUCCESS')
        resolve(response.data)
        break
      case HttpResponseParser.CODE_TOKEN_EXPIRED:
        HttpLogger.error(this.TAG, 'handleResponse-CODE_TOKEN_EXPIRED')
        reject(new ApiError(response.code ?? '', response.message ?? ''))
        SessionManager.handleLoginExpired()
        break
      case HttpResponseParser.CODE_KICKED_OFF:
        HttpLogger.error(this.TAG, 'handleResponse-CODE_KICKED_OFF')
        reject(new ApiError(response.code ?? '', response.message ?? ''))
        SessionManager.handleKickedOff()
        break
      default:
        HttpLogger.error(this.TAG, `handleResponse-other error = ${response.message}`)
        reject(new ApiError(response.code ?? '', response.message ?? ''))
    }
  }

  /**
   * 统一处理请求本身的异常（网络不可用、超时等），catch 里拿不到 Response，
   * 所以单独走这里，错误文案与业务失败保持一致
   * @param error  请求异常
   * @param reject Promise 的 reject
   */
  protected handleError(error: Object, reject: Function): void {
    HttpLogger.error(this.TAG, `request failed: ${JSON.stringify(error)}`)
    reject(new ApiError(String(HttpResponseParser.CODE_NETWORK_ERROR), HttpResponseParser.DEFAULT_ERROR_MSG))
  }
}

export default AbsDS