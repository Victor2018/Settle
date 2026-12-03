/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: NavigationHost
 * Author: Victor
 * Date: 2026/11/27 14:48
 * Description: 窗口根容器（全应用唯一 @Entry）：只托管全局 NavPathStack，不渲染业务内容。
 *              它不是路由页——不注册 router_map、不导出 NavDestination，所有可见页面
 *              都是 Navigation 栈内的 NavDestination；文件名不带 Page 后缀，正是为了
 *              与 pages/ 下可被 push 的具名路由页区分。
 * -----------------------------------------------------------------
 */
import { RouterModule, Logger } from 'lib_core_model'
import { NavigationUtils } from 'lib_common'

@Entry
@Component
struct NavigationHost {
  private TAG = 'NavigationHost'
  navPathStack: NavPathStack = RouterModule.get().navStack;

  aboutToAppear(): void {
    Logger.info(this.TAG, 'aboutToAppear()......')
    // 挂首个路由页：replace 不留空壳，不带动画避免启动多一次转场
    NavigationUtils.goSplash({ replace: true, animated: false })
  }

  build() {
    Navigation(this.navPathStack) {
      // 容器本身不渲染业务内容，所有可见页面都是栈内的 NavDestination
    }
    .hideTitleBar(true)
    .hideToolBar(true)
  }
}