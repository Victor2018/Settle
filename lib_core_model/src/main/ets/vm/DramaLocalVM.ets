/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DramaLocalVM
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 本地短剧记录业务（历史 / 追剧 / 喜欢 / 已购）：
 *              使用 PreferenceUtil 以 JSON 字符串持久化，
 *              按创建时间倒序排列，插入时以 id 为唯一键覆盖并刷新时间
 * -----------------------------------------------------------------
 */
import PreferenceUtil from '../utils/PreferenceUtil'
import { DramaEntity } from '../model/bean/DramaEntity'
import { DramaItemInfo } from '../model/bean/DramaItemInfo'

export default class DramaLocalVM {
  /** 本地短剧记录存储 key */
  private readonly KEY: string = 'DRAMA_LOCAL_DATA_KEY'
  /** 内存缓存，避免每次读写都走磁盘 */
  private cache: DramaEntity[] | null = null

  /** 读取全部记录（创建时间倒序） */
  async getAll(): Promise<DramaEntity[]> {
    await this.ensureLoaded()
    const list: DramaEntity[] = (this.cache ?? []).slice()
    list.sort((a: DramaEntity, b: DramaEntity) => b.createDate - a.createDate)
    return list
  }

  /** 历史记录 */
  async getHistory(): Promise<DramaEntity[]> {
    const list: DramaEntity[] = await this.getAll()
    return list.filter((item: DramaEntity) => item.isHistory === true)
  }

  /** 追剧记录 */
  async getFollowing(): Promise<DramaEntity[]> {
    const list: DramaEntity[] = await this.getAll()
    return list.filter((item: DramaEntity) => item.isFollowing === true)
  }

  /** 喜欢记录 */
  async getLiked(): Promise<DramaEntity[]> {
    const list: DramaEntity[] = await this.getAll()
    return list.filter((item: DramaEntity) => item.isLiked === true)
  }

  /** 已购记录 */
  async getPurchased(): Promise<DramaEntity[]> {
    const list: DramaEntity[] = await this.getAll()
    return list.filter((item: DramaEntity) => item.isPurchased === true)
  }

  /** 按短剧 id 查询记录 */
  async getById(id: number): Promise<DramaEntity | undefined> {
    await this.ensureLoaded()
    return (this.cache ?? []).find((item: DramaEntity) => item.id === id)
  }

  /** 插入或覆盖记录（以 id 为唯一键，刷新创建时间） */
  async insert(entity: DramaEntity): Promise<void> {
    await this.ensureLoaded()
    entity.createDate = Date.now()
    const list: DramaEntity[] = this.cache ?? []
    const index: number = list.findIndex((item: DramaEntity) => item.id === entity.id)
    if (index >= 0) {
      list.splice(index, 1, entity)
    } else {
      list.push(entity)
    }
    this.cache = list
    await this.save()
  }

  /** 删除记录 */
  async deleteById(id: number): Promise<void> {
    await this.ensureLoaded()
    const list: DramaEntity[] = this.cache ?? []
    const index: number = list.findIndex((item: DramaEntity) => item.id === id)
    if (index >= 0) {
      list.splice(index, 1)
      this.cache = list
      await this.save()
    }
  }

  /** 清空全部记录 */
  async clearAll(): Promise<void> {
    this.cache = []
    await this.save()
  }

  /** 生成记录基础字段：读取已有记录，保留其各状态与播放进度 */
  async buildEntity(item: DramaItemInfo, userId: string = ''): Promise<DramaEntity> {
    const id: number = item.data?.id ?? 0
    const exist: DramaEntity | undefined = await this.getById(id)
    const entity = new DramaEntity()
    entity.id = id
    entity.userId = userId
    entity.dramaItem = item
    entity.playPosition = exist?.playPosition ?? 0
    entity.isHistory = exist?.isHistory ?? false
    entity.isFollowing = exist?.isFollowing ?? false
    entity.isLiked = exist?.isLiked ?? false
    entity.isPurchased = exist?.isPurchased ?? false
    return entity
  }

  /** 记录播放历史（插入时标记为历史，保留其它状态与播放进度） */
  async savePlayHistory(item: DramaItemInfo, playPosition: number): Promise<void> {
    const entity: DramaEntity = await this.buildEntity(item)
    entity.playPosition = playPosition
    entity.isHistory = true
    await this.insert(entity)
  }

  /** 切换追剧状态，返回切换后的状态 */
  async toggleFollowing(item: DramaItemInfo): Promise<boolean> {
    const entity: DramaEntity = await this.buildEntity(item)
    entity.isFollowing = !entity.isFollowing
    await this.insert(entity)
    return entity.isFollowing
  }

  /** 切换喜欢状态，返回切换后的状态 */
  async toggleLiked(item: DramaItemInfo): Promise<boolean> {
    const entity: DramaEntity = await this.buildEntity(item)
    entity.isLiked = !entity.isLiked
    await this.insert(entity)
    return entity.isLiked
  }

  /** 切换已购状态，返回切换后的状态 */
  async togglePurchased(item: DramaItemInfo): Promise<boolean> {
    const entity: DramaEntity = await this.buildEntity(item)
    entity.isPurchased = !entity.isPurchased
    await this.insert(entity)
    return entity.isPurchased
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
        this.cache = Array.isArray(parsed) ? parsed as DramaEntity[] : []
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
