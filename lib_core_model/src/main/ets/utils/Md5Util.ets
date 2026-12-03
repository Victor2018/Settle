/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: Md5Util
 * Author: Victor
 * Date: 2026/11/23 12:15
 * Description: MD5 加密工具
 * -----------------------------------------------------------------
 */

import { util } from '@kit.ArkTS';
import { cryptoFramework } from '@kit.CryptoArchitectureKit';
import { BusinessError } from '@kit.BasicServicesKit';
import Logger from './Logger';

/**
 * MD5 加密工具：对齐 Kotlin 侧 MessageDigest.getInstance("MD5") 输出 32 位十六进制小写字符串的实现
 */
class Md5Util {
  private readonly TAG: string = 'Md5Util';

  /**
   * MD5 加密，对齐 Kotlin：String.md5Encode()
   * @param content 待加密字符串，按 UTF-8 转为字节数组参与计算
   * @returns 加密成功返回 32 位小写十六进制 MD5 码，加密失败返回空字符串
   */
  encrypt(content: string): string {
    try {
      // 创建 MD5 摘要实例并将入参按 UTF-8 编码转换后一次性摘要
      let md: cryptoFramework.Md = cryptoFramework.createMd('MD5');
      let plainBlob: cryptoFramework.DataBlob = { data: new util.TextEncoder().encodeInto(content) };
      md.updateSync(plainBlob);
      let digestBlob: cryptoFramework.DataBlob = md.digestSync();
      return this.bytesToHex(digestBlob.data);
    } catch (err) {
      let error = err as BusinessError;
      Logger.error(`${this.TAG} encrypt failed, code: ${error.code}, message: ${error.message}`);
      return '';
    }
  }

  /**
   * 字节数组转十六进制字符串，对齐 Kotlin 侧 value and 0xff 后不足两位补 0 的拼接逻辑
   * @param bytes MD5 摘要字节数组
   * @returns 32 位小写十六进制字符串
   */
  private bytesToHex(bytes: Uint8Array): string {
    let hex: string = '';
    for (let i = 0; i < bytes.length; i++) {
      let value: number = bytes[i] & 0xff;
      if (value < 16) {
        hex += '0';
      }
      hex += value.toString(16);
    }
    return hex;
  }
}
export default new Md5Util()