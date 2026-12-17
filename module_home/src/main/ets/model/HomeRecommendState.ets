/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: HomeRecommendState
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 首页推荐流播放状态全局存储：当前页索引与页面前台状态，
 *              由推荐流写入、各播放单元响应式读取以驱动起播 / 暂停 / 保存进度
 * -----------------------------------------------------------------
 */

/** 推荐流当前页索引 */
export const HOME_RECOMMEND_INDEX_KEY: string = 'homeRecommendIndex'

/** 推荐流是否处于前台可播放状态 */
export const HOME_RECOMMEND_FOREGROUND_KEY: string = 'homeRecommendForeground'

/** 发布推荐流当前页索引 */
export function setHomeRecommendIndex(index: number): void {
  AppStorage.setOrCreate(HOME_RECOMMEND_INDEX_KEY, index)
}

/** 发布推荐流前台可播放状态 */
export function setHomeRecommendForeground(foreground: boolean): void {
  AppStorage.setOrCreate(HOME_RECOMMEND_FOREGROUND_KEY, foreground)
}
