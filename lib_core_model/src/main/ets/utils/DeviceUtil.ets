/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DeviceUtil
 * Author: Victor
 * Date: 2026/11/24 17:09
 * Description: 设备信息工具
 * -----------------------------------------------------------------
 */

import { deviceInfo, BusinessError } from '@kit.BasicServicesKit';
import { display } from '@kit.ArkUI';
import { identifier } from '@kit.AdsKit';
import { util } from '@kit.ArkTS';
import Logger from './Logger';
import PreferenceUtil from './PreferenceUtil';
import { Constants } from './Constants';
import { DeviceInfo } from '../model/bean/DeviceInfo';

/**
 * 设备信息工具：读取设备基础信息、屏幕信息与设备唯一标识
 * 说明：udid / serial 需系统级权限（ohos.permission.sec.ACCESS_UDID），普通应用不可用，故未封装
 */
class DeviceUtil {
  private readonly TAG: string = 'DeviceUtil';

  /** OAID 在未申请 ohos.permission.APP_TRACKING_CONSENT 或未授权时返回的全零占位值 */
  private readonly EMPTY_OAID: string = '00000000-0000-0000-0000-000000000000';

  /** 设备唯一标识内存缓存，避免重复读取首选项 */
  private cachedDeviceId: string = '';

  /**
   * 获取设备信息（设备基础信息 + 屏幕信息），同步接口
   * @returns 读取失败的字段保持默认值，不影响其余字段
   */
  getDeviceInfo(): DeviceInfo {
    let info: DeviceInfo = new DeviceInfo();
    try {
      info.deviceType = deviceInfo.deviceType;
      info.brand = deviceInfo.brand;
      info.manufacture = deviceInfo.manufacture;
      info.productModel = deviceInfo.productModel;
      info.marketName = deviceInfo.marketName;
      info.osFullName = deviceInfo.osFullName;
      info.displayVersion = deviceInfo.displayVersion;
      info.osReleaseType = deviceInfo.osReleaseType;
      info.distributionOSName = deviceInfo.distributionOSName;
      info.distributionOSVersion = deviceInfo.distributionOSVersion;
      info.sdkApiVersion = deviceInfo.sdkApiVersion;
      info.abiList = deviceInfo.abiList;
    } catch (err) {
      let error = err as BusinessError;
      Logger.error(`${this.TAG} getDeviceInfo failed, code: ${error.code}, message: ${error.message}`);
    }
    try {
      let displayInstance: display.Display = display.getDefaultDisplaySync();
      info.screenWidth = displayInstance.width;
      info.screenHeight = displayInstance.height;
      info.densityDPI = displayInstance.densityDPI;
      info.densityPixels = displayInstance.densityPixels;
      info.scaledDensity = displayInstance.scaledDensity;
      info.refreshRate = displayInstance.refreshRate;
      info.orientation = displayInstance.orientation;
    } catch (err) {
      let error = err as BusinessError;
      Logger.error(`${this.TAG} getScreenInfo failed, code: ${error.code}, message: ${error.message}`);
    }
    return info;
  }

  /**
   * 获取设备名称，对齐 UserInfo.deviceName
   * @returns 优先市场名称（如 HUAWEI Mate 60 Pro），无市场名称时返回产品型号
   */
  getDeviceName(): string {
    let info: DeviceInfo = this.getDeviceInfo();
    return info.marketName.length > 0 ? info.marketName : info.productModel;
  }

  /**
   * 获取旧系统请求使用的 User-Agent
   * 厂商对应 Build.MANUFACTURER、型号对应 Build.MODEL、系统段对应 Build.VERSION、ROM 段对应 Build.DISPLAY
   * @returns 鸿蒙设备 UA，如 HUAWEI;ALN-AL00;HarmonyOS 6.0.0 (API 24);ALN-AL00 5.0.0.115(SP3C00E60R4P9)
   */
  getOldSysHttpUserAgent(): string {
    let info: DeviceInfo = this.getDeviceInfo();
    Logger.error(this.TAG,`getOldSysHttpUserAgent ${JSON.stringify(info)}`)
    // 厂商：对齐 Build.MANUFACTURER，未上报时回退品牌
    let vendor: string = this.firstNonEmpty([info.manufacture, info.brand]);
    // 型号：对齐 Build.MODEL，未上报时回退市场名称
    let model: string = this.firstNonEmpty([info.productModel, info.marketName]);
    // 系统：发行系统名称与版本拼接
    let osName: string = this.firstNonEmpty([info.distributionOSName, 'HarmonyOS']);
    let osVersion: string = this.firstNonEmpty([info.distributionOSVersion, info.osFullName]);
    // ROM 版本：对齐 Build.DISPLAY
    let romVersion: string = this.firstNonEmpty([info.displayVersion, info.marketName, info.productModel]);
    return `${vendor};${model};${osName} ${osVersion} (API ${info.sdkApiVersion});${romVersion}`;
  }

  /**
   * 取第一个非空字符串，全部为空时返回 unknown，避免 UA 中出现空段
   * @param values 候选值，按优先级从高到低排列
   */
  private firstNonEmpty(values: string[]): string {
    for (let i = 0; i < values.length; i++) {
      if (values[i].length > 0) {
        return values[i];
      }
    }
    return 'unknown';
  }

  /**
   * 获取 OAID（开放匿名设备标识）
   * 需在 module.json5 中申请 ohos.permission.APP_TRACKING_CONSENT 并获得用户授权，未授权时返回空字符串
   * @returns OAID 字符串，取不到时返回空字符串
   */
  async getOAID(): Promise<string> {
    try {
      let oaid: string = await identifier.getOAID();
      if (oaid.length === 0 || oaid === this.EMPTY_OAID) {
        Logger.warn(`${this.TAG} getOAID returns empty, APP_TRACKING_CONSENT may not be authorized`);
        return '';
      }
      return oaid;
    } catch (err) {
      let error = err as BusinessError;
      Logger.error(`${this.TAG} getOAID failed, code: ${error.code}, message: ${error.message}`);
      return '';
    }
  }

  /**
   * 获取设备唯一标识，对齐 UserInfo.deviceId
   * 优先使用 OAID；取不到时使用首选项持久化的 UUID，保证同一设备安装内稳定不变
   * @returns 设备唯一标识，读写首选项失败时返回本次生成的 UUID
   */
  async getDeviceId(): Promise<string> {
    if (this.cachedDeviceId.length > 0) {
      return this.cachedDeviceId;
    }
    let deviceId: string = await this.getOAID();
    if (deviceId.length === 0) {
      deviceId = await PreferenceUtil.getString(Constants.DEVICE_ID_KEY);
    }
    if (deviceId.length === 0) {
      deviceId = util.generateRandomUUID(true);
      await PreferenceUtil.put(Constants.DEVICE_ID_KEY, deviceId);
    }
    this.cachedDeviceId = deviceId;
    return deviceId;
  }
}

export default new DeviceUtil()