/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: Index
 * Author: Victor
 * Date: 2026/11/27 10:05
 * Description: 网络层对外统一出口：请求入口、会话、数据源基类、上传、模型与工具
 * -----------------------------------------------------------------
 */

/*
 * lib_http 对外统一出口，业务模块从这里取网络能力。
 *
 * 收口范围：
 *   1. 请求入口与全局配置：HttpClient、HttpConfig、HttpProvider（宿主注入契约）
 *   2. 会话：SessionManager（401/409 归一化后上报宿主注入的动作）
 *   3. 数据源基类：AbsDS（dispatch 收口 Promise 与成功/失败分流）
 *   4. 上传：UploadImgRequest、UploadUrlInfo
 *   5. 模型与工具：BaseRes、ApiError、JsonUtils、HttpLogger
 *
 * 导出分组顺序（自上而下）：请求入口与配置 → 会话 → 数据源基类 → 上传 → 模型 → 工具。
 * 本模块零业务依赖：禁止 import lib_core_model 或任何业务模块，需要业务信息时给 HttpProvider 加方法。
 */

// 请求入口与全局配置：HttpClient 是唯一 new Request 的位置，HttpConfig 收口超时 / 日志开关 / 全局 header
export { default as HttpClient } from './src/main/ets/HttpClient'
export { default as HttpConfig } from './src/main/ets/HttpConfig'
export { HttpProvider } from './src/main/ets/HttpConfig'

// 会话：401/409 的唯一识别入口，实际动作（清缓存 / 回主干 / 进登录）由宿主实现
export { default as SessionManager } from './src/main/ets/SessionManager'

// 数据源基类：业务 DS 继承它，只写业务请求，分流模板在基类里
export { default as AbsDS } from './src/main/ets/datasource/AbsDS'

// 上传：请求组装与上传结果模型
export { default as UploadImgRequest } from './src/main/ets/core/UploadImgRequest'
export { UploadUrlInfo } from './src/main/ets/core/UploadUrlInfo'

// 响应壳与失败载体：BaseRes 是统一响应体，ApiError 是 Promise 失败的唯一载体
export { BaseRes } from './src/main/ets/model/BaseRes'
export { ApiError } from './src/main/ets/model/ApiError'

// 工具：JSON 序列化 / 反解，hilog 封装（不依赖业务 Logger，避免成环）
export { default as JsonUtils } from './src/main/ets/utils/JsonUtils'
export { default as HttpLogger } from './src/main/ets/utils/HttpLogger'