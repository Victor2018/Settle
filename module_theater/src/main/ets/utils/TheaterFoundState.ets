/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterFoundState
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 剧场找剧分类全局状态：当前选中的分类索引，
 *              由找剧视图写入，各分类列表响应式感知是否处于选中页
 * -----------------------------------------------------------------
 */

/** 找剧当前选中的分类索引 */
export const THEATER_FOUND_INDEX_KEY: string = 'theaterFoundIndex'

/** 发布找剧当前选中的分类索引 */
export function setTheaterFoundIndex(index: number): void {
  AppStorage.setOrCreate(THEATER_FOUND_INDEX_KEY, index)
}
