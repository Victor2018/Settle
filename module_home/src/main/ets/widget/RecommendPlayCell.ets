/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: RecommendPlayCell
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 首页推荐播放流单页：全屏视频播放 + 剧集信息与互动操作
 * -----------------------------------------------------------------
 */
import { Constants, DramaEntity, DramaItemInfo } from 'lib_core_model'
import { DramaShowUtil, lpx2fp, ToastUtils } from 'lib_common'
import dramaLocalStore from '../model/DramaLocalStore'
import { HOME_RECOMMEND_FOREGROUND_KEY, HOME_RECOMMEND_INDEX_KEY } from '../model/HomeRecommendState'
import DramaUiUtil from '../utils/DramaUiUtil'

@Component
export default struct RecommendPlayCell {
  private TAG = 'RecommendPlayCell'
  @Prop item: DramaItemInfo = new DramaItemInfo()
  /** 当前单元在推荐列表中的位置，创建后不变 */
  @Prop pageIndex: number = 0
  /** 推荐流当前页索引：与自身位置一致时处于当前页 */
  @StorageLink(HOME_RECOMMEND_INDEX_KEY) @Watch('onPlayStateChange') currentIndex: number = -1
  /** 推荐流是否处于前台可播放状态：切走子页、切走 Tab 或页面被覆盖时为 false */
  @StorageLink(HOME_RECOMMEND_FOREGROUND_KEY) @Watch('onPlayStateChange') foreground: boolean = false
  onPlayAll: (playPosition: number) => void = () => {
  }

  @State following: boolean = false
  @State liked: boolean = false
  @State purchased: boolean = false
  @State expanded: boolean = false
  @State playFailed: boolean = false
  private controller: VideoController = new VideoController()
  private playTime: number = 0
  private savedPosition: number = 0
  private pendingSeek: number = 0
  private prepared: boolean = false
  private seekApplied: boolean = false
  private lastSaveTime: number = -1

  aboutToAppear(): void {
    if (this.shouldPlay()) {
      this.activate()
    }
  }

  aboutToDisappear(): void {
    if (this.isCurrent()) {
      this.saveHistory()
    }
  }

  /** 是否为推荐流当前页 */
  private isCurrent(): boolean {
    return this.pageIndex === this.currentIndex
  }

  /** 当前页且推荐流处于前台时允许播放 */
  private shouldPlay(): boolean {
    return this.isCurrent() && this.foreground
  }

  onPlayStateChange(): void {
    if (this.shouldPlay()) {
      this.activate()
    } else if (this.isCurrent()) {
      this.pausePlay()
    } else {
      this.deactivate()
    }
  }

  /** 进入播放状态：校验视频资源、读取本地互动与进度并开始/恢复播放 */
  private activate(): void {
    this.playFailed = false
    if (this.videoUrl().length === 0) {
      ToastUtils.show('播放失败，无视频资源')
      return
    }
    this.loadLocalState()
    // 页面重新回到前台时视频仍处于挂载状态，直接恢复播放；首次挂载由 autoPlay 起播
    if (this.prepared) {
      this.controller.start()
    }
  }

  /** 滑动离开当前页：暂停播放、保存进度并释放当前视频挂载 */
  private deactivate(): void {
    if (this.prepared) {
      this.controller.pause()
    }
    this.saveHistory()
    this.prepared = false
    this.seekApplied = false
    this.pendingSeek = 0
  }

  /** 页面被遮挡 / 切走子页或 Tab：暂停播放并保存进度，保留视频挂载便于恢复 */
  private pausePlay(): void {
    if (this.prepared) {
      this.controller.pause()
    }
    this.saveHistory()
  }

  /** 读取本地互动状态与播放进度：刷新按钮状态、续播上次进度并记录观看历史 */
  private loadLocalState(): void {
    const id: number = this.item.data?.id ?? 0
    if (id <= 0) {
      return
    }
    dramaLocalStore.getById(id).then((entity: DramaEntity | undefined) => {
      this.following = entity?.isFollowing ?? false
      this.liked = entity?.isLiked ?? false
      this.purchased = entity?.isPurchased ?? false
      this.savedPosition = entity?.playPosition ?? 0
      if (!this.seekApplied && this.savedPosition > 0) {
        this.pendingSeek = this.savedPosition
        this.applyPendingSeek()
      }
      this.saveHistory()
    })
  }

  /** 视频准备完成后按待续播进度定位 */
  private applyPendingSeek(): void {
    if (this.prepared && !this.seekApplied && this.pendingSeek > 0) {
      this.seekApplied = true
      this.controller.setCurrentTime(this.pendingSeek)
    }
  }

  /** 当前播放进度：已产生播放进度时取实时值，否则保留本地已有进度 */
  private currentPlayPosition(): number {
    return this.playTime >= 1 ? Math.floor(this.playTime) : this.savedPosition
  }

  private saveHistory(): void {
    if ((this.item.data?.id ?? 0) <= 0) {
      return
    }
    dramaLocalStore.savePlayHistory(this.item, this.currentPlayPosition())
  }

  /** 播放过程中每 5 秒保存一次进度，避免频繁写盘 */
  private saveProgressIfNeeded(): void {
    const position: number = Math.floor(this.playTime)
    if (this.lastSaveTime < 0 || Math.abs(position - this.lastSaveTime) >= 5) {
      this.lastSaveTime = position
      this.saveHistory()
    }
  }

  private toggleFollowing(): void {
    dramaLocalStore.toggleFollowing(this.item).then((value: boolean) => {
      this.following = value
    })
  }

  private toggleLiked(): void {
    dramaLocalStore.toggleLiked(this.item).then((value: boolean) => {
      this.liked = value
    })
  }

  private togglePurchased(): void {
    dramaLocalStore.togglePurchased(this.item).then((value: boolean) => {
      this.purchased = value
    })
  }

  private videoUrl(): string {
    return DramaUiUtil.playUrlOf(this.item)
  }

  private coverSrc(): string | Resource {
    const url: string = DramaUiUtil.coverUrlOf(this.item)
    return url.length > 0 ? url : $r('app.media.img_placeholder_vertical')
  }

  private canPlay(): boolean {
    return this.isCurrent() && this.videoUrl().length > 0 && !this.playFailed
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      if (this.canPlay()) {
        Video({
          src: this.videoUrl(),
          controller: this.controller,
          currentProgressRate: 1.0
        })
          .width(Constants.FULL_PARENT)
          .height(Constants.FULL_PARENT)
          .objectFit(ImageFit.Cover)
          .controls(false)
          .autoPlay(true)
          .loop(true)
          .onPrepared(() => {
            this.prepared = true
            this.applyPendingSeek()
          })
          .onUpdate((event) => {
            this.playTime = event.time
            this.saveProgressIfNeeded()
          })
          .onError(() => {
            this.playFailed = true
            this.prepared = false
            ToastUtils.show('播放失败，无视频资源')
          })
      } else {
        Image(this.coverSrc())
          .width(Constants.FULL_PARENT)
          .height(Constants.FULL_PARENT)
          .objectFit(ImageFit.Cover)
          .backgroundColor($r('app.color.color_000000'))
      }

      Row() {
        Column() {
          Row() {
            Image(this.coverSrc())
              .width($r('app.string.lpx_80'))
              .height($r('app.string.lpx_100'))
              .objectFit(ImageFit.Cover)
              .borderRadius($r('app.string.lpx_8'))
              .backgroundColor($r('app.color.color_CCCCCC'))

            Column() {
              Text() {
                Span(DramaUiUtil.titleOf(this.item))
                  .fontSize(lpx2fp(32))
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.white'))
                ImageSpan($r('app.media.ic_right_white'))
                  .width($r('app.string.lpx_18'))
                  .height($r('app.string.lpx_33'))
                  .verticalAlign(ImageSpanAlignment.CENTER)
                  .margin({ left: $r('app.string.lpx_10') })
              }
              .width(Constants.FULL_PARENT)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

              Row() {
                Text() {
                  ImageSpan($r('app.media.ic_hot_fire'))
                    .width($r('app.string.lpx_24'))
                    .height($r('app.string.lpx_24'))
                    .verticalAlign(ImageSpanAlignment.CENTER)
                    .margin({ right: $r('app.string.lpx_6') })
                  Span(`热播榜TOP${DramaUiUtil.rankOf(this.item)}`)
                    .fontSize(lpx2fp(20))
                    .fontColor($r('app.color.white'))
                }
                .height($r('app.string.lpx_40'))
                .padding({
                  top: $r('app.string.lpx_8'),
                  bottom: $r('app.string.lpx_8'),
                  left: $r('app.string.lpx_10'),
                  right: $r('app.string.lpx_10')
                })
                .backgroundColor($r('app.color.color_33EEEEEE'))
                .borderRadius($r('app.string.lpx_8'))

                Text(DramaUiUtil.categoryOf(this.item))
                  .height($r('app.string.lpx_40'))
                  .padding({
                    top: $r('app.string.lpx_8'),
                    bottom: $r('app.string.lpx_8'),
                    left: $r('app.string.lpx_10'),
                    right: $r('app.string.lpx_10')
                  })
                  .backgroundColor($r('app.color.color_33EEEEEE'))
                  .borderRadius($r('app.string.lpx_8'))
                  .fontSize(lpx2fp(20))
                  .fontColor($r('app.color.white'))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .constraintSize({ maxWidth: $r('app.string.lpx_200') })
                  .margin({ left: $r('app.string.lpx_10') })
              }
            }
            .height($r('app.string.lpx_100'))
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ left: $r('app.string.lpx_20') })
          }
          .width($r('app.string.lpx_560'))
          .alignItems(VerticalAlign.Top)

          Text(this.item.data?.description ?? '')
            .width($r('app.string.lpx_560'))
            .fontSize(lpx2fp(28))
            .fontColor($r('app.color.white'))
            .maxLines(this.expanded ? 6 : 2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: $r('app.string.lpx_20') })
            .onClick(() => {
              this.expanded = !this.expanded
            })

          Text() {
            ImageSpan($r('app.media.ic_drama'))
              .width($r('app.string.lpx_40'))
              .height($r('app.string.lpx_40'))
              .verticalAlign(ImageSpanAlignment.CENTER)
            Span(` 免费看全集·全${DramaUiUtil.episodeCountOf(this.item)}集 `)
              .fontSize(lpx2fp(32))
              .fontColor($r('app.color.white'))
            ImageSpan($r('app.media.ic_view_all_drama_down'))
              .width($r('app.string.lpx_42'))
              .height($r('app.string.lpx_42'))
              .verticalAlign(ImageSpanAlignment.CENTER)
          }
          .width($r('app.string.lpx_560'))
          .height($r('app.string.lpx_80'))
          .padding({
            top: $r('app.string.lpx_18'),
            bottom: $r('app.string.lpx_18'),
            left: $r('app.string.lpx_20'),
            right: $r('app.string.lpx_20')
          })
          .backgroundColor($r('app.color.color_33EEEEEE'))
          .borderRadius($r('app.string.lpx_12'))
          .textAlign(TextAlign.Center)
          .margin({ top: $r('app.string.lpx_20') })
          .onClick(() => {
            this.onPlayAll(this.currentPlayPosition())
          })
        }
        .width($r('app.string.lpx_560'))
        .alignItems(HorizontalAlign.Start)

        Blank()

        Column() {
          Column() {
            Image(this.following ? $r('app.media.ic_fav_focus') : $r('app.media.ic_fav_normal'))
              .width($r('app.string.lpx_60'))
              .height($r('app.string.lpx_60'))
              .objectFit(ImageFit.Contain)
            Text(DramaShowUtil.formatPopularityNumber(this.item.data?.consumption?.shareCount))
              .fontSize(lpx2fp(32))
              .fontColor($r('app.color.white'))
              .margin({ top: $r('app.string.lpx_6') })
          }
          .onClick(() => {
            this.toggleFollowing()
          })

          Column() {
            Image(this.liked ? $r('app.media.ic_collect_focus') : $r('app.media.ic_collect_normal'))
              .width($r('app.string.lpx_60'))
              .height($r('app.string.lpx_60'))
              .objectFit(ImageFit.Contain)
            Text(DramaShowUtil.formatPopularityNumber(this.item.data?.consumption?.replyCount))
              .fontSize(lpx2fp(32))
              .fontColor($r('app.color.white'))
              .margin({ top: $r('app.string.lpx_6') })
          }
          .margin({ top: $r('app.string.lpx_40') })
          .onClick(() => {
            this.toggleLiked()
          })

          Column() {
            Image($r('app.media.ic_share'))
              .width($r('app.string.lpx_60'))
              .height($r('app.string.lpx_60'))
              .objectFit(ImageFit.Contain)
            Text(DramaShowUtil.formatPopularityNumber(this.item.data?.consumption?.shareCount))
              .fontSize(lpx2fp(32))
              .fontColor($r('app.color.white'))
              .margin({ top: $r('app.string.lpx_6') })
          }
          .margin({ top: $r('app.string.lpx_40') })
          .onClick(() => {
            this.togglePurchased()
          })
        }
        .alignItems(HorizontalAlign.Center)
      }
      .width(Constants.FULL_PARENT)
      .padding({
        left: $r('app.string.lpx_20'),
        right: $r('app.string.lpx_30'),
        bottom: $r('app.string.lpx_40')
      })
      .alignItems(VerticalAlign.Bottom)
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.color_000000'))
  }
}
