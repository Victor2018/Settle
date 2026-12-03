/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: HttpCore
 * Author: Victor
 * Date: 2024/05/13 18:03
 * Description: 传输核心：发送 Request 并交给 HttpResponseParser 反解，另含图片上传。
 *              本类不直接依赖业务模块，会话失效经 HttpConfig 回调宿主处理
 * -----------------------------------------------------------------
 */
import { http } from '@kit.NetworkKit'
import { request } from '@kit.BasicServicesKit'
import Request from './Request'
import HttpResponseParser from './HttpResponseParser'
import HttpConfig from '../HttpConfig'
import SessionManager from '../SessionManager'
import LogInterceptor from '../interceptor/LogInterceptor'
import { BaseRes } from '../model/BaseRes'
import HttpLogger from '../utils/HttpLogger'
import { UploadingState } from './UploadingState'
import { UploadResponse } from './UploadResponse'
import { UploadUrlInfo } from './UploadUrlInfo'
import UploadImgRequest from './UploadImgRequest'
import JsonUtils from '../utils/JsonUtils'

class HttpCore {
  private readonly TAG: string = 'HttpCore'
  /** 上传接口历史成功码：部分老上传接口以 1 表示成功，其余接口统一为 0 */
  private readonly CODE_UPLOAD_SUCCESS: string = '1'
  /** 老系统上传接口的登录失效码 */
  private readonly OLD_SESSION_INVALID_CODES: Array<string> = ['2001', '2002', '2003']

  async send<T = Object>(request: Request): Promise<BaseRes<T>> {
    // 先组装请求头（token 需要异步读取登录信息），避免请求发出时 header 中缺少 token
    await request.prepareHeader()
    LogInterceptor.logRequest(request)

    let httpRequest = http.createHttp()
    try {
      let data: http.HttpResponse = await httpRequest.request(request.getRequestUrl(), request.buildOptions())
      LogInterceptor.logResponse(request.getRequestUrl(), data.responseCode, `${JSON.stringify(data.result)}`)
      if (request.isOldSystem) {
        await this.saveOldSessionCookie(data)
      }
      return HttpResponseParser.parseResponse<T>(data, request.isOldSystem)
    } catch (error) {
      HttpLogger.error(this.TAG, `request failed: ${JSON.stringify(error)}`)
      return HttpResponseParser.buildErrorResponse<T>(error)
    } finally {
      // 请求已结束（成功/失败/解析异常），销毁会话释放 HttpRequest 句柄与底层连接资源
      httpRequest.destroy()
    }
  }

  /**
   * 老系统会话 Cookie：服务端通过 Set-Cookie 下发，登录后所有需要鉴权的接口靠它识别用户。
   * 对齐 iOS ZHttpManager：新下发的 name=value 合并进已有 Cookie，未出现的项保留
   * （鉴权项 _n_i 与站点项 _oi_ 分属不同响应下发，覆盖式保存会丢掉登录态）
   */
  private async saveOldSessionCookie(response: http.HttpResponse): Promise<void> {
    try {
      const raw: Record<string, Object> | null =
        JsonUtils.parseRecord(JsonUtils.toJSONString(response.header))
      if (raw === null) {
        return
      }
      const keys: string[] = Object.keys(raw)
      const fresh: string[] = []
      for (let i = 0; i < keys.length; i++) {
        if (keys[i].toLowerCase() !== 'set-cookie') {
          continue
        }
        this.collectSetCookie(fresh, raw[keys[i]])
      }
      if (fresh.length === 0) {
        return
      }
      const merged: string = this.mergeCookie(await HttpConfig.getOldCookie(), fresh)
      if (merged.length > 0) {
        HttpLogger.info(this.TAG, `saveOldSessionCookie = ${merged}`)
        HttpConfig.saveOldCookie(merged)
      }
    } catch (error) {
      HttpLogger.error(this.TAG, `saveOldSessionCookie failed: ${JSON.stringify(error)}`)
    }
  }

  /** Set-Cookie 可能是字符串或字符串数组，逐条取 name=value */
  private collectSetCookie(parts: string[], value: Object | undefined): void {
    if (value === null || value === undefined) {
      return
    }
    if (typeof value === 'string') {
      this.appendCookiePair(parts, value as string)
    } else if (Array.isArray(value)) {
      const list: Array<Object> = value as Array<Object>
      list.forEach((item: Object) => {
        if (typeof item === 'string') {
          this.appendCookiePair(parts, item as string)
        }
      })
    }
  }

  private appendCookiePair(parts: string[], setCookie: string): void {
    const pair: string = setCookie.split(';')[0].trim()
    if (pair.length > 0 && pair.includes('=')) {
      parts.push(pair)
    }
  }

  /** 已有 Cookie 与本次下发合并：同名覆盖，新值为空视为删除（Max-Age=0） */
  private mergeCookie(existing: string, fresh: string[]): string {
    const map: Map<string, string> = new Map<string, string>()
    existing.split(';').forEach((part: string) => {
      const pair: string = part.trim()
      const index: number = pair.indexOf('=')
      if (index > 0 && index < pair.length - 1) {
        map.set(pair.substring(0, index), pair.substring(index + 1))
      }
    })
    fresh.forEach((part: string) => {
      const index: number = part.indexOf('=')
      if (index <= 0) {
        return
      }
      const name: string = part.substring(0, index)
      const value: string = part.substring(index + 1)
      if (value.length === 0) {
        map.delete(name)
      } else {
        map.set(name, value)
      }
    })
    const parts: string[] = []
    map.forEach((value: string, name: string) => {
      parts.push(`${name}=${value}`)
    })
    return parts.join('; ')
  }

  /**
   * 图片上传：失败不 reject，统一 resolve 失败响应（与 send 一致），调用方只需判断 code
   */
  async upload(context: Context, uploadRequest: UploadImgRequest): Promise<BaseRes<UploadUrlInfo>> {
    HttpLogger.error(this.TAG, '------------------------------ request ------------------------------')
    HttpLogger.error(this.TAG, `request-requestUrl = ${uploadRequest.getRequestUrl()}`)
    HttpLogger.error(this.TAG, `request-url = ${uploadRequest.url}`)
    HttpLogger.error(this.TAG, `request-header = ${JSON.stringify(uploadRequest.header)}`)
    HttpLogger.error(this.TAG, `request-uploadPaths = ${JSON.stringify(uploadRequest.uploadPaths)}`)
    HttpLogger.error(this.TAG, `request-uploadConfig = ${JSON.stringify(uploadRequest.buildUploadConfig(context))}`)

    let response = new BaseRes<UploadUrlInfo>()
    const responseList: Array<BaseRes<UploadUrlInfo>> = []
    const uploadResponseList: Array<UploadResponse> = []
    return new Promise<BaseRes<UploadUrlInfo>>((resolve: (value: BaseRes<UploadUrlInfo>) => void) => {
      try {
        // Upload the file.
        request.uploadFile(context, uploadRequest.buildUploadConfig(context)).then((uploadTask: request.UploadTask) => {
          HttpLogger.error(this.TAG, '------------------------------ response ------------------------------')
          uploadTask.on(UploadingState.FAIL, (result: Array<request.TaskState>) => {
            HttpLogger.error('uploadFile', `failed ${JSON.stringify(result)}`)
            // 上传失败不再 reject，返回统一失败响应，与 HttpCore.send 的失败语义保持一致
            resolve(this.buildUploadErrorResponse('上传文件失败，请重试！'))
          })
          uploadTask.on(UploadingState.PROGRESS, (uploadedSize: number, totalSize: number) => {
            HttpLogger.error(this.TAG, `upload-uploadedSize = ${uploadedSize}`)
            HttpLogger.error(this.TAG, `upload-totalSize = ${totalSize}`)
          })

          uploadTask.on(UploadingState.HEADER_RECEIVE, (headers) => {
            HttpLogger.error(this.TAG, `upload-headerReceive-headers = ${JSON.stringify(headers)}`)

            try {
              // 头部回调给的是普通对象，统一走 JsonUtils 反解出 body 报文
              const uploadResponse: UploadResponse | null =
                this.parseBody<UploadResponse>(JsonUtils.toJSONString(headers))
              const parsed: BaseRes<UploadUrlInfo> | null =
                uploadResponse === null ? null : this.parseBody<BaseRes<UploadUrlInfo>>(uploadResponse.body)
              if (uploadResponse === null || parsed === null) {
                throw new Error(`upload response is not a valid JSON object: ${uploadResponse?.body}`)
              }
              response = parsed
              // 状态码归一化：新系统取 code、老系统取 err，统一转 string，缺失按失败处理
              const code: string = this.parseUploadCode(response)
              response.code = code
              if (this.isUploadSuccess(code)) {
                //上传成功
                HttpLogger.error(this.TAG, `upload-headerReceive-code = ${code}`)
                responseList.push(response)
                uploadResponseList.push(uploadResponse)
              } else {
                // 登录失效交回宿主处理，避免传输层反向依赖业务跳转逻辑
                this.handleUploadSessionInvalid(code)
                response.message = response.message ?? response.msg ?? HttpResponseParser.DEFAULT_ERROR_MSG
              }
            } catch (error) {
              HttpLogger.error(this.TAG, `upload-headerReceive-parse failed = ${JSON.stringify(error)}`)
            }
          })

          uploadTask.on(UploadingState.COMPLETE, (result: Array<request.TaskState>) => {
            HttpLogger.error(this.TAG, `uploadFile completed-result = ${JSON.stringify(result)}`)

            if (uploadResponseList.length == 0) {
              // 未拿到任何成功报文，按失败响应返回，避免 Promise 悬挂
              response.code = response.code ?? HttpResponseParser.DEFAULT_ERROR_CODE
              response.message = '上传失败'
              HttpLogger.error(this.TAG, 'uploadFile completed-上传失败')
            } else {
              const uploadUrlInfo = new UploadUrlInfo()
              if (uploadRequest.isMultiUploadImg()) {
                HttpLogger.error(this.TAG, 'uploadFile completed-isMultiUploadImg')
                let urls: Array<string> = []
                uploadResponseList.forEach((value: UploadResponse) => {
                  const itemResponse: BaseRes<UploadUrlInfo> | null =
                    this.parseBody<BaseRes<UploadUrlInfo>>(value.body)
                  if (itemResponse === null) {
                    HttpLogger.error(this.TAG, 'uploadFile completed-skip invalid body')
                    return
                  }
                  // data 是 Object，序列化后按 UploadUrlInfo 反解，与单图路径保持一致
                  const data: UploadUrlInfo | null =
                    this.parseBody<UploadUrlInfo>(JsonUtils.toJSONString(itemResponse.data))
                  if (data !== null) {
                    urls = urls.concat(data.urls ?? [])
                  }
                })

                HttpLogger.error(this.TAG, `uploadFile completed-urls = ${JSON.stringify(urls)}`)

                uploadUrlInfo.urls = urls
                response.data = uploadUrlInfo
                if (responseList.length == uploadResponseList.length) {
                  HttpLogger.error(this.TAG, 'uploadFile completed-全部上传成功')
                  response.message = '全部上传成功'
                } else {
                  const errorCount = uploadResponseList.length - responseList.length
                  const errorMsg = `成功上传${responseList.length}个失败${errorCount}个`
                  HttpLogger.error(this.TAG, `uploadFile completed-errorMsg = ${errorMsg}`)
                  response.message = errorMsg
                }
              } else {
                HttpLogger.error(this.TAG, 'uploadFile completed-single-success')
                const itemResponse: BaseRes<UploadUrlInfo> | null =
                  this.parseBody<BaseRes<UploadUrlInfo>>(uploadResponseList[0].body)
                if (itemResponse !== null) {
                  const data: UploadUrlInfo | null =
                    this.parseBody<UploadUrlInfo>(JsonUtils.toJSONString(itemResponse.data))
                  if (data !== null) {
                    response.data = data
                  }
                }
              }
            }
            HttpLogger.error(this.TAG, `uploadFile completed-response = ${JSON.stringify(response)}`)
            resolve(response)
          })
        }).catch((err: Error) => {
          HttpLogger.error('uploadFile', `failed ${JSON.stringify(err)}`)
          // 不再 reject，网络失败统一返回失败响应
          resolve(this.buildUploadErrorResponse(HttpResponseParser.DEFAULT_ERROR_MSG))
        })
      } catch (err) {
        HttpLogger.error('uploadFile', `failed ${JSON.stringify(err)}`)
        resolve(this.buildUploadErrorResponse(HttpResponseParser.DEFAULT_ERROR_MSG))
      }
    })
  }

  /**
   * 归一化上传报文状态码：新系统取 code，老系统取 err，缺失或非法值按失败处理
   */
  private parseUploadCode(response: BaseRes<UploadUrlInfo>): string {
    if (response.code !== undefined && response.code !== null) {
      return `${response.code}`
    }
    if (response.err !== undefined && response.err !== null) {
      return `${response.err}`
    }
    return HttpResponseParser.DEFAULT_ERROR_CODE
  }

  /** 上传成功判定：统一成功码 0，兼容历史上传接口的 1 */
  private isUploadSuccess(code: string): boolean {
    return code === HttpResponseParser.CODE_SUCCESS || code === this.CODE_UPLOAD_SUCCESS
  }

  /** 构造失败响应：上传失败与请求失败共用，保持与 HttpCore.send 一致的失败语义 */
  private buildUploadErrorResponse(message: string): BaseRes<UploadUrlInfo> {
    const response = new BaseRes<UploadUrlInfo>()
    response.code = HttpResponseParser.CODE_NETWORK_ERROR
    response.message = message
    return response
  }

  /**
   * 报文体反解为对象：空串 / 非法 JSON 返回 null，由调用方按失败处理
   * JsonUtils.parseObject 的失败值是空串，这里收口成 null，避免上层把空串当对象用
   */
  private parseBody<T>(body: string | null | undefined): T | null {
    const text: string = body ?? ''
    if (text.trim().length === 0) {
      return null
    }
    const parsed: T | '' = JsonUtils.parseObject<T>(text)
    if (parsed === '') {
      return null
    }
    return parsed as T
  }

  /** 登录失效码统一上报：401/409 走 SessionManager，老系统上传失效码沿用原通道 */
  private handleUploadSessionInvalid(code: string): void {
    if (code === HttpResponseParser.CODE_TOKEN_EXPIRED) {
      SessionManager.handleLoginExpired()
    } else if (code === HttpResponseParser.CODE_KICKED_OFF) {
      SessionManager.handleKickedOff()
    } else if (this.OLD_SESSION_INVALID_CODES.includes(code)) {
      HttpConfig.notifySessionInvalid(code)
    }
  }
}

export default new HttpCore()