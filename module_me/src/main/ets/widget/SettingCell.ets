/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SettingCell
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 设置类页面通用行：左侧标题、右侧值文案与右箭头；
 *              退出登录等整行按钮通过 titleCenter / titleColor / titleFontSize 复用
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { lpx2fp } from 'lib_common'

@Component
export default struct SettingCell {
  /** 左侧标题 */
  @Prop title: string = ''
  /** 箭头左侧的值文案（账号 / 缓存大小），空串不渲染 */
  @Prop note: string = ''
  /** 是否显示右侧箭头 */
  @Prop arrow: boolean = true
  /** 标题颜色 */
  @Prop titleColor: Resource = $r('app.color.color_333333')
  /** 标题是否居中：整行按钮用 */
  @Prop titleCenter: boolean = false
  /** 标题字号（设计稿 lpx），默认 28 */
  @Prop titleFontSize: number = 28
  /** 整行点击回调（避开组件基类的 onClick 属性名） */
  onCellClick: () => void = () => {
  }

  build() {
    Row() {
      Text(this.title)
        .layoutWeight(1)
        .fontSize(lpx2fp(this.titleFontSize))
        .fontColor(this.titleColor)
        .textAlign(this.titleCenter ? TextAlign.Center : TextAlign.Start)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      if (this.note.length > 0) {
        Text(this.note)
          .fontSize(lpx2fp(24))
          .fontColor($r('app.color.color_777777'))
          .maxLines(1)
          .margin({ left: $r('app.string.lpx_20') })
      }

      if (this.arrow) {
        Image($r('app.media.ic_right'))
          .width($r('app.string.lpx_19'))
          .height($r('app.string.lpx_34'))
          .objectFit(ImageFit.Contain)
          .margin({ left: $r('app.string.lpx_20') })
      }
    }
    .width(Constants.FULL_PARENT)
    .height($r('app.string.lpx_104'))
    .padding({
      left: $r('app.string.lpx_32'),
      right: $r('app.string.lpx_32')
    })
    .alignItems(VerticalAlign.Center)
    .backgroundColor($r('app.color.white'))
    .stateStyles({
      normal: {
        .backgroundColor($r('app.color.white'))
      },
      pressed: {
        .backgroundColor($r('app.color.color_F5F5F5'))
      }
    })
    .onClick(() => {
      this.onCellClick()
    })
  }
}
