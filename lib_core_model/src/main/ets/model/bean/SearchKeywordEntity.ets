/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SearchKeywordEntity
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 本地搜索历史记录
 * -----------------------------------------------------------------
 */

export class SearchKeywordEntity {
  keyword: string = ''//搜索关键词
  userId: string = ''//用户 uid
  createDate: number = 0//创建时间戳（毫秒），排序用
}
