/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterUiUtil
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 剧场列表展示字段工具：兼容平铺与嵌套两种剧集数据结构
 * -----------------------------------------------------------------
 */
import { CoverInfo, DramaData, DramaItemInfo } from 'lib_core_model'

class TheaterUiUtil {

  /** 取剧集核心数据：新剧榜 / 找剧为嵌套结构，其余为平铺结构 */
  private dataOf(item?: DramaItemInfo, nested: boolean = false): DramaData | undefined {
    if (nested) {
      return item?.data?.content?.data
    }
    return item?.data
  }

  /** 读取剧集封面地址 */
  coverUrlOf(item?: DramaItemInfo, nested: boolean = false): string {
    const cover: CoverInfo | undefined = this.dataOf(item, nested)?.cover
    return cover?.feed ?? cover?.homepage ?? cover?.detail ?? ''
  }

  /** 读取剧集标题 */
  titleOf(item?: DramaItemInfo, nested: boolean = false): string {
    return this.dataOf(item, nested)?.title ?? ''
  }

  /** 读取剧集分类 */
  categoryOf(item?: DramaItemInfo, nested: boolean = false): string {
    return this.dataOf(item, nested)?.category ?? ''
  }

  /** 读取剧集简介 */
  descriptionOf(item?: DramaItemInfo, nested: boolean = false): string {
    return this.dataOf(item, nested)?.description ?? ''
  }

  /** 读取互动统计中的人气原始值 */
  heatOf(item?: DramaItemInfo): number {
    return item?.data?.consumption?.shareCount ?? 0
  }
}

export default new TheaterUiUtil()
