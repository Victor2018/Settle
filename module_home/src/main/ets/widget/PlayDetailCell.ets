/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PlayDetailCell
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 播放页单集内容：全屏视频播放、剧集标题与简介、互动操作与选集入口
 * -----------------------------------------------------------------
 */
import { Constants, DramaEntity, DramaItemInfo } from 'lib_core_model'
import { DramaShowUtil, lpx2fp } from 'lib_common'
import dramaLocalStore from '../model/DramaLocalStore'
import DramaUiUtil from '../utils/DramaUiUtil'

@Component
export default struct PlayDetailCell {
  private TAG = 'PlayDetailCell'
  @Prop item: DramaItemInfo = new DramaItemInfo()
  @Prop episodeIndex: number = 0
  @Prop totalCount: number = 0
  @Prop @Watch('onActiveChange') active: boolean = false
  @Prop speed: number = 1.0
  @Prop fullScreen: boolean = false
  /** 首次进入时续播的进度（秒），0 表示从头播放 */
  @Prop startPosition: number = 0
  onProgress: (seconds: number) => void = () => {
  }
  onOpenEpisodes: () => void = () => {
  }

  @State following: boolean = false
  @State liked: boolean = false
  @State purchased: boolean = false
  @State expanded: boolean = false
  @State playFailed: boolean = false
  private controller: VideoController = new VideoController()
  private playTime: number = 0
  private seekApplied: boolean = false

  aboutToAppear(): void {
    if (this.active) {
      this.activate()
    }
  }

  onActiveChange(): void {
    if (this.active) {
      this.activate()
    } else {
      this.deactivate()
    }
  }

  /** 切到当前集：校验视频资源、读取互动状态、记录历史并续播 */
  private activate(): void {
    this.playFailed = false
    if (!this.seekApplied) {
      this.playTime = this.startPosition
    }
    if (DramaUiUtil.playUrlOf(this.item).length === 0) {
      return
    }
    this.loadLocalState()
    this.saveHistory()
  }

  /** 离开当前集：暂停播放并保存进度 */
  private deactivate(): void {
    this.controller.pause()
    this.saveHistory()
  }

  private loadLocalState(): void {
    const id: number = this.item.data?.id ?? 0
    if (id <= 0) {
      return
    }
    dramaLocalStore.getById(id).then((entity: DramaEntity | undefined) => {
      this.following = entity?.isFollowing ?? false
      this.liked = entity?.isLiked ?? false
      this.purchased = entity?.isPurchased ?? false
    })
  }

  private saveHistory(): void {
    if ((this.item.data?.id ?? 0) <= 0) {
      return
    }
    dramaLocalStore.savePlayHistory(this.item, this.playTime)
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
    return this.active && this.videoUrl().length > 0 && !this.playFailed
  }

  private descText(): string {
    const intro: string = this.item.data?.description ?? ''
    return `第${this.episodeIndex + 1}集·共${this.totalCount}集｜${intro}`
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      if (this.canPlay()) {
        Video({
          src: this.videoUrl(),
          controller: this.controller,
          currentProgressRate: this.speed
        })
          .width(Constants.FULL_PARENT)
          .height(Constants.FULL_PARENT)
          .objectFit(ImageFit.Cover)
          .controls(false)
          .autoPlay(true)
          .loop(true)
          .onPrepared(() => {
            if (this.playTime > 0) {
              this.seekApplied = true
              this.controller.setCurrentTime(this.playTime)
            }
          })
          .onUpdate((event) => {
            this.playTime = event.time
            this.onProgress(event.time)
          })
          .onError(() => {
            this.playFailed = true
          })
      } else {
        Image(this.coverSrc())
          .width(Constants.FULL_PARENT)
          .height(Constants.FULL_PARENT)
          .objectFit(ImageFit.Cover)
          .backgroundColor($r('app.color.color_000000'))
      }

      if (!this.fullScreen) {
        Row() {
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
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ bottom: $r('app.string.lpx_10') })

            Text(this.descText())
              .width($r('app.string.lpx_560'))
              .fontSize(lpx2fp(28))
              .fontColor($r('app.color.white'))
              .maxLines(this.expanded ? 5 : 2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .onClick(() => {
                this.expanded = !this.expanded
              })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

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

            Text('选集')
              .margin({ top: $r('app.string.lpx_20') })
              .padding({
                left: $r('app.string.lpx_30'),
                right: $r('app.string.lpx_30'),
                top: $r('app.string.lpx_12'),
                bottom: $r('app.string.lpx_12')
              })
              .backgroundColor($r('app.color.color_33EEEEEE'))
              .borderRadius($r('app.string.lpx_12'))
              .fontSize(lpx2fp(28))
              .fontColor($r('app.color.white'))
              .onClick(() => {
                this.onOpenEpisodes()
              })
          }
          .alignItems(HorizontalAlign.Center)
        }
        .width(Constants.FULL_PARENT)
        .padding({
          left: $r('app.string.lpx_20'),
          right: $r('app.string.lpx_20'),
          bottom: $r('app.string.lpx_40')
        })
        .alignItems(VerticalAlign.Bottom)
      }
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.color_000000'))
  }
}
