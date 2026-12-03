/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PreferenceUtil
 * Author: Victor
 * Date: 2023/11/20 16:38
 * Description: 首选项工具
 * -----------------------------------------------------------------
 */

import dataPreferences from '@ohos.data.preferences';
import { ValueType } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Constants } from './Constants';
import Logger from './Logger';


let preference: dataPreferences.Preferences;
let preferenceTemp: dataPreferences.Preferences;

class PreferenceUtil {
  /** UIAbility 上下文，由 EntryAbility 在 onCreate 中调用 init 注入 */
  private abilityContext?: common.UIAbilityContext;

  /**
   * 注入 UIAbility 上下文。
   * 本类属于核心模型层，不能反向依赖 lib_common 的 AppContext，
   * 因此由 EntryAbility 在 onCreate 中与 AppContext 各自注入同一份上下文。
   */
  init(context: common.UIAbilityContext): void {
    this.abilityContext = context;
  }

  /**
   * 获取应用上下文。
   * getContext(this) 已废弃，此处取 EntryAbility 启动时注入的上下文；
   * 必须在方法内实时读取，不能在字段初始化时提前捕获。
   */
  private getAbilityContext(): common.UIAbilityContext | undefined {
    let context = this.abilityContext;
    if (!context) {
      Logger.error('PreferenceUtil: context has not been injected yet');
    }
    return context;
  }

  /**
   * Read the specified Preferences persistence file and load the data into the Preferences instance.
   */
  async getPreferencesFromStorage() {
    let context = this.getAbilityContext();
    if (!context) {
      return;
    }
    try {
      preference = await dataPreferences.getPreferences(context, Constants.PREFERENCES_NAME);
    } catch (err) {
      Logger.error(`Failed to get preferences, Cause: ${err}`);
    }
  }

  /**
   * Deletes the specified Preferences persistence file from memory and removes the Preferences instance.
   */
  async deletePreferences() {
    let context = this.getAbilityContext();
    if (!context) {
      return;
    }
    try {
      await dataPreferences.deletePreferences(context, Constants.PREFERENCES_NAME);
    } catch(err) {
      Logger.error(`Failed to delete preferences, Cause: ${err}`);
    };
    preference = preferenceTemp;
  }

  async put(key: string,value: ValueType) {
    if (!preference) {
      await this.getPreferencesFromStorage();
    }
    if (!preference) {
      Logger.error('Failed to put value, preferences is unavailable');
      return;
    }
    // The fruit name and fruit quantity data entered by the user are saved to the cached Preference instance.
    try {
      await preference.put(key, value);
    } catch (err) {
      Logger.error(`Failed to put value, Cause: ${err}`);
    }
    // Store the Preference instance in the preference persistence file
    return await preference.flush();
  }

  /**
   * Get preference data.
   */
  async get(key: string) {
    if (!preference) {
      await this.getPreferencesFromStorage();
    }
    if (!preference) {
      Logger.error('Failed to get value, preferences is unavailable');
      return null;
    }
    try {
      return await preference.get(key,'')
    } catch (err) {
      Logger.error(`Failed to get value, Cause: ${err}`);
    }
    return null;
  }

  async getString(key: string) {
    let value = '';
    if (!preference) {
      await this.getPreferencesFromStorage();
    }
    if (!preference) {
      Logger.error('Failed to get value, preferences is unavailable');
      return value;
    }
    try {
      value = (await preference.get(key, '')).toString();
    } catch (err) {
      Logger.error(`Failed to get value, Cause: ${err}`);
    }
    return value;
  }

  /**
   * 获取数值类型首选项，默认值为 -1（表示未设置）。
   * 不使用 preference.get(key, '') 的缺省值：Number('') === 0 会让"未设置"误报为 0。
   * 空串、非数字字符串、布尔等脏数据统一回退到 defaultValue。
   */
  async getNumber(key: string, defaultValue: number = -1) {
    if (!preference) {
      await this.getPreferencesFromStorage();
    }
    if (!preference) {
      Logger.error('Failed to get value, preferences is unavailable');
      return defaultValue;
    }
    try {
      const raw = await preference.get(key, defaultValue);
      if (typeof raw === 'number') {
        return raw;
      }
      if (typeof raw === 'string' && raw.trim() !== '') {
        const parsed = Number(raw);
        return Number.isNaN(parsed) ? defaultValue : parsed;
      }
    } catch (err) {
      Logger.error(`Failed to get value, Cause: ${err}`);
    }
    return defaultValue;
  }

  /**
   * 获取布尔类型首选项，默认值为 false。
   * 不能直接用 Boolean(raw)：字符串 "false" 会被转成 true；此处按字面量/数值显式解析。
   */
  async getBoolean(key: string, defaultValue: boolean = false) {
    if (!preference) {
      await this.getPreferencesFromStorage();
    }
    if (!preference) {
      Logger.error('Failed to get value, preferences is unavailable');
      return defaultValue;
    }
    try {
      const raw = await preference.get(key, defaultValue);
      if (typeof raw === 'boolean') {
        return raw;
      }
      if (typeof raw === 'string') {
        const text = raw.trim().toLowerCase();
        if (text === 'true' || text === '1') {
          return true;
        }
        if (text === 'false' || text === '0') {
          return false;
        }
        return defaultValue;
      }
      if (typeof raw === 'number') {
        return raw !== 0;
      }
    } catch (err) {
      Logger.error(`Failed to get value, Cause: ${err}`);
    }
    return defaultValue;
  }

}

export default new PreferenceUtil()