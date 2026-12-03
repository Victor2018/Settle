/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: Logger
 * Author: Victor
 * Date: 2026/11/16 10:01
 * Description: 日志工具
 * -----------------------------------------------------------------
 */

import hilog from '@ohos.hilog';

export class Logger {
  private domain: number;
  private prefix: string;
  private format: string = `%{public}s`;
  private format2Val: string = `%{public}s, %{public}s`;

  constructor(prefix: string) {
    this.prefix = prefix;
    this.domain = 0xFF00;
  }

  debug(...args: string[]) {
    if (args.length > 1) {
      hilog.debug(this.domain, this.prefix, this.format2Val, args);
    } else {
      hilog.debug(this.domain, this.prefix, this.format, args);
    }
  }

  info(...args: string[]) {
    if (args.length > 1) {
      hilog.info(this.domain, this.prefix, this.format2Val, args);
    } else {
      hilog.info(this.domain, this.prefix, this.format, args);
    }
  }

  warn(...args: string[]) {
    if (args.length > 1) {
      hilog.warn(this.domain, this.prefix, this.format2Val, args);
    } else {
      hilog.warn(this.domain, this.prefix, this.format, args);
    }
  }

  error(...args: string[]) {
    if (args.length > 1) {
      hilog.error(this.domain, this.prefix, this.format2Val, args);
    } else {
      hilog.error(this.domain, this.prefix, this.format, args);
    }
  }

  fatal(...args: string[]) {
    if (args.length > 1) {
      hilog.fatal(this.domain, this.prefix, this.format2Val, args);
    } else {
      hilog.fatal(this.domain, this.prefix, this.format, args);
    }
  }

  isLoggable(level: number) {
    hilog.isLoggable(this.domain, this.prefix, level);
  }
}

export default new Logger('YDJ_HM');