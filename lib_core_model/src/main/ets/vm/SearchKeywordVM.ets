/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SearchKeywordVM
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 本地搜索历史业务：使用 PreferenceUtil 以 JSON 字符串持久化，按创建时间倒序取最近 6 条
 * -----------------------------------------------------------------
 */
import PreferenceUtil from '../utils/PreferenceUtil'
import { SearchKeywordEntity } from '../model/bean/SearchKeywordEntity'

export default class SearchKeywordVM {
  /** 搜索历史存储 key */
  private readonly KEY: string = 'SEARCH_KEYWORD_DATA_KEY'
  /** 内存缓存 */
  private cache: SearchKeywordEntity[] | null = null

  /** 读取最近 6 条搜索历史（创建时间倒序） */
  async getKeywords(): Promise<SearchKeywordEntity[]> {
    const list: SearchKeywordEntity[] = await this.getAll()
    return list.slice(0, 6)
  }

  /** 读取全部搜索历史（创建时间倒序） */
  async getAll(): Promise<SearchKeywordEntity[]> {
    await this.ensureLoaded()
    const list: SearchKeywordEntity[] = (this.cache ?? []).slice()
    list.sort((a: SearchKeywordEntity, b: SearchKeywordEntity) => b.createDate - a.createDate)
    return list
  }

  /** 插入搜索关键词（按关键词唯一，重复插入刷新时间） */
  async insertKeyword(keyword: string, userId: string = ''): Promise<void> {
    const value: string = keyword.trim()
    if (value.length === 0) {
      return
    }
    await this.ensureLoaded()
    const list: SearchKeywordEntity[] = this.cache ?? []
    const index: number = list.findIndex((item: SearchKeywordEntity) => item.keyword === value)
    const entity = new SearchKeywordEntity()
    entity.keyword = value
    entity.userId = userId
    entity.createDate = Date.now()
    if (index >= 0) {
      list.splice(index, 1, entity)
    } else {
      list.push(entity)
    }
    this.cache = list
    await this.save()
  }

  /** 删除单个关键词 */
  async deleteKeyword(keyword: string): Promise<void> {
    await this.ensureLoaded()
    const list: SearchKeywordEntity[] = this.cache ?? []
    const index: number = list.findIndex((item: SearchKeywordEntity) => item.keyword === keyword)
    if (index >= 0) {
      list.splice(index, 1)
      this.cache = list
      await this.save()
    }
  }

  /** 清空全部搜索历史 */
  async clearAll(): Promise<void> {
    this.cache = []
    await this.save()
  }

  /** 懒加载本地数据 */
  private async ensureLoaded(): Promise<void> {
    if (this.cache !== null) {
      return
    }
    try {
      const text: string = await PreferenceUtil.getString(this.KEY)
      if (text.length > 0) {
        const parsed: Object = JSON.parse(text)
        this.cache = Array.isArray(parsed) ? parsed as SearchKeywordEntity[] : []
      } else {
        this.cache = []
      }
    } catch (err) {
      this.cache = []
    }
  }

  /** 持久化到首选项 */
  private async save(): Promise<void> {
    await PreferenceUtil.put(this.KEY, JSON.stringify(this.cache ?? []))
  }
}
