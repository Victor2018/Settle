/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PullUpLoadMore
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 刷新体系：上拉加载更多手势处理
 * -----------------------------------------------------------------
 */

import { Logger } from 'lib_core_model'
import AppContext from '../../utils/AppContext'
import TimeModule from '../../module/TimeModule'
import RefreshConfig from './RefreshConfig';

export function touchMoveLoadMore<T>(that: RefreshConfig<T>, event: TouchEvent) {
  let total = that.data.length//处理自定义情况list之外数据个数
  if (that.otherCount > 0) {
    total = that.otherCount + 1
    //list被嵌套到其他list面总个数=外部list其他item 数量 + 1（内部list）
  }
  //9-(8+3 = 11)-8
  Logger.error('touchMoveLoadMore',`touchMoveLoadMore....... = ${that.endIndex}-${total}`)
  if (that.endIndex === total - 1 || that.endIndex === total) {
    that.offsetY = event.touches[0].y - that.downY;
    if (Math.abs(that.offsetY) > (AppContext.get().getUIContext()?.vp2px(that.pullUpLoadHeight) ?? 0) / 2) {
      that.isCanLoadMore = true;
      that.isVisiblePullUpLoad = true;
      that.offsetY = -(AppContext.get().getUIContext()?.vp2px(that.pullUpLoadHeight) ?? 0) + that.offsetY * that.Y_OFF_SET_COEFFICIENT;
    }
  } else {
    Logger.error('touchMoveLoadMore','touchMoveLoadMore.......false')
  }
}

export function touchUpLoadMore<T>(that: RefreshConfig<T>,onLoadMore:() => void) {
  let self = that;
  // 全局 animateTo 自 API 18 废弃，改为走 AppContext 注入的主窗口 UIContext
  AppContext.get().getUIContext()?.animateTo({
    duration: that.ANIMATION_DURATION,
  }, () => {
    self.offsetY = 0;
  })
  if ((self.isCanLoadMore === true) && (self.hasMore === true)) {
    self.isLoading = true;
    self.currentPage++;
    // 短命去抖定时器，仍走 TimeModule 登记，应用级 clearAll 时一并释放
    TimeModule.setTimeoutOnce(() => {
      closeLoadMore(that);
      onLoadMore()
    }, that.DELAY_TIME);
  } else {
    closeLoadMore(self);
  }
}

export function closeLoadMore<T>(that: RefreshConfig<T>) {
  that.isCanLoadMore = false;
  that.isLoading = false;
  that.isVisiblePullUpLoad = false;
}