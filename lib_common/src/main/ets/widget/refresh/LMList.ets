/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: LMList
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 刷新体系：列表容器，组合下拉刷新、上拉加载与空态 / 失败 / 到底视图
 * -----------------------------------------------------------------
 */

import { Constants } from 'lib_core_model'
import LoadMoreLayout from './LoadMoreLayout';
import RefreshHeader from './RefreshHeader';
import { PageState } from './PageState';
import LoadEndLayout from './LoadEndLayout';
import RefreshLoading from './RefreshLoading';
import { RefreshLayoutPrams } from './RefreshLayoutPrams';
import RefreshConfig from './RefreshConfig';
import { listTouchEvent } from './PullDownRefresh';
import EmptyLayout from './EmptyLayout';
import { RefreshState } from './RefreshState';
import LoadFailedLayout from './LoadFailedLayout';


@Component
export default struct LMList {
  private TAG = 'LMList'
  private showScrollBar: boolean = false
  @Link refreshConfig: RefreshConfig<object>

  @BuilderParam itemLayout: (data:object,index: number) => void;
  @BuilderParam emptyLayout: () => void;
  @BuilderParam loadEndLayout: () => void;
  /** 列表头（跟随列表滚动）；不传时渲染空占位 */
  @BuilderParam headerLayout: () => void = this.EmptyHeader;

  @Builder
  EmptyHeader() {
  }

  private onRefresh: () => void = () =>{};
  private onLoadMore: () => void = () =>{};

  /** 外部滚动控制器：需要 scrollToIndex / scrollEdge 的页面传入，不传用内部实例 */
  private listScroller: Scroller | undefined = undefined
  /** 可见区间变化回调（start/end 含顶部 RefreshHeader，start=0 即列表顶部） */
  private onScrollIndexChange: (start: number, end: number) => void = () => {};
  private innerScroller: Scroller = new Scroller()

  build() {
    Column() {
      if (this.refreshConfig.pageState === PageState.Success) {
        this.ListLayout()
      } else if (this.refreshConfig.pageState === PageState.Loading) {
        this.LoadingLayout()
      } else {
        LoadFailedLayout({
          onRetry: () => {
            this.refreshConfig.pageState === PageState.Loading
            this.onRefresh()
          }
        })
      }
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
    .justifyContent(FlexAlign.Center)
    .onTouch((event: TouchEvent | undefined) => {
      if (event) {
        if (this.refreshConfig.pageState === PageState.Success) {
          listTouchEvent(this.refreshConfig, event,
            () => {
              this.onRefresh()
            },
            () => {
              this.onLoadMore()
            },
          );
        }
      }
    })
  }

  @Builder ListLayout() {
    List({ scroller: this.listScroller ?? this.innerScroller }) {
      ListItem() {
        RefreshHeader({
          refreshLayoutPrams: new RefreshLayoutPrams(
            this.refreshConfig.isVisiblePullDown,
            this.refreshConfig.pullDownRefreshImage,
            this.refreshConfig.pullDownRefreshText,
            this.refreshConfig.pullDownRefreshHeight,
            this.refreshConfig.refreshState)
        })
      }

      ListItem() {
        this.headerLayout()
      }

      ForEach(this.refreshConfig.data, (item: object, index: number) => {
        ListItem() {
          this.itemLayout(item, index)
        }
      }, (item: string, index?: number) => JSON.stringify(item) + index)

      if (this.refreshConfig.data.length > 0) {
        ListItem() {
          if (this.refreshConfig.hasMore) {
            LoadMoreLayout({
              refreshLayoutPrams: new RefreshLayoutPrams(
                this.refreshConfig.isVisiblePullUpLoad,
                this.refreshConfig.pullUpLoadImage,
                this.refreshConfig.pullUpLoadText,
                this.refreshConfig.pullUpLoadHeight)
            })
          } else {
            if (this.loadEndLayout != null) {
              this.loadEndLayout()
            } else {
              LoadEndLayout()
            }
          }
        }
      } else {
        if (this.emptyLayout != null) {
          this.emptyLayout()
        } else {
          EmptyLayout()
        }
      }
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
    .cachedCount(Constants.PAGE_SIZE)
    .scrollBar(this.showScrollBar ? BarState.Auto : BarState.Off)
    // 去掉回弹效果
    .edgeEffect(EdgeEffect.None)
    .offset({ x: 0, y: `${this.refreshConfig.offsetY < 0 ? 0 : this.refreshConfig.offsetY}px` })
    .onScrollIndex((start: number, end: number) => {
      // Listen to the first index of the current list.
      this.refreshConfig.startIndex = start;
      this.refreshConfig.endIndex = end;
      this.onScrollIndexChange(start, end)
    })
  }

  @Builder LoadingLayout() {
    RefreshLoading({
      refreshLayoutPrams: new RefreshLayoutPrams(
        true,
        $r('app.media.ic_pull_up_load'),
        $r('app.string.pull_up_load_text'),
        this.refreshConfig.pullDownRefreshHeight,
        RefreshState.Refreshing)
    })
  }
}