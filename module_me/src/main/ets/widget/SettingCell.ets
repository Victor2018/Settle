/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SettingCell
 * Author: Victor
 * Date: 2026/11/30 18:20
 * Description: 设置页行组件：标题 + 可选副标题 / 右侧值 / 右侧箭头，
 *              退出登录这类整行按钮用 titleCenter + titleColor 复用同一组件；
 *              箭头用设计稿导出的 ic_arrow_right（本模块 media），不复用返回图标；
 *              文本不写 lineHeight，行高按 (设计行高 - 字号) / 2 换算成上下 padding
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { lpx2fp } from 'lib_common'

@Component
export default struct SettingCell {
  /** 左侧标题 */
  @Prop title: string = ''
  /** 标题下方副标题（支付密码管理等两行样式），空串不渲染 */
  @Prop description?: string = ''
  /** 箭头左侧的值（清除缓存的 230.8MB），空串不渲染 */
  @Prop note?: string = ''
  /** 是否显示右侧箭头 */
  @Prop arrow: boolean = false
  /** 标题颜色：退出登录用品牌色 */
  @Prop titleColor?: Resource = $r('app.color.color_1A1A1A')
  /** 标题是否居中：整行按钮（退出登录）用 true */
  @Prop titleCenter: boolean = false
  /** 整行点击回调（不能叫 onClick：与组件的 onClick 属性重名会编译报错） */
  onCellClick: () => void = () => {
  }

  build() {
    Row() {
      Column({ space: $r('app.string.lpx_4') }) {
        Text(this.title)
          .width(Constants.FULL_PARENT)
          .fontSize(lpx2fp(28))
          .padding({ top: $r('app.string.lpx_8'), bottom: $r('app.string.lpx_8') }) // 行高 22 → (22-14)/2
          .fontColor(this.titleColor)
          .fontWeight(FontWeight.Regular)
          .textAlign(this.titleCenter ? TextAlign.Center : TextAlign.Start)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        if ((this.description ?? '').length > 0) {
          Text(this.description)
            .width(Constants.FULL_PARENT)
            .fontSize(lpx2fp(24))
            .padding({ top: $r('app.string.lpx_8'), bottom: $r('app.string.lpx_8') }) // 行高 20 → (20-12)/2
            .fontColor($r('app.color.color_8B8D98'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .layoutWeight(1)
      .alignItems(this.titleCenter ? HorizontalAlign.Center : HorizontalAlign.Start)

      if ((this.note ?? '').length > 0) {
        Text(this.note)
          .fontSize(lpx2fp(28))
          .padding({ top: $r('app.string.lpx_8'), bottom: $r('app.string.lpx_8') }) // 行高 22 → (22-14)/2
          .fontColor($r('app.color.color_8B8D98'))
          .maxLines(1)
          .margin({ left: $r('app.string.lpx_24') })
      }

      // 箭头用设计稿导出的 ic_arrow_right（18×18 设计稿 @3x 导出），不复用返回图标
      if (this.arrow) {
        Image($r('app.media.ic_arrow_right'))
          .width($r('app.string.lpx_36'))
          .height($r('app.string.lpx_36'))
          .objectFit(ImageFit.Contain)
          .margin({ left: $r('app.string.lpx_12') })
      }
    }
    .width(Constants.FULL_PARENT)
    .padding({
      left: $r('app.string.lpx_32'),
      right: $r('app.string.lpx_32'),
      top: $r('app.string.lpx_28'),
      bottom: $r('app.string.lpx_28')
    })
    .alignItems(VerticalAlign.Center)
    .backgroundColor($r('app.color.white'))
    .stateStyles({
      normal: {
        .backgroundColor($r('app.color.white'))
      },
      pressed: {
        .backgroundColor($r('app.color.color_F0F0F3'))
      }
    })
    .onClick(() => {
      this.onCellClick()
    })
  }
}
