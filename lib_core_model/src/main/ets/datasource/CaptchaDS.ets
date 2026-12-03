/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: CaptchaDS
 * Author: Victor
 * Date: 2026/11/26 14:00
 * Description: 图形验证码数据源：取图与校验，分流由 AbsDS 统一完成
 * -----------------------------------------------------------------
 */
import { AbsDS } from 'lib_http'
import { CaptchaCodeData } from '../model/bean/CaptchaCodeData'
import { CaptchaCodeCheckData } from '../model/bean/CaptchaCodeCheckData'
import { CaptchaCodeCheckReq } from '../model/request/CaptchaCodeCheckReq'
import ApiClient from '../service/ApiClient'

class CaptchaDS extends AbsDS {

  /** 获取图形验证码 */
  getCodeImage(): Promise<CaptchaCodeData> {
    return this.dispatch(ApiClient.captcha().getCodeImage())
  }

  /** 校验图形验证码 */
  checkCodeImage(body: CaptchaCodeCheckReq): Promise<CaptchaCodeCheckData> {
    return this.dispatch(ApiClient.captcha().checkCodeImage(body))
  }
}

export default new CaptchaDS()