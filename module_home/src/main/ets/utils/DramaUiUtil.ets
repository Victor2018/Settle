/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DramaUiUtil
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 短剧展示字段工具：封面 / 播放地址 / 标题 / 分类 / 剧集总数等取值统一收口
 * -----------------------------------------------------------------
 */
import { CoverInfo, DramaData, DramaItemInfo } from 'lib_core_model'

class DramaUiUtil {
  /** 读取剧集封面地址 */
  coverUrlOf(item?: DramaItemInfo): string {
    const data: DramaData | undefined = item?.data
    const cover: CoverInfo | undefined = data?.cover
    return cover?.feed ?? cover?.homepage ?? cover?.detail ?? ''
  }

  /** 读取剧集播放地址（含嵌套结构兜底） */
  playUrlOf(item?: DramaItemInfo): string {
    const data: DramaData | undefined = item?.data
    return data?.playUrl ?? data?.content?.data?.playUrl ?? ''
  }

  /** 读取剧集标题 */
  titleOf(item?: DramaItemInfo): string {
    return item?.data?.title ?? ''
  }

  /** 读取剧集分类 */
  categoryOf(item?: DramaItemInfo): string {
    return item?.data?.category ?? item?.data?.content?.data?.category ?? ''
  }

  /** 按剧集 id 稳定推算总集数，保证首页卡片与选集弹窗展示一致 */
  episodeCountOf(item?: DramaItemInfo): number {
    const id: number = item?.data?.id ?? 0
    if (id > 0) {
      return (id % 81) + 20
    }
    return 60
  }

  /** 按剧集 id 稳定推算热播榜名次（1~10） */
  rankOf(item?: DramaItemInfo): number {
    const id: number = item?.data?.id ?? 0
    if (id > 0) {
      return (id % 10) + 1
    }
    return 2
  }
}

export default new DramaUiUtil()
