/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: BaseRes
 * Author: Victor
 * Date: 2024/05/14 17:14
 * Description: 接口统一响应壳，归属 lib_http：报文由 lib_http 反解，业务层只消费
 * -----------------------------------------------------------------
 */

export class BaseRes<T> {
  code?: string//0 成功，否则失败(报文中可能是字符串，由 HttpClient 统一转换为 string)
  message?: string | Resource//请求失败的错误信息
  data?: T//请求成功返回的数据，类型由调用方通过泛型参数指定
  success?: boolean//服务端返回的成功标记
  tid?: string//服务端链路追踪id
  err?: number//0 成功，否则失败(老系统)
  msg?: string | Resource//请求失败的错误信息(老系统)
}
