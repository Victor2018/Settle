/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PlayPage
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 播放页：竖向整屏滑动播放、顶部浮动操作栏、选集 / 倍速 / 设置弹窗
 * -----------------------------------------------------------------
 */
import { Constants, DramaItemInfo, PlayPageParams, RouteContracts, RouterModule } from 'lib_core_model'
import { DialogShowOptions, lpx2fp, NavigationUtils, ToastUtils, ToolBar } from 'lib_common'
import PlayDetailCell from '../widget/PlayDetailCell'
import PlaySloganBar from '../widget/PlaySloganBar'
import EpisodesSelectDialog, { EpisodesSelectDialogParams } from '../dialog/EpisodesSelectDialog'
import SpeedSelectDialog, { SpeedSelectDialogParams } from '../dialog/SpeedSelectDialog'
import PlaySettingsDialog, { PlaySettingsDialogParams } from '../dialog/PlaySettingsDialog'
import dramaLocalStore from '../model/DramaLocalStore'
import DramaUiUtil from '../utils/DramaUiUtil'

@Builder
export function PlayPageBuilder(name: string, param: Object) {
  PlayPage()
}

@Component
export struct PlayPage {
  navPathStack = RouterModule.get().navStack
  private TAG = 'PlayPage'
  private readonly mNavDestinationId: string = 'play_nav_destination'
  @State items: DramaItemInfo[] = []
  @State currentPosition: number = 0
  @State fullScreen: boolean = false
  @State speedText: string = '1.0X'
  @State speedValue: number = 1.0
  private initialPosition: number = 0
  private initialPlayPosition: number = 0
  private currentTime: number = 0
  private swiperController: SwiperController = new SwiperController()

  /** 弹窗统一挂到本页层级，底部对齐、点击遮罩关闭 */
  private dialogOptions(): DialogShowOptions {
    return {
      uiContext: this.getUIContext(),
      ownerNavId: this.mNavDestinationId,
      alignment: DialogAlignment.Bottom,
      autoCancel: true
    }
  }

  private checkInitialPlayable(): void {
    const item: DramaItemInfo | undefined = this.items[this.currentPosition]
    if (!item || DramaUiUtil.playUrlOf(item).length === 0) {
      ToastUtils.show('播放失败，无视频资源')
      NavigationUtils.back()
    }
  }

  private onEpisodeChange(index: number): void {
    if (index < 0 || index >= this.items.length || index === this.currentPosition) {
      return
    }
    this.saveCurrentProgress()
    this.currentPosition = index
    this.currentTime = 0
    const item: DramaItemInfo = this.items[index]
    if (DramaUiUtil.playUrlOf(item).length === 0) {
      ToastUtils.show('播放失败，无视频资源')
      NavigationUtils.back()
    }
  }

  private selectEpisode(index: number): void {
    if (index < 0 || index >= this.items.length || index === this.currentPosition) {
      return
    }
    this.saveCurrentProgress()
    this.swiperController.changeIndex(index, true)
  }

  private saveCurrentProgress(): void {
    const item: DramaItemInfo | undefined = this.items[this.currentPosition]
    if (!item) {
      return
    }
    dramaLocalStore.savePlayHistory(item, Math.floor(this.currentTime))
  }

  private openEpisodes(): void {
    const item: DramaItemInfo | undefined = this.items[this.currentPosition]
    if (!item) {
      return
    }
    EpisodesSelectDialog.show(new EpisodesSelectDialogParams(item, this.currentPosition, (position: number) => {
      this.selectEpisode(position)
    }), this.dialogOptions())
  }

  private openSpeedDialog(): void {
    SpeedSelectDialog.show(new SpeedSelectDialogParams(this.speedText, (speed: string) => {
      this.speedText = speed
      this.speedValue = Number.parseFloat(speed)
    }), this.dialogOptions())
  }

  private openSettingsDialog(): void {
    PlaySettingsDialog.show(new PlaySettingsDialogParams(), this.dialogOptions())
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.Top }) {
        Column() {
          Swiper(this.swiperController) {
            ForEach(this.items, (item: DramaItemInfo, index: number) => {
              PlayDetailCell({
                item: item,
                episodeIndex: index,
                totalCount: this.items.length,
                active: this.currentPosition === index,
                speed: this.speedValue,
                fullScreen: this.fullScreen,
                startPosition: index === this.initialPosition ? this.initialPlayPosition : 0,
                onProgress: (seconds: number) => {
                  if (index === this.currentPosition) {
                    this.currentTime = seconds
                  }
                },
                onOpenEpisodes: () => {
                  this.openEpisodes()
                }
              })
            }, (item: DramaItemInfo, index?: number) => `${item.data?.id ?? 0}_${index}`)
          }
          .vertical(true)
          .index(this.currentPosition)
          .indicator(false)
          .loop(false)
          .cachedCount(1)
          .duration(300)
          .onChange((index: number) => {
            this.onEpisodeChange(index)
          })
          .layoutWeight(1)
          .width(Constants.FULL_PARENT)

          PlaySloganBar()
        }
        .width(Constants.FULL_PARENT)
        .height(Constants.FULL_PARENT)
        .backgroundColor($r('app.color.color_000000'))

        Column() {
          ToolBar({
            title: `第${this.currentPosition + 1}集`,
            titleFontColor: $r('app.color.white'),
            titleBackgroundColor: $r('app.color.transparent'),
            titleBackWhite: true,
            shadowColor: $r('app.color.transparent'),
            titleActionsEnabled: true
          }) {
            this.HeaderActions()
          }
        }
        .width(Constants.FULL_PARENT)
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [[$r('app.color.color_66000000'), 0.0], [$r('app.color.transparent'), 1.0]]
        })
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .backgroundColor($r('app.color.color_000000'))
    }
    .id(this.mNavDestinationId)
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack
      const params: PlayPageParams = RouterModule.get().paramOf(context, RouteContracts.PlayPage) ?? new PlayPageParams()
      this.items = params.data ?? []
      const position: number = params.position ?? 0
      this.initialPosition = Math.max(0, Math.min(position, this.items.length - 1))
      this.initialPlayPosition = params.playPosition ?? 0
      this.currentPosition = this.initialPosition
      this.currentTime = this.initialPlayPosition
      this.checkInitialPlayable()
    })
    .onBackPressed(() => {
      this.saveCurrentProgress()
      return false
    })
    .onHidden(() => {
      this.saveCurrentProgress()
    })
  }

  /** 顶部右侧操作区：全屏切换、倍速、更多设置 */
  @Builder
  HeaderActions() {
    Row() {
      Image(this.fullScreen ? $r('app.media.ic_play_normal_screen') : $r('app.media.ic_play_full_screen'))
        .width($r('app.string.lpx_68'))
        .height($r('app.string.lpx_68'))
        .padding($r('app.string.lpx_10'))
        .objectFit(ImageFit.Contain)
        .onClick(() => {
          this.fullScreen = !this.fullScreen
        })

      Text() {
        ImageSpan($r('app.media.ic_play_speed'))
          .width($r('app.string.lpx_36'))
          .height($r('app.string.lpx_36'))
          .verticalAlign(ImageSpanAlignment.CENTER)
        Span(` ${this.speedText}`)
          .fontSize(lpx2fp(28))
          .fontColor($r('app.color.white'))
      }
      .padding($r('app.string.lpx_10'))
      .margin({ left: $r('app.string.lpx_12') })
      .onClick(() => {
        this.openSpeedDialog()
      })

      Image($r('app.media.ic_play_setting_more'))
        .width($r('app.string.lpx_68'))
        .height($r('app.string.lpx_68'))
        .padding($r('app.string.lpx_10'))
        .objectFit(ImageFit.Contain)
        .margin({ left: $r('app.string.lpx_12') })
        .onClick(() => {
          this.openSettingsDialog()
        })
    }
    .height($r('app.string.lpx_118'))
    .padding({ right: $r('app.string.lpx_22') })
    .alignItems(VerticalAlign.Center)
  }
}
