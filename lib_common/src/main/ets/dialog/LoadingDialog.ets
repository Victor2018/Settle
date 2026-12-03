/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: LoadingDialog
 * Author: Victor
 * Date: 2022/12/8 15:14
 * Description: 加载中弹窗
 * -----------------------------------------------------------------
 */
import { lpx2fp } from '../utils/DesignShow'
import DialogHolder from '../utils/DialogHolder'

/** 加载框参数：只有一行提示文案，不传走默认文案 */
export class LoadingDialogParams {
  hint?: ResourceStr

  constructor(hint?: ResourceStr) {
    this.hint = hint
  }
}

/** 加载框内容 */
@Component
struct LoadingDialogContent {
  params: LoadingDialogParams = new LoadingDialogParams()

  build() {
    Column() {
      LoadingProgress()
        .width($r('app.string.lpx_160'))
        .height($r('app.string.lpx_160'))
        .color($r('app.color.white'))

      Text(this.params.hint ?? $r('app.string.loading'))
        .fontSize(lpx2fp(28))
        .fontColor($r('app.color.white'))
    }
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.color_B3000000'))
    .borderRadius($r('app.string.lpx_20'))
    .padding({
      top: $r('app.string.lpx_10'),
      bottom: $r('app.string.lpx_30'),
      left: $r('app.string.lpx_30'),
      right: $r('app.string.lpx_30'),
    })
  }
}

@Builder
function LoadingDialogBuilder(params: LoadingDialogParams) {
  LoadingDialogContent({ params: params })
}

// 打开、层级与节点释放都交给通用 DialogHolder；默认参数一起注入，页面照旧 LoadingDialog.show()
const loadingDialog = new DialogHolder<LoadingDialogParams>(wrapBuilder(LoadingDialogBuilder),
  new LoadingDialogParams())
export default loadingDialog