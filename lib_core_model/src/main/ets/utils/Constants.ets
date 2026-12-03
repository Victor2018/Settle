/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: Constants
 * Author: Victor
 * Date: 2022/12/8 14:27
 * Description: 
 * -----------------------------------------------------------------
 */

export class Constants {

  static readonly PREFERENCES_NAME = 'ydj_hm.db';
  static readonly LOGIN_DATA_KEY = 'LOGIN_DATA_KEY';
  /**
   * 登录态在 AppStorage 中的键，由 AppModule 写入；
   * 组件统一用 @StorageLink(Constants.LOGIN_DATA_STORAGE_KEY) 订阅，禁止手写字符串
   */
  static readonly LOGIN_DATA_STORAGE_KEY = 'loginData';
  static readonly USER_INFO_DATA_KEY = 'USER_INFO_DATA_KEY';
  static readonly LOGIN_TOKEN_KEY = 'LOGIN_TOKEN_KEY';
  static readonly DEVICE_ID_KEY = 'DEVICE_ID_KEY';
  /** 老系统会话 Cookie（登录响应 Set-Cookie 下发），退出登录时清空 */
  static readonly OLD_COOKIE_KEY = 'OLD_COOKIE_KEY';

  /**
   * Initial Time UNIT.
   */
  static readonly INITIAL_TIME_UNIT: string = '00';

  static readonly TRANSPARENT_COLOR: string = '#00ffffff';

  /**
   * 是否同意隐私
   */
  static readonly HAS_AGREE_PRIVACY_KEY: string = 'HAS_AGREE_PRIVACY_KEY';

  /**
   * 选择的站点
   */
  static readonly CHOOSE_SITE_ID_KEY: string = 'CHOOSE_SITE_ID_KEY';

  /**
   * 对应系统标记：1-新；2-旧
   */
  static readonly SYS_FLAG_KEY: string = 'SYS_FLAG_KEY';

  /**
   * default click index.
   */
  static readonly DEFAULT_CLICK_INDEX: number = -1;

  /**
   * Launcher page count down.
   */
  static readonly LAUNCHER_DELAY_TIME: number = 1000;

  /**
   * Interval execution time.
   */
  static readonly AD_INTERVAL_TIME: number = 1000;

  /**
   * Width or Height the percentage of the 100.
   */
  static readonly FULL_PARENT: string = '100%';
  static readonly INTENT_DATA_KEY: string = 'data';

  static readonly POSTER_DETAIL_TRANSITION_ID = 'posterDetailShareId';
  static readonly TRANSITION_ANIMATION_DURATION: number = 500;
  static readonly SHARE_ITEM_ANIMATION_DELAY = 100;

  /**
   * the divide of single and double
   */
  static readonly COMMON_NUM_DOUBLE: number = 10;

  /**
   * animation duration.
   */
  static readonly DURATION: number = 300;

  /**
   * the minute of one hour
   */
  static readonly COMMON_NUM_MINUTE: number = 60;

  /**
   * video net address
   */
  static readonly ZERO_STR: string = '0';

  /**
   * time split
   */
  static readonly SPLIT: string = ':';

  /**
   * init time of string
   */
  static readonly START_TIME: string = '00:00';

  /**
   * time system, Hour-minute-second conversion.
   */
  static readonly TIME_UNIT: number = 60;

  /**
   * Zero padding, 2 bits.
   */
  static readonly PADDING_LENGTH: number = 2;

  /**
   * String zero padding.
   */
  static readonly PADDING_STR: string = '0';

  static readonly PAGE_SIZE: number = 20
  static readonly PAGE_SIZE_10: number = 10
  static readonly APP_EXIT_INTERVAL: number = 2000

}