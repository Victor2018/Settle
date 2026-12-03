/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AppContext
 * Author: Victor
 * Description: 应用上下文持有者
 * -----------------------------------------------------------------
 */

import { common } from '@kit.AbilityKit';
import { UIContext } from '@kit.ArkUI';

export class AppContext {
  private static instance: AppContext;

  /** UIAbility 的上下文，由 EntryAbility 在 onCreate 中注入 */
  private abilityContext?: common.UIAbilityContext;

  /** 主窗口的 UIContext，由 EntryAbility 在加载完页面后注入 */
  private uiContext?: UIContext;

  private constructor() {
    // 私有构造函数，防止外部实例化
  }

  public static get(): AppContext {
    if (!AppContext.instance) {
      AppContext.instance = new AppContext();
    }
    return AppContext.instance;
  }

  /**
   * 注入 UIAbility 上下文，需在 Ability 创建时调用
   */
  public setAbilityContext(context: common.UIAbilityContext): void {
    this.abilityContext = context;
  }

  /**
   * 获取已注入的 UIAbility 上下文，未注入时返回 undefined
   */
  public getAbilityContext(): common.UIAbilityContext | undefined {
    return this.abilityContext;
  }

  /**
   * 注入主窗口的 UIContext，需在窗口内容加载完成后调用
   */
  public setUIContext(context: UIContext): void {
    this.uiContext = context;
  }

  /**
   * 获取已注入的 UIContext，未注入时返回 undefined
   */
  public getUIContext(): UIContext | undefined {
    return this.uiContext;
  }
}

export default AppContext;