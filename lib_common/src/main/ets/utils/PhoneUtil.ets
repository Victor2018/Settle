/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: PhoneUtil
 * Author: Victor
 * Date: 2023/11/27 15:43
 * Description: 
 * -----------------------------------------------------------------
 */

import call from '@ohos.telephony.call';

class PhoneUtil {
  /**
   * 手机号脱敏筛选正则
   */
  readonly PHONE_BLUR_REGEX = '(\\d{3})\\d{4}(\\d{4})'
  /**
   * 手机号脱敏替换正则
   */
  readonly PHONE_BLUR_REPLACE_REGEX = "$1****$2"
  /**
   * 手机号格式校验正则：1 开头，后面跟着 10 位数字（共 11 位）
   */
  readonly CHINA_PHONE_REGEX = '^1\\d{10}$'

  /**
   * 手机号脱敏处理
   * @param phone
   * @return
   */
  blurPhone(phone?: string): string | undefined {
    let regexp = new RegExp(this.PHONE_BLUR_REGEX)
    return phone?.replace(regexp, this.PHONE_BLUR_REPLACE_REGEX)
  }

  /**
   * 自定义脱敏：保留前 startStar 位与后 endStar 位，中间全部换成 *
   * 与 Android 端 String.blurPhone(startStar, endStar) 等价：
   * startStar / endStar <= 0 表示不保留；位数不够时 Kotlin 靠 "*".repeat(负数) 抛异常兜底返回原串，
   * 这里显式判断 starsLength < 0 后返回原串，行为一致且不依赖异常
   * @param phone 待脱敏号码
   * @param startStar 保留的前缀位数
   * @param endStar 保留的后缀位数
   * @return 脱敏后的号码；无法脱敏时返回原串
   */
  blurPhoneCustom(phone: string, startStar: number, endStar: number): string {
    try {
      let prefix = ''
      if (startStar > 0 && phone.length >= startStar) {
        prefix = phone.substring(0, startStar)
      }
      let suffix = ''
      if (endStar > 0 && phone.length >= endStar) {
        suffix = phone.substring(phone.length - endStar)
      }
      const starsLength = phone.length - startStar - endStar
      if (starsLength < 0) {
        return phone
      }
      return `${prefix}${'*'.repeat(starsLength)}${suffix}`
    } catch (e) {
      return phone
    }
  }

  /**
   * 校验手机号格式：1 开头，后面跟着 10 位数字（共 11 位）
   * 与 Android 端 String?.isPhoneValid() 等价：空值返回 false，正则异常也返回 false，不向外抛
   * @param phone 待校验号码，允许为空
   * @return 合法返回 true，否则返回 false
   */
  isPhoneValid(phone?: string): boolean {
    if (!phone) {
      return false
    }
    try {
      return new RegExp(this.CHINA_PHONE_REGEX).test(phone)
    } catch (e) {
      return false
    }
  }

  toCallPhone(phoneNum: string) {
    // 调用查询能力接口
    let isSupport = call.hasVoiceCapability()
    if (!isSupport) {
      console.info(" support voice capability, return")
      return;
    }
    // 如果设备支持呼叫能力，则继续跳转到拨号界面，并显示拨号的号码
    call.makeCall(phoneNum, (err) => {
      if (!err) {
        console.info(" make call success.");
      } else {
        console.info("make call fail, err is:" + JSON.stringify(err));
      }
    });
  }

  callPhone(phoneNum: string) {
    call.dial(phoneNum, {
      extras: false
    }, (err, data) => {
      console.log(`callback: err->${JSON.stringify(err)}, data->${JSON.stringify(data)}`);
    });
  }
}

export default new PhoneUtil()