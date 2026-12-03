/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: ApiError
 * Author: Victor
 * Date: 2026/11/23 10:20
 * Description: 接口业务失败时 Promise reject 的统一错误载体（Promise 只允许一个 reject 原因），
 *              归属 lib_http：失败由网络层归一化，业务层只消费
 * -----------------------------------------------------------------
 */

export class ApiError {
  readonly code: string
  readonly message: string | Resource

  constructor(code: string, message: string | Resource) {
    this.code = code
    this.message = message
  }
}