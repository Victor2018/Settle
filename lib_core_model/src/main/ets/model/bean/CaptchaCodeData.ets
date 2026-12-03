/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: CaptchaCodeData
 * Author: Victor
 * Date: 2026/11/22 14:24
 * Description: 
 * -----------------------------------------------------------------
 */

export class CaptchaCodeData {
  originalImageBase64?: string//图表url 目前用base64 data
  jigsawImageBase64?: string//
  token?: string//获取的token 用于校验
  secretKey?: string//ase密钥
  wordList?: string[]//获取文字验证码时才返回
}