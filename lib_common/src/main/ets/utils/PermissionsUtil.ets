/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PermissionsUtil
 * Author: Victor
 * Date: 2026/11/27 13:29
 * Description: 权限工具：授权状态检查与运行时权限申请
 * -----------------------------------------------------------------
 */

// PermissionsUtil.ets
import { bundleManager, abilityAccessCtrl, PermissionRequestResult, Permissions, common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import AppContext from './AppContext';

const TAG: string = 'ScanKit Permission';
// 须先在 module.json5 的 requestPermissions 中声明，否则申请时会直接返回失败
const CAMERA_PERMISSIONS: Array<Permissions> = ['ohos.permission.CAMERA'];

export class PermissionsUtil {
  public static async checkAccessToken(permission: Permissions): Promise<abilityAccessCtrl.GrantStatus> {
    let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    // 未获取到授权结果时默认按未授权处理
    let grantStatus: abilityAccessCtrl.GrantStatus = abilityAccessCtrl.GrantStatus.PERMISSION_DENIED;
    // 获取应用程序的accessTokenID
    let tokenId: number = 0;
    try {
      let bundleInfo: bundleManager.BundleInfo = await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION);
      let appInfo: bundleManager.ApplicationInfo = bundleInfo.appInfo;
      tokenId = appInfo.accessTokenId;
    } catch (error) {
      hilog.error(0x0001, TAG, 'Failed to get bundle info for self. error: %{public}s', JSON.stringify(error));
    }
    // 校验应用是否被授予权限
    try {
      grantStatus = await atManager.checkAccessToken(tokenId, permission);
    } catch (error) {
      hilog.error(0x0001, TAG, 'Failed to check access token. error: %{public}s', JSON.stringify(error));
    }
    return grantStatus;
  }

  public static async reqPermissionsFromUser(): Promise<number[]> {
    hilog.info(0x0001, TAG, 'reqPermissionsFromUser start')
    // 上下文由 EntryAbility 创建时注入，只能在使用时实时获取，不能在模块加载时提前持有
    const context: common.UIAbilityContext | undefined = AppContext.get().getAbilityContext()
    if (!context) {
      hilog.error(0x0001, TAG, 'Failed to request permissions from user. abilityContext is not ready')
      return []
    }
    let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    let grantStatus: PermissionRequestResult = { permissions: [], authResults: [] }
    try {
      grantStatus = await atManager.requestPermissionsFromUser(context, CAMERA_PERMISSIONS);
    } catch (error) {
      hilog.error(0x0001, TAG, 'Failed to request permissions from user. error: %{public}s', JSON.stringify(error));
    }
    return grantStatus.authResults;
  }
}