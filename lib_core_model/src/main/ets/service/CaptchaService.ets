/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: CaptchaService
 * Author: Victor
 * Date: 2026/11/26 10:00
 * Description: 图形验证码接口
 * -----------------------------------------------------------------
 */
import { BaseRes, HttpClient } from 'lib_http'
import { CaptchaCodeData } from '../model/bean/CaptchaCodeData'
import { CaptchaCodeCheckData } from '../model/bean/CaptchaCodeCheckData'
import { CaptchaCodeCheckReq } from '../model/request/CaptchaCodeCheckReq'
import { CaptchaApi } from '../api/CaptchaApi'

export default class CaptchaService {

  /** 获取图形验证码 */
  getCodeImage(): Promise<BaseRes<CaptchaCodeData>> {
    return HttpClient.get<CaptchaCodeData>(CaptchaApi.CODE_IMAGE)
  }

  /** 校验图形验证码 */
  checkCodeImage(body: CaptchaCodeCheckReq): Promise<BaseRes<CaptchaCodeCheckData>> {
    return HttpClient.post<CaptchaCodeCheckData>(CaptchaApi.CODE_IMAGE_CHECK, body)
  }
}