/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AESCipherUtil
 * Author: Victor
 * Date: 2026/11/22 15:26
 * Description: AES 加解密工具
 * -----------------------------------------------------------------
 */

import { util } from '@kit.ArkTS';
import { cryptoFramework } from '@kit.CryptoArchitectureKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { JsonUtils } from 'lib_http';
import Logger from './Logger';

/**
 * AES 加解密工具
 */
class AESCipherUtil {
  private readonly TAG: string = 'AESCipherUtil';

  /**
   * AES 加密，对齐 Kotlin：
   * Cipher.getInstance("AES/ECB/PKCS7Padding") 加密后 Base64 编码（结果不带换行）
   * @param content 待加密的明文
   * @param encryptKey AES 密钥字符串，UTF-8 字节长度须为 16/24/32
   * @returns 加密成功返回 Base64 字符串，参数非法或加密失败返回 undefined
   */
  async encrypt(content: string, encryptKey: string): Promise<string> {
    if (!content || !encryptKey) {
      Logger.warn(`${this.TAG} encrypt: content or encryptKey is empty`);
      return '';
    }
    let keyBytes: Uint8Array = new util.TextEncoder().encodeInto(encryptKey);
    // 密钥字节长度决定 AES 算法类型，与 Java SecretKeySpec 的校验规则保持一致
    let algorithm: string = this.getAlgorithm(keyBytes.byteLength);
    if (algorithm.length === 0) {
      Logger.error(`${this.TAG} encrypt: invalid key length: ${keyBytes.byteLength}`);
      return '';
    }
    try {
      let symKeyGenerator: cryptoFramework.SymKeyGenerator = cryptoFramework.createSymKeyGenerator(algorithm);
      let keyBlob: cryptoFramework.DataBlob = { data: keyBytes };
      let symKey: cryptoFramework.SymKey = await symKeyGenerator.convertKey(keyBlob);

      let cipher: cryptoFramework.Cipher = cryptoFramework.createCipher(`${algorithm}|ECB|PKCS7`);
      // ECB 模式不需要 IV，填充模式已在转换字符串中指定为 PKCS7
      await cipher.init(cryptoFramework.CryptoMode.ENCRYPT_MODE, symKey, null);
      let plainBlob: cryptoFramework.DataBlob = { data: new util.TextEncoder().encodeInto(content) };
      let cipherBlob: cryptoFramework.DataBlob = await cipher.doFinal(plainBlob);

      // Base64.DEFAULT 会插入换行，Kotlin 侧已手动去除，这里直接输出不换行的 Base64
      let base64: string = new util.Base64Helper().encodeToStringSync(cipherBlob.data);
      Logger.info(`${this.TAG} encrypt success, cipher length: ${cipherBlob.data.byteLength}`);
      return base64;
    } catch (err) {
      let error = err as BusinessError;
      Logger.error(`${this.TAG} encrypt failed, code: ${error.code}, message: ${error.message}`);
      return '';
    }
  }

  /**
   * 对象加密：先序列化再按 encrypt() 加密
   * 序列化统一走 JsonUtils（工程约定），调用方（如 VM）只传业务对象，不用自己依赖传输层工具类
   * @param obj        待加密对象
   * @param encryptKey AES 密钥字符串
   */
  async encryptObject(obj: Object, encryptKey: string): Promise<string> {
    return this.encrypt(JsonUtils.toJSONString(obj), encryptKey);
  }

  /**
   * 根据密钥字节长度获取 AES 算法类型
   * @param keyLength 密钥字节长度
   * @returns 算法类型，非法长度返回空字符串
   */
  private getAlgorithm(keyLength: number): string {
    switch (keyLength) {
      case 16:
        return 'AES128';
      case 24:
        return 'AES192';
      case 32:
        return 'AES256';
      default:
        return '';
    }
  }
}
export default new AESCipherUtil()