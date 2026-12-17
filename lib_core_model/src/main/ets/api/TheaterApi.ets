/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TheaterApi
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 短剧剧场接口路径常量
 * -----------------------------------------------------------------
 */

export class TheaterApi {
  static readonly RANKING = 'api/v6/community/tab/follow'//找剧（分类榜单）
  static readonly FOUND = 'api/v5/index/tab/allRec'//找剧推荐
  static readonly HOT_RECOMMEND = 'api/v4/rankList/videos?strategy=weekly'//推荐榜
  static readonly HOT_PLAY = 'api/v4/rankList/videos?strategy=monthly'//热播榜
  static readonly HOT_NEW = 'api/v5/index/tab/feed'//新剧榜
  static readonly HOT_SEARCH = 'api/v4/rankList/videos?strategy=historical'//热搜榜
}
