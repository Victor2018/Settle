/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: RouterModule
 * Author: Victor
 * Date: 2023/12/07 18:22
 * Description: 全局 Navigation 路由栈封装：push / replace / back / backTo / backOtherThenMainPage，
 *              替代已废弃的 @ohos.router。跳转一律传 RouteContracts 中的契约对象，
 *              路由名与参数类型由契约锁定，不再接收裸字符串
 * -----------------------------------------------------------------
 */
import { BusinessError } from '@kit.BasicServicesKit';
import Logger from '../utils/Logger';
import { Route } from './Route';
import RouteContracts from './RouteContracts';

export class RouterModule {
  private TAG = 'RouterModule'
  private static instance: RouterModule

  /**
   * 全局唯一的 Navigation 路由栈。
   * 由根 Navigation 容器（@Entry NavigationHost）绑定，所有页面跳转统一走此栈，
   * 替代已废弃的 @ohos.router（pushUrl/replaceUrl/back）。
   */
  readonly navStack: NavPathStack = new NavPathStack()

  private constructor() {
    // 私有构造函数，防止外部实例化
  }

  public static get(): RouterModule {
    if (!RouterModule.instance) {
      RouterModule.instance = new RouterModule()
    }
    return RouterModule.instance
  }

  /**
   * 打开页面（按 router_map.json 中注册的具名路由跳转，支持 HAP/HSP 跨模块）。
   * @param route      路由契约（见 RouteContracts），name 由契约锁定，写错编译不过
   * @param param      参数；无参路由声明为 Route<void>，传值会编译报错
   * @param launchMode 启动模式（系统 LaunchMode，默认 STANDARD），需重复入栈的场景靠它区分：
   *                   - STANDARD：每次都入栈一个新实例
   *                   - MOVE_TO_TOP_SINGLETON：栈中已有同名页面则移到栈顶，不销毁其上的页面
   *                   - POP_TO_SINGLETON：栈中已有同名页面则销毁其上的页面并回到它（回主干/回登录页用）
   *                   - NEW_INSTANCE：强制新建实例，不复用栈中同名页面
   * @param animated   是否显示转场动画，默认 true；闪屏页直接切主页等场景可传 false
   */
  push<T>(route: Route<T>, param?: T, launchMode: LaunchMode = LaunchMode.STANDARD, animated: boolean = true): void {
    Logger.error(this.TAG, `push-name = ${route.name}, launchMode = ${launchMode}, animated = ${animated}`)
    try {
      this.navStack.pushPath({ name: route.name, param: param as Object }, { launchMode: launchMode, animated: animated })
      Logger.info(this.TAG, `push success = ${route.name}`)
    } catch (err) {
      const e = err as BusinessError
      Logger.error(this.TAG, `push failed, code = ${e.code}, message = ${e.message}, name = ${route.name}`)
    }
  }

  /**
   * 替换当前页面（不入栈，替换栈顶；栈为空时等价于 push）。
   * @param launchMode 启动模式（系统 LaunchMode，默认 STANDARD），语义同 push：
   *                   - STANDARD：替换栈顶页面
   *                   - MOVE_TO_TOP_SINGLETON / POP_TO_SINGLETON：栈中已有同名页面时替换为它，否则同 STANDARD
   *                   - NEW_INSTANCE：强制新建实例，不复用栈中同名页面
   * @param animated   是否显示转场动画，默认 true；与 push 保持一致
   */
  replace<T>(route: Route<T>, param?: T, launchMode: LaunchMode = LaunchMode.STANDARD, animated: boolean = true): void {
    Logger.error(this.TAG, `replace-name = ${route.name}, launchMode = ${launchMode}, animated = ${animated}`)
    try {
      this.navStack.replacePath({ name: route.name, param: param as Object }, { launchMode: launchMode, animated: animated })
      Logger.info(this.TAG, `replace success = ${route.name}`)
    } catch (err) {
      const e = err as BusinessError
      Logger.error(this.TAG, `replace failed, code = ${e.code}, message = ${e.message}, name = ${route.name}`)
    }
  }

  /**
   * 返回上一页。
   */
  back(result?: Object) {
    try {
      this.navStack.pop(result)
      Logger.error(this.TAG, `back success, size = ${this.navStack.size()}`)
    } catch (err) {
      const e = err as BusinessError
      Logger.error(this.TAG, `back failed, code = ${e.code}, message = ${e.message}`)
    }
  }

  /**
   * 读取当前页面的路由参数（目标页 onReady 中调用）。
   * 把 `context.pathInfo.param as XxxParams` 的断言收口到本方法，并受契约类型约束；
   * 参数缺失返回 undefined，由调用方用 `?? new XxxParams()` 给默认值。
   */
  paramOf<T extends Object>(context: NavDestinationContext, route: Route<T>): T | undefined {
    // pathInfo.param 声明为 unknown，先归一化为 Object | undefined 再交给契约类型
    const param = context.pathInfo.param as Object | undefined
    if (param === undefined) {
      Logger.error(this.TAG, `param missing, name = ${route.name}`)
      return undefined
    }
    return param as T
  }

  /**
   * 返回到指定路由的页面（其上的页面全部出栈）；若不存在则清空整个栈。
   */
  backTo<T>(route: Route<T>): void {
    try {
      if (this.navStack.getAllPathName().includes(route.name)) {
        this.navStack.popToName(route.name)
      } else {
        this.navStack.clear()
      }
      Logger.error(this.TAG, `backTo-name = ${route.name}, size = ${this.navStack.size()}`)
    } catch (err) {
      const e = err as BusinessError
      Logger.error(this.TAG, `backTo failed, code = ${e.code}, message = ${e.message}, name = ${route.name}`)
    }
  }

  /**
   * 登录失效等场景：回到主干页，关闭其余所有业务页面。
   */
  backOtherThenMainPage(): void {
    this.backTo(RouteContracts.MainPage)
  }
}

export default RouterModule