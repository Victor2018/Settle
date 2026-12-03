/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: CaptchaCodeCheckReq
 * Author: Victor
 * Date: 2026/11/22 14:27
 * Description: 
 * -----------------------------------------------------------------
 */
import { BaseReq } from "./BaseReq";
import { CaptchaType } from "../bean/CaptchaType";

export class CaptchaCodeCheckReq extends BaseReq{
  captchaType: CaptchaType = CaptchaType.BLOCK_PUZZLE
  pointJson?: string
  token?: string
}