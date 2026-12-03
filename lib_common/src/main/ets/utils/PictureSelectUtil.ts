/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PictureSelectUtil
 * Author: Victor
 * Date: 2023/12/05 10:16
 * Description: 
 * -----------------------------------------------------------------
 */

import { photoAccessHelper } from '@kit.MediaLibraryKit';

class PictureSelectUtil {

  /**
   * 从相册选择图片，返回选中图片的 uri 列表
   * 注：@kit.CoreFileKit 的 picker.PhotoViewPicker 自 API 18 起已废弃，改用媒体库的 photoAccessHelper.PhotoViewPicker
   */
  async fileSelect(maxSelectNumber: number): Promise<Array<string>> {
    let photoSelectOptions: photoAccessHelper.PhotoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
    photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
    photoSelectOptions.maxSelectNumber = maxSelectNumber;
    let photoPicker: photoAccessHelper.PhotoViewPicker = new photoAccessHelper.PhotoViewPicker();
    try {
      let photoSelectResult: photoAccessHelper.PhotoSelectResult = await photoPicker.select(photoSelectOptions);
      if (photoSelectResult && photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
        return photoSelectResult.photoUris;
      } else {
        return Array<string>();
      }
    } catch (err) {
      console.error('SelectedImage failed', JSON.stringify(err))
      return Array<string>();
    }
  }
}

export default new PictureSelectUtil()