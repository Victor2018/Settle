/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: UploadImgRequest
 * Author: Victor
 * Date: 2023/11/28 16:36
 * Description: 图片上传请求组装，把待上传文件复制到缓存目录后交给 request.uploadFile
 * -----------------------------------------------------------------
 */
import http from '@ohos.net.http'
import { request, BusinessError } from '@kit.BasicServicesKit'
import { fileIo } from '@kit.CoreFileKit'
import { HashMap } from '@kit.ArkTS'
import HttpConfig from '../HttpConfig'
import { ContentType } from './ContentType'
import BasicParamsInterceptor from '../interceptor/BasicParamsInterceptor'
import JsonUtils from '../utils/JsonUtils'
import HttpLogger from '../utils/HttpLogger'

export default class UploadImgRequest {
  url: string = ''
  query: string = ''
  fileUri: string = ''
  method: http.RequestMethod = http.RequestMethod.POST
  header: HashMap<string, string> | null = null
  body: HashMap<string, string | number> | null | object = null
  uploadPaths: Array<string> = []

  constructor() {
    this.header = BasicParamsInterceptor.buildBase(false)
    this.body = {}
  }

  addHeader(keys: string[], values: string[]): void {
    if (!this.header) {
      this.header = BasicParamsInterceptor.buildBase(false)
    }
    for (let i = 0; i <= keys.length - 1; i++) {
      let key = keys[i]
      let value = values[i]
      this.header?.set(key, value)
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
      HttpLogger.error('UploadImgRequest', `setBodyParams-error = ${error}`)
    }
    this.body = result
  }

  /**
   * post 请求 body 参数设置
   * @param extraData 请求体对象，以 JSON 方式提交
   */
  setBody(extraData: Object): void {
    this.body = extraData
  }

  getRequestUrl(): string {
    if (this.query) {
      return `${HttpConfig.getBaseUrl(false)}${this.url}${this.query}`
    }
    return `${HttpConfig.getBaseUrl(false)}${this.url}`
  }

  buildOptions(): http.HttpRequestOptions {
    let options: http.HttpRequestOptions = {
      readTimeout: HttpConfig.TIME_OUT,
      connectTimeout: HttpConfig.TIME_OUT,
      method: this.method,
      header: JsonUtils.mapToRecord(this.header),
      extraData: JsonUtils.toJSONString(this.body)
    }
    return options
  }

  buildUploadConfig(context: Context): request.UploadConfig {
    let files: Array<request.File> = []
    let datas: Array<request.RequestData> = []
    const uploadParmKey = this.getUploadParmKey()

    // Obtaining the Application File Path.
    for (let i = 0; i <= this.uploadPaths.length - 1; i++) {
      let path = this.uploadPaths[i]
      const imgName = path.split('/').pop() + '.jpg'
      files.push(this.copyFile2Cache(context, path, uploadParmKey))
      datas.push(this.getUploadRequestData(imgName, uploadParmKey))
    }

    let uploadConfig: request.UploadConfig = {
      url: this.getRequestUrl(),
      header: {
        'Content-Type': ContentType.FORM
      },
      method: http.RequestMethod.POST,
      files: files,
      data: datas
    }

    return uploadConfig
  }

  copyFile2Cache(context: Context, path: string, uploadParmKey: string): request.File {
    const cacheDir = context.cacheDir
    const imgName = path.split('/').pop() + '.jpg'
    const dstPath = cacheDir + '/' + imgName
    try {
      HttpLogger.error('copyFile2Cache', `cacheDir = ${cacheDir}`)
      HttpLogger.error('copyFile2Cache', `imgName = ${imgName}`)
      HttpLogger.error('copyFile2Cache', `dstPath = ${dstPath}`)
      // Copy the URI to the cacheDir directory and upload the file.
      const srcFile = fileIo.openSync(path)
      const dstFile = fileIo.openSync(dstPath, fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE)
      fileIo.copyFileSync(srcFile.fd, dstFile.fd)
      fileIo.closeSync(srcFile)
      fileIo.closeSync(dstFile)
    } catch (error) {
      let err: BusinessError = error as BusinessError
      HttpLogger.error('copyFile2Cache', `failed, code is ${err.code}, message is ${err.message}`)
    }

    let file: request.File = {
      filename: imgName,
      name: uploadParmKey,
      uri: 'internal://cache/' + imgName,
      type: 'jpg'
    }

    return file
  }

  getUploadRequestData(fileName: string, uploadParmKey: string): request.RequestData {
    let requestData: request.RequestData = {
      name: uploadParmKey,
      value: `${fileName}`
    }
    return requestData
  }

  getUploadParmKey(): string {
    if (this.isMultiUploadImg()) {
      return 'files'
    }
    return 'file'
  }

  isMultiUploadImg(): boolean {
    // return this.url == UploadApi.UPLOAD_IMG_MULTI
    return false
  }
}