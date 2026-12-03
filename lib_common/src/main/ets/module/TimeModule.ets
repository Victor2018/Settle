/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: TimeModule
 * Author: Victor
 * Date: 2026/11/27 15:05
 * Description: 定时器管理模块：全应用唯一的定时器登记表，setTimeout / setInterval 一律按 key 注册，
 *              页面与组件在 aboutToDisappear / 手势切换时 clear / clearByPrefix 释放，
 *              避免定时器在页面销毁后继续回调（持有已销毁的组件状态）造成泄漏。
 *   key 约定：TimeModule.buildKey(owner, name) 生成 'owner:name'，owner 取页面 / 组件名；
 *             页面级批量释放直接 TimeModule.clearByPrefix('SplashPage:')。
 *   覆盖语义：同一个 key 重复注册会先清掉旧定时器再注册新的，重复调用 start 不会叠加。
 * -----------------------------------------------------------------
 */
import { HashMap } from '@kit.ArkTS'
import { Logger } from 'lib_core_model'

/** 一条已注册的定时器记录 */
export class TimerItem {
  readonly key: string
  readonly timerId: number
  /** true 为 setInterval（需显式 clear），false 为 setTimeout（触发后自动出表） */
  readonly repeat: boolean
  readonly delay: number

  constructor(key: string, timerId: number, repeat: boolean, delay: number) {
    this.key = key
    this.timerId = timerId
    this.repeat = repeat
    this.delay = delay
  }
}

class TimeModule {
  private readonly TAG: string = 'TimeModule'
  /** key -> 定时器记录；页面销毁后残留的记录就是泄漏，可用 size() 在日志里自查 */
  private readonly timers: HashMap<string, TimerItem> = new HashMap<string, TimerItem>()
  /** 匿名一次性定时器的自增序号，保证 setTimeoutOnce 生成的 key 不重复 */
  private sequence: number = 0

  /** 生成 'owner:name' 形式的 key，owner 用页面 / 组件名，便于 clearByPrefix 按页清理 */
  buildKey(owner: string, name: string): string {
    return `${owner}:${name}`
  }

  /**
   * 注册一次性定时器（同 key 覆盖）
   * @param key buildKey 生成的键
   * @param callback 到点执行的回调，异常在模块内捕获，不影响其它定时器
   * @param delay 延迟毫秒数
   */
  setTimeout(key: string, callback: () => void, delay: number): void {
    this.clear(key)
    const timerId: number = setTimeout(() => {
      // 先出表再执行：回调内部重新注册同一个 key 时不会把新定时器误删
      this.timers.remove(key)
      this.fire(key, callback)
    }, delay)
    this.timers.set(key, new TimerItem(key, timerId, false, delay))
  }

  /**
   * 注册一次性定时器（自动 key，无需取消）
   * 只用于刷新手势这类短命去抖，仍进入登记表，便于统一 clearAll
   * @returns 内部生成的 key
   */
  setTimeoutOnce(callback: () => void, delay: number): string {
    this.sequence++
    const key: string = `once:${this.sequence}`
    this.setTimeout(key, callback, delay)
    return key
  }

  /**
   * 注册循环定时器（同 key 覆盖）
   * @param key buildKey 生成的键
   * @param callback 每个周期执行的回调
   * @param interval 周期毫秒数
   */
  setInterval(key: string, callback: () => void, interval: number): void {
    this.clear(key)
    const timerId: number = setInterval(() => {
      this.fire(key, callback)
    }, interval)
    this.timers.set(key, new TimerItem(key, timerId, true, interval))
  }

  /** 按 key 释放定时器；key 不存在时静默返回，页面重复调用 stop 不会报错 */
  clear(key: string): void {
    const item: TimerItem | undefined = this.timers.get(key)
    if (item === undefined) {
      return
    }
    this.cancelTimer(item)
    this.timers.remove(key)
  }

  /** 按前缀批量释放，页面级清理用：clearByPrefix('SplashPage:') */
  clearByPrefix(prefix: string): void {
    const targets: string[] = []
    this.timers.forEach((item: TimerItem) => {
      if (item.key.startsWith(prefix)) {
        targets.push(item.key)
      }
    })
    targets.forEach((key: string) => {
      this.clear(key)
    })
  }

  /** 释放全部定时器，应用退出或整页重建时使用 */
  clearAll(): void {
    const targets: string[] = []
    this.timers.forEach((item: TimerItem) => {
      targets.push(item.key)
    })
    targets.forEach((key: string) => {
      this.clear(key)
    })
    if (targets.length > 0) {
      Logger.info(this.TAG, `clearAll done, count = ${targets.length}`)
    }
  }

  /** 该 key 是否有定时器在跑；替代原来 `timerId !== 0` 的判断 */
  isRunning(key: string): boolean {
    return this.timers.hasKey(key)
  }

  /** 当前登记的定时器数量，用于排查未释放的定时器 */
  size(): number {
    return this.timers.length
  }

  /** 当前登记的所有 key（调试用） */
  keys(): string[] {
    const result: string[] = []
    this.timers.forEach((item: TimerItem) => {
      result.push(item.key)
    })
    return result
  }

  private cancelTimer(item: TimerItem): void {
    if (item.repeat) {
      clearInterval(item.timerId)
    } else {
      clearTimeout(item.timerId)
    }
  }

  private fire(key: string, callback: () => void): void {
    try {
      callback()
    } catch (err) {
      Logger.error(this.TAG, `timer callback failed, key = ${key}, cause = ${JSON.stringify(err)}`)
    }
  }
}

export default new TimeModule()