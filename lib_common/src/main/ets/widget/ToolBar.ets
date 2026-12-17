/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: ToolBar
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 通用标题栏：返回键、标题文案与右侧动作按钮
 * -----------------------------------------------------------------
 */

import { Constants } from 'lib_core_model'
import { lpx2fp } from '../utils/DesignShow'
import NavigationUtils from '../utils/NavigationUtils'

@Preview
@Component
export struct ToolBar {
  @State title?: string = ''
  @State titleFontColor?: Resource = $r('app.color.color_333333')
  @State titleBackgroundColor?: Resource = $r('app.color.white')
  @State titleBackIcon?: Resource | null = $r('app.media.ic_back_black')
  /** 深色背景下使用白色返回图标 */
  @State titleBackWhite: boolean = false
  @State titleActionIcon?: Resource = $r('app.color.transparent')
  @State titleBackEnable: boolean = true
  @State shadowColor?: Resource = $r('app.color.color_1400001E')
  titleActionClick: () => void = () => {
  }
  /**
   * 右侧自定义动作区：需要放多个动作按钮时置 titleActionsEnabled 为 true 并用尾随闭包传入，
   * 不传时保持单动作按钮的默认形态
   */
  @BuilderParam titleActions: () => void = this.EmptyActions
  @State titleActionsEnabled: boolean = false

  @Builder
  EmptyActions() {
  }

  build() {
    Row() {
      Image(this.titleBackWhite ? $r('app.media.ic_back_white') : this.titleBackIcon)
        .width($r('app.string.lpx_48'))
        .height($r('app.string.lpx_48'))
        .objectFit(ImageFit.Contain)
        .margin({ left: $r('app.string.lpx_32') })
        .onClick(() => {
          if (this.titleBackEnable) {
            NavigationUtils.back()
          }
        })

      Text(this.title)
        .layoutWeight(1)
        .height($r('app.string.lpx_118'))
        .fontSize(lpx2fp(36))
        .fontColor(this.titleFontColor)
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)

      if (this.titleActionsEnabled) {
        this.titleActions()
      } else {
        Image(this.titleActionIcon)
          .width($r('app.string.lpx_48'))
          .height($r('app.string.lpx_48'))
          .objectFit(ImageFit.Contain)
          .margin({ right: $r('app.string.lpx_32') })
          .onClick(() => {
            this.titleActionClick()
          })
      }
    }
    .expandSafeArea([SafeAreaType.KEYBOARD]) // 配置键盘弹出安全区域
    .width(Constants.FULL_PARENT)
    .backgroundColor(this.titleBackgroundColor)
    .padding({ top: $r('app.string.lpx_80') })
    .shadow({
      radius: 5,
      color: this.shadowColor,
      offsetX: 5,
      offsetY: 5
    })
    .zIndex(1)
  }
}