/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DialogHolder
 * Author: Victor
 * Date: 2026/11/27 10:12
 * Description: 动态弹窗宿主，收口 CustomDialogController 的创建 / 层级 / 关闭 / 节点释放
 * -----------------------------------------------------------------
 */
import { BusinessError } from '@kit.BasicServicesKit'
import { ComponentContent, LevelMode, UIContext } from '@kit.ArkUI'
import { Logger } from 'lib_core_model'
import AppContext from './AppContext'

/** 弹窗挂载参数 */
export interface DialogShowOptions {
  /** 页面自己的 UIContext：需要挂到页面层级时传，保证节点查找与弹窗落在同一个 UI 实例 */
  uiContext?: UIContext
  /** 宿主 NavDestination 的 id：传了才挂到该层级，节点未就绪时退回默认层级 */
  ownerNavId?: string
  /** 弹窗对齐方式，不传默认居中 */
  alignment?: DialogAlignment
  /** 点击遮罩是否关闭，不传默认不关闭 */
  autoCancel?: boolean
}

/**
 * 单次弹窗会话：close()、打开失败、系统关闭（返回键 / 侧滑）都会走到释放，
 * 用 disposed 标记保证同一个内容节点只 dispose 一次。
 */
class DialogSession<T extends Object> {
  readonly node: ComponentContent<T>
  private disposed: boolean = false

  constructor(node: ComponentContent<T>) {
    this.node = node
  }

  /** 释放内容节点，重复调用安全 */
  dispose(): void {
    if (this.disposed) {
      return
    }
    this.disposed = true
    this.node.dispose()
  }
}

/**
 * 动态弹窗宿主：
 * 1. CustomDialogController 只能定义在组件内，页面被迫背一份 controller 样板，这里改用 PromptAction 动态弹窗；
 * 2. 打开、层级、关闭、内容节点释放都在本类内，各弹窗文件只需声明参数类 + 内容组件 + 单例；
 * 3. 弹窗内容自持 @State 也能正常工作，每次 show() 都会重新创建内容组件并触发其 aboutToAppear。
 */
export class DialogHolder<T extends Object> {
  private readonly TAG = 'DialogHolder'
  /** 弹窗内容 builder，构造时注入，各弹窗文件直接导出实例即可 */
  private readonly builder: WrappedBuilder<[T]>
  /** 无参 show() 时使用的默认参数，不传则该弹窗必须显式传参 */
  private readonly defaultParams?: T
  private uiContext?: UIContext
  private session: DialogSession<T> | null = null

  constructor(builder: WrappedBuilder<[T]>, defaultParams?: T) {
    this.builder = builder
    this.defaultParams = defaultParams
  }

  isShowing(): boolean {
    return this.session !== null
  }

  /**
   * 显示弹窗，重复调用不会叠层
   * @param params 传给内容组件的参数（不传则用构造时注入的默认参数）
   * @param options 挂载层级（不传则用 AppContext 注入的主窗口 UIContext + 默认层级）
   */
  show(params?: T, options?: DialogShowOptions): void {
    if (this.session) {
      return
    }
    const actualParams: T | undefined = params ?? this.defaultParams
    if (actualParams === undefined) {
      Logger.error(this.TAG, 'show failed: params is required')
      return
    }
    const uiContext = options?.uiContext ?? AppContext.get().getUIContext()
    if (!uiContext) {
      Logger.error(this.TAG, 'show failed: uiContext has not been injected')
      return
    }
    // 指定了宿主节点才挂到页面层级，避免默认挂到 @Entry 页面后浮在跳转出去的页面上
    let ownerUniqueId: number | undefined = undefined
    if (options?.ownerNavId) {
      const ownerNode = uiContext.getFrameNodeById(options.ownerNavId)
      ownerUniqueId = ownerNode ? ownerNode.getUniqueId() : undefined
    }
    const session = new DialogSession(new ComponentContent(uiContext, this.builder, actualParams))
    this.uiContext = uiContext
    this.session = session
    uiContext.getPromptAction().openCustomDialog(session.node, {
      alignment: options?.alignment ?? DialogAlignment.Center,
      offset: { dx: 0, dy: 0 },
      autoCancel: options?.autoCancel ?? false,
      levelMode: ownerUniqueId === undefined ? LevelMode.OVERLAY : LevelMode.EMBEDDED,
      levelUniqueId: ownerUniqueId,
      // 返回键 / 侧滑等系统方式关闭不会走 close()，这里统一复位，否则后续 show() 会被「已在显示」拦掉
      onDidDisappear: () => this.release(session)
    }).catch((err: BusinessError) => {
      Logger.error(this.TAG, `show failed, code = ${err.code}, message = ${err.message}`)
      this.release(session)
    })
  }

  close(): void {
    const session = this.session
    const uiContext = this.uiContext
    if (!session || !uiContext) {
      return
    }
    // 先复位再关节点：close 期间到来的新 show() 不会被「已在显示」误拦
    this.session = null
    this.uiContext = undefined
    uiContext.getPromptAction().closeCustomDialog(session.node).catch((err: BusinessError) => {
      Logger.error(this.TAG, `close failed, code = ${err.code}, message = ${err.message}`)
    }).then(() => {
      // onDidDisappear 也会走到这里，dispose 幂等
      session.dispose()
    })
  }

  /** 统一释放点：会话仍是当前会话时清空状态，节点释放由 DialogSession 保证只做一次 */
  private release(session: DialogSession<T>): void {
    if (this.session === session) {
      this.session = null
      this.uiContext = undefined
    }
    session.dispose()
  }
}

export default DialogHolder