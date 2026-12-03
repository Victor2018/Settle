/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AppUtil
 * Author: Victor
 * Date: 2023/12/06 19:56
 * Description: 
 * -----------------------------------------------------------------
 */

import bundleManager from '@ohos.bundle.bundleManager';
import { BusinessError } from '@kit.BasicServicesKit';
import { Logger } from 'lib_core_model';
import AppContext from './AppContext';
import TimeModule from '../module/TimeModule';

class AppUtil {

  /**
   * 退出应用：不同意隐私协议、主页双击返回、城市选择页返回等场景共用。
   * 上下文取自 AppContext（EntryAbility 启动时注入），页面不各自取 hostContext；
   * terminateSelf() 返回 Promise，统一在这里 catch 打日志，调用方不必重复处理。
   */
  exitApp(): void {
    const context = AppContext.get().getAbilityContext()
    if (!context) {
      Logger.error('AppUtil', 'exitApp failed: abilityContext has not been injected')
      return
    }
    // 退出前释放全部登记定时器，避免进程退出与定时器回调交错
    TimeModule.clearAll()
    context.terminateSelf().catch((err: BusinessError) => {
      Logger.error('AppUtil', `exitApp failed, code = ${err.code}, message = ${err.message}`)
    })
  }

  async getAppBundleInfo(callback:(bundleName?: string,versionName?: string,versionCode?: number) => void) {
    bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION).then((bundleInfo)=>{
      let bundleName = bundleInfo?.appInfo?.name
      let versionName = bundleInfo?.versionName?.toString()
      let versionCode = bundleInfo?.versionCode
      callback(bundleName,versionName,versionCode)
    }).catch((error: string)=>{
      console.error("get bundleInfo failed,error is " + error)
    })
  }
}

export default new AppUtil()