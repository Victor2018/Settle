/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DeviceInfo
 * Author: Victor
 * Date: 2026/11/24 17:20
 * Description: 设备信息实体
 * -----------------------------------------------------------------
 */

export class DeviceInfo {
  deviceType: string = ''//	设备类型：phone/tablet/2in1等	string
  brand: string = ''//	设备品牌，如 HUAWEI	string
  manufacture: string = ''//	设备厂商，如 HUAWEI	string
  productModel: string = ''//	产品型号，如 ALN-AL00	string
  marketName: string = ''//	市场名称，如 HUAWEI Mate 60 Pro	string
  osFullName: string = ''//	系统完整名称，如 OpenHarmony 6.0.0.1	string
  displayVersion: string = ''//	系统版本号	string
  osReleaseType: string = ''//	系统发布类型：Canary/Beta/Release	string
  distributionOSName: string = ''//	发行系统名称，如 HarmonyOS	string
  distributionOSVersion: string = ''//	发行系统版本，如 6.0.0.1	string
  sdkApiVersion: number = 0//	系统 API 版本	integer
  abiList: string = ''//	支持的 ABI 列表，逗号分隔	string
  screenWidth: number = 0//	屏幕宽（px）	integer
  screenHeight: number = 0//	屏幕高（px）	integer
  densityDPI: number = 0//	屏幕密度（DPI）	integer
  densityPixels: number = 0//	屏幕像素密度比，px 与 vp 的换算比	float
  scaledDensity: number = 0//	字体缩放密度比	float
  refreshRate: number = 0//	屏幕刷新率（Hz）	integer
  orientation: number = 0//	屏幕方向，对应 display.Orientation 枚举值	integer
}