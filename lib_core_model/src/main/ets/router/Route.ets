/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: Route
 * Author: Victor
 * Date: 2026/11/27 11:27
 * Description: 具名路由契约。把「路由名」与「参数类型」绑定为一个不可变对象，
 *              业务层只能通过 RouteContracts 中的契约跳转：
 *              - 路由名写错（不在 RouterPath 中）编译不过
 *              - 参数类型/有无参数不匹配编译不过
 * -----------------------------------------------------------------
 */
export class Route<T> {
  /** 对应各模块 router_map.json 中注册的 name */
  readonly name: string

  constructor(name: string) {
    this.name = name
  }
}