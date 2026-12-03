/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SplashInfo
 * Author: Victor
 * Date: 2026/11/27 14:48
 * Description: 闪屏项模型：id、名称与图片资源
 * -----------------------------------------------------------------
 */

/**
 * 轮播图数据模型
 *
 * @param id id
 * @param name 标题
 * @param image 图片
 */
export class SplashInfo{
  id: string;
  name: string;
  image: Resource;

  constructor(id: string, name: string, image: Resource) {
    this.id = id;
    this.name = name;
    this.image = image;
  }
}
