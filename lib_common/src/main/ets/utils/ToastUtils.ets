/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: ToastUtils
 * Author: Victor
 * Date: 2023/12/06 10:57
 * Description: 吐司工具
 * -----------------------------------------------------------------
 */
import { UIContext } from '@kit.ArkUI';
import { Logger } from 'lib_core_model';
import AppContext from './AppContext';

export class ToastUtils {
  show(message: string | Resource,duration: number = 1500) {
    let context: UIContext | undefined = AppContext.get().getUIContext();
    if (!context) {
      Logger.error('Failed to show toast, UIContext is not ready');
      return
    }
    if (message === '') {
      return
    }
    try {
      context.getPromptAction().showToast({message: message,duration: duration ? duration : 1500})
    } catch (err) {
      Logger.error(`Failed to show toast, Cause: ${err}`);
    }
  }
}

export default new ToastUtils()