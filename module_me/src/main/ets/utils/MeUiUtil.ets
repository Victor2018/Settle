/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: MeUiUtil
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 我的页展示字段工具：本地记录到卡片数据的封面、标题与集数文案统一取值
 * -----------------------------------------------------------------
 */
import { CoverInfo, DramaData, DramaItemInfo } from 'lib_core_model'

class MeUiUtil {
  /** 读取剧集封面地址 */
  coverUrlOf(item?: DramaItemInfo): string {
    const data: DramaData | undefined = item?.data
    const cover: CoverInfo | undefined = data?.cover
    return cover?.feed ?? cover?.homepage ?? cover?.detail ?? ''
  }

  /** 读取剧集标题 */
  titleOf(item?: DramaItemInfo): string {
    return item?.data?.title ?? ''
  }

  /** 按剧集 id 稳定推算总集数 */
  totalEpisodeOf(item?: DramaItemInfo): number {
    const id: number = item?.data?.id ?? 0
    if (id > 0) {
      return (id % 81) + 20
    }
    return 60
  }

  /** 按剧集 id 稳定推算当前集数，保证不超过总集数 */
  currentEpisodeOf(item?: DramaItemInfo): number {
    const id: number = item?.data?.id ?? 0
    if (id > 0) {
      return (id % 19) + 1
    }
    return 1
  }

  /** 卡片集数条文案，如 12/60集 */
  episodeLabelOf(item?: DramaItemInfo): string {
    const total: number = this.totalEpisodeOf(item)
    const current: number = Math.min(this.currentEpisodeOf(item), total)
    return `${current}/${total}集`
  }
}

export default new MeUiUtil()
