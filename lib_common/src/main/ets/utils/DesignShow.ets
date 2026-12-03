/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DesignShow
 * Author: Victor
 * Date: 2023/11/17 14:53
 * Description: 设计稿尺寸换算工具（lpx / vp / fp / px）
 * -----------------------------------------------------------------
 */
import display from '@ohos.display'
import AppContext from './AppContext';

class DesignShow {

  PHONE_DESIGN_WIDTH: number = 750

  DESIGN_WIDTH: number = 360;
  DESIGN_HEIGHT: number = 780;

  vp(desginPx: number): number {
    let vp = desginPx
    try {
      vp = this.transDesignVp(desginPx,this.getPhoneSwVp(),this.PHONE_DESIGN_WIDTH)
    } catch (exception) {
      console.error('Failed to obtain the default display object. Code: ' + JSON.stringify(exception));
    }
    return vp
  }

  transDesignVp(pxValue: number, sw: number,designWidth: number): number {
    let dpValue = (pxValue / designWidth) * sw;
    return Number(dpValue.toFixed(2));
  }

  getPhoneSwVp (): number {
    let displayClass = display.getDefaultDisplaySync()
    const uiCtx = AppContext.get().getUIContext()
    return Math.min(uiCtx?.px2vp(displayClass.width) ?? 0, uiCtx?.px2vp(displayClass.height) ?? 0)
  }

  adaptDimension(value: number): number {
    let deviceDisplay = display.getDefaultDisplaySync()
    let widthScale = deviceDisplay.width / this.DESIGN_WIDTH;
    let virtualHeight = widthScale * this.DESIGN_HEIGHT;
    let designDim = Math.sqrt(this.DESIGN_WIDTH * this.DESIGN_WIDTH + this.DESIGN_HEIGHT * this.DESIGN_HEIGHT);
    let virtualDim = Math.sqrt(deviceDisplay.width * deviceDisplay.width + virtualHeight * virtualHeight);
    return virtualDim * value / designDim;
  }

  fp(desginPx: number): number  {
    return AppContext.get().getUIContext()?.px2fp(this.adaptDimension(desginPx)) ?? 0
  }
  getFp(value: Resource): number  {
    // 上下文必须在使用时取：模块加载时 EntryAbility 可能尚未注入，提前捕获会永远拿到 undefined
    const beforeVp = AppContext.get().getAbilityContext()?.resourceManager.getNumber(value.id) ?? 0
    return AppContext.get().getUIContext()?.px2fp(this.adaptDimension(beforeVp)) ?? 0
  }

  getVp2(desginPx: number): number  {
    return AppContext.get().getUIContext()?.px2vp(this.adaptDimension(desginPx)) ?? 0
  }
  getVp(value: Resource): number  {
    // 同上：按需获取，避免模块初始化时序导致 context 恒为 undefined
    const beforeVp = AppContext.get().getAbilityContext()?.resourceManager.getNumber(value.id) ?? 0
    return AppContext.get().getUIContext()?.px2vp(this.adaptDimension(beforeVp)) ?? 0
  }
  getPx(desginPx: number): number  {
    return this.adaptDimension(desginPx)
  }

}

export function lpx2vp(lpx: number): number {
  const uiCtx = AppContext.get().getUIContext()
  return uiCtx?.px2vp(uiCtx?.lpx2px(lpx) ?? 0) ?? 0
}

export function vp2lpx(vp: number): number {
  const uiCtx = AppContext.get().getUIContext()
  return uiCtx?.px2lpx(uiCtx?.vp2px(vp) ?? 0) ?? 0
}

export function lpx2fp(lpx: number): number {
  const uiCtx = AppContext.get().getUIContext()
  return uiCtx?.px2fp(uiCtx?.lpx2px(lpx) ?? 0) ?? 0
}

export function lpx2px(lpx: number): number {
  const uiCtx = AppContext.get().getUIContext()
  return uiCtx?.lpx2px(lpx) ?? 0
}
export function px2lpx(lpx: number): number {
  const uiCtx = AppContext.get().getUIContext()
  return uiCtx?.px2lpx(lpx) ?? 0
}



export default new DesignShow()