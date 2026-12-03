/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: HttpResponseParser
 * Author: Victor
 * Date: 2026/11/20 10:56
 * Description: http 响应数据业务解析模块，报文反解的唯一归属
 * -----------------------------------------------------------------
 */
import { http } from '@kit.NetworkKit'
import { BaseRes } from '../model/BaseRes'
import JsonUtils from '../utils/JsonUtils'

class HttpResponseParser {
  public readonly TAG: string = 'BizParseUtil'
  public readonly CODE_SUCCESS: string = '0'
  public readonly CODE_NETWORK_ERROR: string = 'network error'
  public readonly CODE_TOKEN_EXPIRED: string = '401'//签名验签失败,请重新登录
  public readonly CODE_KICKED_OFF: string = '409'//其他设备登录，您已被踢下线
  public readonly DEFAULT_ERROR_CODE: string = '-1'
  public readonly DEFAULT_ERROR_MSG: string = '服务器开小差了,请稍后重试!'

  /**
   * 把 HttpCore 拿到的原始响应反解为 BaseRes 实例，所有与业务状态码相关的处理都收在这里
   * @param data        原生 HttpResponse（含 HTTP 状态码与报文）
   * @param isOldSystem 是否老系统接口（老系统成功/失败字段为 err、msg）
   */
  public parseResponse<T>(data: http.HttpResponse, isOldSystem: boolean): BaseRes<T> {
    const response = new BaseRes<T>()
    if (data.responseCode !== http.ResponseCode.OK) {
      response.code = `${data.responseCode}`
      response.message = this.DEFAULT_ERROR_MSG
      return response
    }

    // 报文反解统一走 JsonUtils；空串是解析失败的约定值，这里抛异常，
    // 由 HttpCore 统一转成失败响应，上层不用各自校验报文合法性
    const raw: BaseRes<T> | '' = JsonUtils.parseObject<BaseRes<T>>(data.result.toString())
    if (raw === '') {
      throw new Error('parseResponse failed: body is not a JSON object')
    }
    response.tid = raw.tid
    response.data = raw.data
    response.success = raw.success
    response.code = raw.code ?? `${raw.err}` ?? this.DEFAULT_ERROR_CODE
    response.message = raw.message ?? raw.msg ?? this.DEFAULT_ERROR_MSG
    return response
  }

  /**
   * 请求本身失败（网络不可用、超时、报文反解异常）时，构造一个失败响应，
   * 让上层像处理业务失败一样处理，不用再各自写 catch
   * @param error 请求异常
   */
  public buildErrorResponse<T>(error: Object): BaseRes<T> {
    const response: BaseRes<T> = new BaseRes<T>()
    response.code = this.CODE_NETWORK_ERROR
    response.message = this.DEFAULT_ERROR_MSG
    return response
  }

  /**
   * 状态码归一化:报文中可能是 number 也可能是 string,缺失或非法值统一按失败处理
   */
  private parseCode(code: number | string | undefined | null): string {
    if (code === undefined || code === null) {
      return '-1'
    }
    return `${code}`
  }

  /**
   * 兼容新旧系统的错误信息字段，都为空时给出兜底文案
   */
  private parseMessage<T>(response: BaseRes<T>): string | Resource {
    return response.message ?? response.msg ?? this.DEFAULT_ERROR_MSG
  }
}

export default new HttpResponseParser()