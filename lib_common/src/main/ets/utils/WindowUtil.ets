/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: WindowUtil
 * Author: Victor
 * Date: 2026/11/18 13:41
 * Description: 窗口工具：窗口阶段、横竖屏、全屏与系统栏控制
 * -----------------------------------------------------------------
 */

import { window } from '@kit.ArkUI';
import { deviceInfo } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';
import { resourceManager } from '@kit.LocalizationKit';
import { Logger } from 'lib_core_model'
import AppContext from './AppContext'

export const WINDOW_UTIL: string = 'windowUtil';
export const DEVICE_TYPES: string[] = ['2in1', 'tablet', 'phone'];

@Observed
export class WindowUtil {
  private windowStage?: window.WindowStage;
  private mainWindowClass?: window.Window;

  static getInstance(): WindowUtil | undefined {
    if (!AppStorage.get<WindowUtil>(WINDOW_UTIL)) {
      AppStorage.setOrCreate(WINDOW_UTIL, new WindowUtil());
    } else {
      Logger.info(`AppStorage does not have windowUtil`);
    }
    return AppStorage.get<WindowUtil>(WINDOW_UTIL);
  }

  setWindowStage(windowStage: window.WindowStage): void {
    this.windowStage = windowStage;
  }

  setMainWindowPortrait(): void {
    if (this.windowStage === undefined) {
      Logger.error(`WindowStage is undefined`);
      return;
    }
    // Obtain the main window of the application.
    this.windowStage.getMainWindow((err, windowClass: window.Window) => {
      this.mainWindowClass = windowClass;
      if (err.code) {
        Logger.error(`Failed to obtain the main window. Code:${err.code}, message:${err.message}`);
        return;
      }
      if (deviceInfo.deviceType !== DEVICE_TYPES[0] && deviceInfo.deviceType !== DEVICE_TYPES[1]) {
        // Set portrait display.
        this.mainWindowClass.setPreferredOrientation(window.Orientation.PORTRAIT);
      }
    });
  }

  setMainWindowOrientation(orientation: window.Orientation): void {
    if (this.mainWindowClass === undefined) {
      Logger.error(`MainWindowClass is undefined`);
      return;
    }
    // Setting orientation.
    this.mainWindowClass.setPreferredOrientation(orientation);
  }

  disableWindowSystemBar(): void {
    if (this.mainWindowClass === undefined) {
      Logger.error(`MainWindowClass is undefined`);
      return;
    }
    // Set the status bar and navigation bar to be invisible in full-screen mode.
    this.mainWindowClass.setWindowSystemBarEnable([]);
  }

  enableWindowSystemBar(): void {
    if (this.mainWindowClass === undefined) {
      Logger.error(`MainWindowClass is undefined`);
      return;
    }
    this.mainWindowClass.setWindowSystemBarEnable(['status', 'navigation']);
  }

  setFullScreen(): void {
    if (this.mainWindowClass === undefined) {
      Logger.error(`MainWindowClass is undefined`);
      return;
    }
    // Set full-screen display.
    this.mainWindowClass.setWindowLayoutFullScreen(true, (err) => {
      if (err.code) {
        Logger.error('Failed to set the window layout to full-screen mode. Cause:' + JSON.stringify(err));
        return;
      }
      Logger.info('Succeeded in setting the window layout to full-screen mode.');
    });
  }

  getMainWindow(): window.Window | undefined {
    return this.mainWindowClass;
  }

  offWindowSizeChange(): void {
    if (this.mainWindowClass === undefined) {
      Logger.error(`MainWindowClass is undefined`);
      return;
    }
    this.mainWindowClass?.off('windowSizeChange');
  }

  changeOrientation(isFullScreen: boolean) {
    // 上下文由 EntryAbility 创建时注入，只能在使用时实时获取，避免模块加载时序问题
    const context: common.UIAbilityContext | undefined = AppContext.get().getAbilityContext()
    if (!context) {
      Logger.error(`abilityContext is not ready, changeOrientation ignored`)
      return
    }
    // 调用该接口手动改变设备横竖屏状态
    window.getLastWindow(context).then((lastWindow) => {
      lastWindow.setPreferredOrientation(isFullScreen ? window.Orientation.LANDSCAPE : window.Orientation.PORTRAIT)
    })
  }

  /**
   * 设置状态栏内容（图标 / 文字）颜色
   * @param color 支持 $r('app.color.xxx') 资源、'#RRGGBB' / '#AARRGGBB' 字符串、Color 枚举与 0xAARRGGBB 数字
   */
  setSystemBarContentColor(isLightStatusBar: boolean) {
    if (this.mainWindowClass === undefined) {
      Logger.error('mainWindowClass is undefined.');
      return
    }
    // 系统栏只认颜色字符串，先把资源 / 数字统一转换，转换失败直接忽略
    try {
      // 设置导航栏，状态栏内容颜色
      this.mainWindowClass.setWindowSystemBarProperties({
        statusBarContentColor: isLightStatusBar ? '#FFFFFF' : '#000000'
      });
    } catch (err) {
    }
  }
}