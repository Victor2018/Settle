/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: CaptchaVM
 * Author: Victor
 * Date: 2026/11/26 10:00
 * Description: 图形验证码业务：取图、滑块校验；
 *              坐标换算与加密属于业务编排，放在这里，页面只负责 UI
 * -----------------------------------------------------------------
 */
import { CaptchaCodeData } from '../model/bean/CaptchaCodeData'
import { CaptchaCodeCheckData } from '../model/bean/CaptchaCodeCheckData'
import { CaptchaCodeCheckReq } from '../model/request/CaptchaCodeCheckReq'
import { CaptchaPoint } from '../model/bean/CaptchaPoint'
import CaptchaDS from '../datasource/CaptchaDS'
import AESCipherUtil from '../utils/AESCipherUtil'

class CaptchaVM {

  /** 获取图形验证码 */
  sendCodeImageRequest(): Promise<CaptchaCodeData> {
    return CaptchaDS.getCodeImage()
  }

  /** 校验图形验证码，调用方自行组装请求体 */
  sendCodeImageCheckRequest(body: CaptchaCodeCheckReq): Promise<CaptchaCodeCheckData> {
    return CaptchaDS.checkCodeImage(body)
  }

  /**
   * 滑块校验：把滑动位移组装成点坐标，按本次验证码密钥加密后提交
   * @param secretKey 取图接口返回的本次密钥
   * @param token     取图接口返回的校验 token
   * @param offsetX   滑块横向位移（vp），由页面滑动进度换算
   */
  async verifySliderCodeImage(secretKey: string, token: string, offsetX: number): Promise<CaptchaCodeCheckData> {
    const point = new CaptchaPoint()
    point.x = offsetX
    // 序列化与加密由 AESCipherUtil.encryptObject 内部完成，VM 不直接依赖传输层工具类
    const encryptedPointStr: string = await AESCipherUtil.encryptObject(point, secretKey)
    const body = new CaptchaCodeCheckReq()
    body.pointJson = encryptedPointStr
    body.token = token
    return this.sendCodeImageCheckRequest(body)
  }
}

export default new CaptchaVM()