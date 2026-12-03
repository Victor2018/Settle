/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: LocationUtil
 * Author: Victor
 * Date: 2026/11/27 13:29
 * Description: 定位工具：定位开关检查、权限申请与超时获取经纬度
 * -----------------------------------------------------------------
 */

import { geoLocationManager } from '@kit.LocationKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { common, wantAgent } from '@kit.AbilityKit';
import { backgroundTaskManager } from '@kit.BackgroundTasksKit';
import { connection } from '@kit.NetworkKit';
import { LatLng } from 'lib_core_model';

/**
 * Location tool: wrap geoLocationManager capabilities.
 * Every method does only one thing, location methods only return latitude and longitude,
 * the address is resolved by getAddressFromPosition.
 */
class LocationUtil {
  private TAG: string = 'LocationUtil';

  /**
   * locatingTimeoutMs
   */
  static LOCATING_TIMEOUT_MS: number = 10000;

  /**
   * Check whether the location service (location switch) is enabled
   * @returns true enabled, false disabled
   */
  isLocationEnabled(): boolean {
    try {
      return geoLocationManager.isLocationEnabled();
    } catch (err) {
      let error = err as BusinessError;
      hilog.error(0x0000, this.TAG, `isLocationEnabled failed, code: ${error.code}, message: ${error.message}`);
    }
    return false;
  }

  /**
   * Check whether the network is available, it is required by reverse geocoding
   * @returns true available, false unavailable
   */
  hasNetwork(): boolean {
    try {
      let netHandle = connection.getDefaultNetSync();
      if (!netHandle || netHandle.netId === 0) {
        return false;
      }
      let netCapability = connection.getNetCapabilitiesSync(netHandle);
      let cap = netCapability.networkCap || [];
      if (cap.includes(connection.NetCap.NET_CAPABILITY_VALIDATED)) {
        return true;
      }
      return false;
    } catch (err) {
      let error = err as BusinessError;
      hilog.error(0x0000, this.TAG, `hasNetwork failed, code: ${error.code}, message: ${error.message}`);
    }
    return false;
  }

  /**
   * Get the last location (cached location)
   * @param onSuccess location callback
   * @param onError location failed callback
   */
  getLastPosition(onSuccess: (position: LatLng) => void, onError?: (err: BusinessError) => void): void {
    try {
      // [Start get_last_location]
      let location = geoLocationManager.getLastLocation();
      // [End get_last_location]
      let position: LatLng = {
        latitude: location.latitude,
        longitude: location.longitude
      };
      onSuccess(position);
    } catch (err) {
      let error = err as BusinessError;
      hilog.error(0x0000, this.TAG, `getLastPosition failed, code: ${error.code}, message: ${error.message}`);
      if (onError !== undefined) {
        onError(error);
      }
    }
  }

  /**
   * Get current location once
   * @param onSuccess location callback
   * @param onError location failed callback
   */
  getCurrentPosition(onSuccess: (position: LatLng) => void, onError?: (err: BusinessError) => void): void {
    // [Start get_location_position]
    // 0x502: LocatingPriority.PRIORITY_LOCATING_SPEED
    let request: geoLocationManager.SingleLocationRequest = {
      locatingPriority: 0x502,
      locatingTimeoutMs: LocationUtil.LOCATING_TIMEOUT_MS
    };
    // [End get_location_position]
    // [Start get_current_location]
    geoLocationManager.getCurrentLocation(request).then((location: geoLocationManager.Location) => {
      // [StartExclude get_current_location]
      let position: LatLng = {
        latitude: location.latitude,
        longitude: location.longitude
      };
      onSuccess(position);
      // [EndExclude get_current_location]
    }).catch((err: BusinessError) => {
      // [StartExclude get_current_location]
      hilog.error(0x0000, this.TAG, `getCurrentPosition failed, code: ${err.code}, message: ${err.message}`);
      if (onError !== undefined) {
        onError(err);
      }
    });
  }

  /**
   * Start position change listening
   * @param callback location change callback
   * @param interval locating interval, in seconds
   * @param onError callback when register listener failed
   */
  // [Start on_location_change]
  onLocationChange(callback: (location: geoLocationManager.Location) => void, interval: number = 1,
    onError?: (err: BusinessError) => void): void {
    let request: geoLocationManager.ContinuousLocationRequest = {
      interval: interval,
      locationScenario: 0x401
    };
    try {
      // Remove the previous listener to avoid repeated registration
      geoLocationManager.off('locationChange');
      geoLocationManager.on('locationChange', request, callback);
    } catch (err) {
      let error = err as BusinessError;
      hilog.error(0x0000, this.TAG, `onLocationChange failed, code: ${error.code}, message: ${error.message}`);
      if (onError !== undefined) {
        onError(error);
      }
    }
  }

  /**
   * Stop position change listening
   */
  offLocationChange(): void {
    try {
      geoLocationManager.off('locationChange');
    } catch (err) {
      let error = err as BusinessError;
      hilog.error(0x0000, this.TAG, `offLocationChange failed, code: ${error.code}, message: ${error.message}`);
    }
  }

  /**
   * Reverse geocoding: get the address information by latitude and longitude
   * @param position latitude and longitude
   * @param locale language environment, such as zh / en
   * @param onSuccess address callback
   * @param onError reverse geocoding failed callback
   */
  getAddressFromPosition(position: LatLng, locale: string, onSuccess: (address: string) => void,
    onError?: (err: BusinessError) => void): void {
    hilog.info(0x0000, this.TAG,
      `getAddressFromPosition start, latitude: ${position.latitude}, longitude: ${position.longitude}, locale: ${locale}`);
    let reverseGeocodeRequest: geoLocationManager.ReverseGeoCodeRequest = {
      locale: locale,
      latitude: position.latitude,
      longitude: position.longitude,
      maxItems: 1
    };
    try {
      geoLocationManager.getAddressesFromLocation(reverseGeocodeRequest, (err: BusinessError,
        data: Array<geoLocationManager.GeoAddress>) => {
        if (err) {
          hilog.error(0x0000, this.TAG, `getAddressFromPosition failed, code: ${err.code}, message: ${err.message}`);
          if (onError !== undefined) {
            onError(err);
          }
          return;
        }
        let address: string = data && data.length > 0 ? (data[0]?.placeName || '') : '';
        hilog.info(0x0000, this.TAG, `getAddressFromPosition success, address: ${address}`);
        onSuccess(address);
      });
    } catch (err) {
      // 同步抛出的异常（参数不合法、能力不存在等）不会进回调，必须在这里兜底
      let error = err as BusinessError;
      hilog.error(0x0000, this.TAG, `getAddressFromPosition throw, code: ${error.code}, message: ${error.message}`);
      if (onError !== undefined) {
        onError(error);
      }
    }
  }

  /**
   * Start background location, runs a long-running task in location mode
   * @param context UIAbility context
   */
  // [Start start_continuous_task]
  startBackgroundLocation(context: common.UIAbilityContext): Promise<void> {
    let wantAgentInfo: wantAgent.WantAgentInfo = {
      wants: [
        {
          bundleName: context.abilityInfo.bundleName,
          abilityName: context.abilityInfo.name
        }
      ],
      actionType: wantAgent.OperationType.START_ABILITY,
      requestCode: 1,
      wantAgentFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
    };

    return wantAgent.getWantAgent(wantAgentInfo).then((wantAgentObj) => {
      return backgroundTaskManager.startBackgroundRunning(context,
        backgroundTaskManager.BackgroundMode.LOCATION, wantAgentObj);
    });
  }
  // [End start_continuous_task]

  /**
   * Stop background location
   * @param context UIAbility context
   */
  // [Start stop_continuous_task]
  stopBackgroundLocation(context: common.UIAbilityContext): Promise<void> {
    return backgroundTaskManager.stopBackgroundRunning(context);
  }
  // [End stop_continuous_task]
}

export default new LocationUtil()