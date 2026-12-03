/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PermissionHelper
 * Author: Victor
 * Date: 2024/07/15 09:35
 * Description: 权限申请与授权状态校验工具
 * -----------------------------------------------------------------
 */
import { abilityAccessCtrl, bundleManager, common, PermissionRequestResult, Permissions, Want } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { Logger } from 'lib_core_model';

class PermissionHelper {
  private TAG = "PermissionHelper"

  async checkPermissionGrant(permission: Permissions): Promise<boolean> {
    let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    let grantStatus: abilityAccessCtrl.GrantStatus = abilityAccessCtrl.GrantStatus.PERMISSION_DENIED;

    // 获取应用程序的accessTokenID
    let tokenId: number = 0;
    try {
      let bundleInfo: bundleManager.BundleInfo = await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION);
      let appInfo: bundleManager.ApplicationInfo = bundleInfo.appInfo;
      tokenId = appInfo.accessTokenId;
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      Logger.error(this.TAG, `checkPermissionGrant-Failed to get bundle info for self. Code is ${err.code}, message is ${err.message}`)
    }

    // 校验应用是否被授予权限
    try {
      grantStatus = await atManager.checkAccessToken(tokenId, permission);
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      Logger.error(this.TAG, `checkPermissionGrant-Failed to check access token. Code is ${err.code}, message is ${err.message}`);
    }

    return grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
  }

  /**
   * 校验一组权限是否已全部授予
   * @param permissions 待校验的权限集合
   * @returns 全部已授予返回 true
   */
  async checkPermissionsGrant(permissions: Array<Permissions>): Promise<boolean> {
    for (let i = 0; i < permissions.length; i++) {
      const grantStatus: boolean = await this.checkPermissionGrant(permissions[i])
      if (!grantStatus) {
        return false
      }
    }
    return permissions.length > 0
  }

  /**
   * 先校验权限是否已授予，已授予直接返回 true，未授予才拉起系统授权弹窗
   * 注意：ohos.permission.LOCATION 必须与 ohos.permission.APPROXIMATELY_LOCATION 捆绑申请，
   * 只申请 LOCATION 时系统不会弹窗而是直接返回拒绝
   * @param permissions 需要在同一个弹窗内一并申请的权限集合
   */
  async checkPermissions(context: common.UIAbilityContext, permissions: Array<Permissions>): Promise<boolean> {
    if (await this.checkPermissionsGrant(permissions)) {
      return true
    }
    return this.reqPermissionsFromUser(permissions, context)
  }

  // 使用UIExtensionAbility：将common.UIAbilityContext 替换为common.UIExtensionContext
  reqPermissionsFromUser(permissions: Array<Permissions>, context: common.UIAbilityContext): Promise<boolean> {
    return new Promise<boolean>((resolve: (granted: boolean) => void) => {
      let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
      // requestPermissionsFromUser会判断权限的授权状态来决定是否唤起弹窗
      atManager.requestPermissionsFromUser(context, permissions).then((data: PermissionRequestResult) => {
        // 用户拒绝授权时返回 false，由调用方引导用户到系统设置中打开相应的权限
        resolve(this.permissionGrantCheck(data.authResults))
        // 授权成功
      }).catch((err: BusinessError) => {
        Logger.error(this.TAG, `reqPermissionsFromUser-Failed to request permissions from user. Code is ${err.code}, message is ${err.message}`);
        // 申请异常时也必须结束 Promise，否则调用方的 then 回调不会执行
        resolve(false)
      })
    })
  }

  /**
   * 权限返回数组检查
   * 由于data.authResults.every((value) => value === 0)永远返回的是false
   * 无论用户是否全部赋予权限或者不赋予权限，但实际data.authResults中的值与用户的操作预期是一致的
   * 所以添加了一个方法去除掉这种错误
   * @param resultList requestPermissionsFromUser方法返回的用户是否同意赋予权限
   * @returns
   */
  permissionGrantCheck(resultList:Array<number>):boolean {
    if (resultList.length<=0) {
      return false
    }
    const numbers = new Array<number>();
    for (let i = 0; i < resultList.length; i++) {
      numbers.push(resultList[i])
    }
    const result = numbers.every((value) => value === 0)
    return result;
  }

  // 使用UIExtensionAbility：将common.UIAbilityContext 替换为common.UIExtensionContext
  openPermissionsInSystemSettings(context?: common.UIAbilityContext): void {
    let wantInfo: Want = {
      bundleName: 'com.huawei.hmos.settings',
      abilityName: 'com.huawei.hmos.settings.MainAbility',
      uri: 'application_info_entry',
      parameters: {
        pushParams: 'com.ydj.purchaser' // 打开指定应用的详情页面
      }
    }
    context?.startAbility(wantInfo).then(() => {
      Logger.error(this.TAG, 'startAbility success')
    }).catch((err: BusinessError) => {
      Logger.error(this.TAG, 'startAbility failed', JSON.stringify(err))
    })
  }
}

export default new PermissionHelper()