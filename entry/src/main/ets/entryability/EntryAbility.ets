/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: EntryAbility
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 应用入口 UIAbility：生命周期回调与窗口创建，初始化动作（含应用装配）全部转调 AppInitModule
 * -----------------------------------------------------------------
 */

import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { AppInitModule } from 'lib_common'
const DOMAIN = 0x0000;

/** 窗口根容器（NavigationHost）的文件路径：loadContent 用，不是 Navigation 具名路由，故不放在 RouterPath */
const ENTRY_PAGE_PATH: string = 'pages/NavigationHost';

export default class EntryAbility extends UIAbility {
  readonly TAG: string = 'EntryAbility'

  entryPage: string = ENTRY_PAGE_PATH;

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
    // 应用初始化（AppContext / PreferenceUtil 上下文注入 → HttpClient 宿主注入 → 登录态载入），
    // 统一由 lib_common 的 AppInitModule 负责，顺序在内部固定，宿主只调一次
    AppInitModule.initAbility(this.context)
    if (want.parameters) {
      if (want.parameters.currentTime) {
        console.info(this.TAG, 'time: ' + want.parameters.currentTime);
      }
    }
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');
    // 窗口阶段初始化（窗口事件日志 / 竖屏 / 加载唯一根容器页 NavigationHost / UIContext 注入 / 全屏 / 避让区高度 / 深浅色）
    // 统一由 lib_common 的 AppInitModule 负责，entryPage 是 loadContent 的文件路径，不是 Navigation 路由名
    AppInitModule.initWindowStage(windowStage, this.entryPage)
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}