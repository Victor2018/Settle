/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: BitmapUtil
 * Author: Victor
 * Date: 2026/11/22 14:39
 * Description: 位图工具
 * -----------------------------------------------------------------
 */

import { util } from '@kit.ArkTS';
import { image } from '@kit.ImageKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { Logger } from 'lib_core_model';

/**
 * 位图工具：负责 base64 字符串与 PixelMap 之间的转换
 */
class BitmapUtil {
  private readonly TAG: string = 'BitmapUtil';

  /**
   * base64 字符串转 PixelMap
   * @param imageBase64 图片 base64 字符串，支持带 data:image/xxx;base64, 前缀的写法
   * @returns 转换成功返回 PixelMap，入参为空或解码失败返回 undefined
   */
  async base64ToPixelMap(imageBase64: string): Promise<image.PixelMap | undefined> {
    let base64: string = this.trimDataUriPrefix(imageBase64);
    if (base64.length === 0) {
      Logger.warn(`${this.TAG} base64ToPixelMap: base64 is empty`);
      return undefined;
    }
    let imageSource: image.ImageSource | undefined = undefined;
    try {
      let bytes: Uint8Array = new util.Base64Helper().decodeSync(base64, util.Type.MIME);
      // createImageSource 只接受 ArrayBuffer，这里按字节偏移截取一份独立的内存
      let arrayBuffer: ArrayBuffer = bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength);
      imageSource = image.createImageSource(arrayBuffer);
      if (imageSource === undefined) {
        Logger.error(`${this.TAG} base64ToPixelMap: createImageSource failed`);
        return undefined;
      }
      let pixelMap: image.PixelMap = await imageSource.createPixelMap();
      Logger.info(`${this.TAG} base64ToPixelMap success, size: ${bytes.byteLength}`);
      return pixelMap;
    } catch (err) {
      let error = err as BusinessError;
      Logger.error(`${this.TAG} base64ToPixelMap failed, code: ${error.code}, message: ${error.message}`);
      return undefined;
    } finally {
      // 解码完成后 ImageSource 不再使用，及时释放避免内存泄漏
      if (imageSource !== undefined) {
        await imageSource.release();
      }
    }
  }

  /**
   * 去掉 data URI 前缀，例如 data:image/png;base64,xxxx 只保留 xxxx
   * @param imageBase64 原始 base64 字符串
   * @returns 纯 base64 字符串
   */
  private trimDataUriPrefix(imageBase64: string): string {
    let base64: string = imageBase64 ? imageBase64.trim() : '';
    if (base64.startsWith('data:')) {
      let index: number = base64.indexOf(',');
      if (index >= 0) {
        base64 = base64.substring(index + 1).trim();
      }
    }
    return base64;
  }
}
export default new BitmapUtil()