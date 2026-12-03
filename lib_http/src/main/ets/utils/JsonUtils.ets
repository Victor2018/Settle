/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: JsonUtils
 * Author: Victor
 * Date: 2026/11/27 14:00
 * Description: 网络层 JSON 工具
 *              ArkTS 没有运行时反射，
 *              这里用泛型断言（parseObject / parseArray）与键值对（parseRecord）两种入口替代，
 *              需要逐字段回填的响应模型用 parseRecord 取出裸对象再赋值。
 * -----------------------------------------------------------------
 */
import { HashMap } from '@kit.ArkTS'
import HttpLogger from './HttpLogger'

class JsonUtils {
  private readonly TAG: string = 'JsonUtils'

  /**
   * HashMap 转 JSON 字符串，用于把请求头塞进 HttpRequestOptions.header
   * @param map 允许为 null，为 null 时返回空串
   */
  mapToJson(map: HashMap<string, string> | null): string {
    if (map == null) {
      return ''
    }
    let jsonObject: Record<string, string> = {}
    map.forEach((value: string, key: string) => {
      if (key !== undefined && value !== undefined) {
        jsonObject[key] = value
      }
    })
    return JSON.stringify(jsonObject)
  }

  /**
   * HashMap 转普通对象，用于 http.HttpRequestOptions.header（该字段要对象，不能直接塞 HashMap）
   * @param map 允许为 null，为 null 时返回空对象
   */
  mapToRecord(map: HashMap<string, string> | null): Record<string, string> {
    const record: Record<string, string> = {}
    if (map == null) {
      return record
    }
    map.forEach((value: string, key: string) => {
      if (key !== undefined && value !== undefined) {
        record[key] = value
      }
    })
    return record
  }

  /**
   * 对象转 JSON 字符串
   * @param obj 待序列化对象，为 null / undefined 时返回空串
   */
  toJSONString(obj: Object | null | undefined): string {
    if (obj === null || obj === undefined) {
      return ''
    }
    try {
      return JSON.stringify(obj)
    } catch (err) {
      HttpLogger.error(this.TAG, `toJSONString failed: ${JSON.stringify(err)}`)
      return ''
    }
  }

  /**
   * JSON 字符串反解为单个对象
   * 注意：ArkTS 反解结果是普通对象，只保留字段，不含原类型的方法与 getter，
   * 因此 T 应声明为「只有字段」的 class / interface，业务逻辑仍放在调用方。
   * @param text JSON 字符串，空串或格式错误返回空串
   */
  parseObject<T>(text: string | null | undefined): T | '' {
    const value: string = this.trim(text)
    if (value.length === 0) {
      return ''
    }
    try {
      return JSON.parse(value) as T
    } catch (err) {
      HttpLogger.error(this.TAG, `parseObject failed: ${JSON.stringify(err)}`)
      return ''
    }
  }

  /**
   * JSON 数组反解为对象数组
   * @param text JSON 数组字符串，非数组或格式错误返回空数组
   */
  parseArray<T>(text: string | null | undefined): Array<T> | [] {
    const value: string = this.trim(text)
    if (value.length === 0) {
      return []
    }
    try {
      const parsed: Object = JSON.parse(value)
      if (!Array.isArray(parsed)) {
        HttpLogger.error(this.TAG, 'parseArray failed: text is not a JSON array')
        return []
      }
      return parsed as Array<T>
    } catch (err) {
      HttpLogger.error(this.TAG, `parseArray failed: ${JSON.stringify(err)}`)
      return []
    }
  }

  /**
   * JSON 字符串数组反解为字符串数组
   * 元素统一按字符串输出（数字 / 布尔原样转字符串），null 元素返回空串
   * @param text JSON 数组字符串，非数组或格式错误返回空数组
   */
  parseStringArray(text: string | null | undefined): Array<string> | [] {
    const value: string = this.trim(text)
    if (value.length === 0) {
      return []
    }
    try {
      const parsed: Object = JSON.parse(value)
      if (!Array.isArray(parsed)) {
        HttpLogger.error(this.TAG, 'parseStringArray failed: text is not a JSON array')
        return []
      }
      const items: Array<string> = []
      const list: Array<Object | null> = parsed as Array<Object | null>
      list.forEach((item: Object | null) => {
        items.push(item === null || item === undefined ? '' : `${item}`)
      })
      return items
    } catch (err) {
      HttpLogger.error(this.TAG, `parseStringArray failed: ${JSON.stringify(err)}`)
      return []
    }
  }

  /**
   * JSON 对象反解为键值对，供无反射场景逐字段回填
   * 用法：const raw = JsonUtils.parseRecord(text); if (raw) { bean.name = raw.name as string }
   * @param text JSON 对象字符串，非对象或格式错误返回 null
   */
  parseRecord(text: string | null | undefined): Record<string, Object> | null {
    const value: string = this.trim(text)
    if (value.length === 0) {
      return null
    }
    try {
      const parsed: Object = JSON.parse(value)
      if (Array.isArray(parsed)) {
        HttpLogger.error(this.TAG, 'parseRecord failed: text is a JSON array, use parseArray')
        return null
      }
      return parsed as Record<string, Object>
    } catch (err) {
      HttpLogger.error(this.TAG, `parseRecord failed: ${JSON.stringify(err)}`)
      return null
    }
  }

  /**
   * 判断字符串是否为合法 JSON（对象 / 数组 / 基础类型均可）
   * @param text 待校验字符串
   */
  isJson(text: string | null | undefined): boolean {
    const value: string = this.trim(text)
    if (value.length === 0) {
      return false
    }
    try {
      JSON.parse(value)
      return true
    } catch (err) {
      return false
    }
  }

  /** 统一处理 null / undefined / 首尾空白，空值返回空串 */
  private trim(text: string | null | undefined): string {
    if (text === null || text === undefined) {
      return ''
    }
    return text.trim()
  }
}

export default new JsonUtils()