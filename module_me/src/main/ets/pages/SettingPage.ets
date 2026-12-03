/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SettingPage
 * Author: Victor
 * Date: 2026/11/30 18:20
 * Description: 设置页：门店设置 / 账号与安全 / 协议 / 缓存与通知 / 退出登录，
 *              分组卡片 + SettingCell 行，尺寸按 375 稿 ×2 换算
 * -----------------------------------------------------------------
 */
import { AppModule, Constants, HtmlApi, RouterModule } from 'lib_core_model'
import {
  CacheCleanUtil,
  CommonConfirmDialog,
  CommonConfirmDialogParams,
  NavigationUtils,
  ToastUtils,
  ToolBar
} from 'lib_common'
import SettingCell from '../widget/SettingCell'

/** 供 module_me 的 router_map.json 注册（buildFunction 必须与此处同名） */
@Builder
export function SettingPageBuilder(name: string, param: Object) {
  SettingPage()
}

@Component
export struct SettingPage {
  navPathStack = RouterModule.get().navStack
  private TAG = 'SettingPage'
  /** 应用缓存占用，由 CacheCleanUtil 读取，onShown 时刷新 */
  @State mCacheSize: string = ''

  build() {
    NavDestination() {
      Column() {
        ToolBar({
          title: '设置',
          titleFontColor: $r('app.color.color_1A1A1A'),
          titleBackgroundColor: $r('app.color.color_F9F9FB'),
          shadowColor: $r('app.color.transparent')
        })

        Scroll() {
          Column({ space: $r('app.string.lpx_16') }) {
            this.storeGroup()
            this.accountGroup()
            this.policyGroup()
            this.cacheGroup()
            this.logoutGroup()
          }
          .width(Constants.FULL_PARENT)
          .padding({
            left: $r('app.string.lpx_24'),
            right: $r('app.string.lpx_24'),
            top: $r('app.string.lpx_16'),
            bottom: $r('app.string.lpx_24')
          })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .backgroundColor($r('app.color.color_F9F9FB'))
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack
    })
    .onShown(() => {
      this.refreshCacheSize()
    })
  }

  /** 门店设置：单行卡片 */
  @Builder
  storeGroup() {
    Column() {
      SettingCell({
        title: '门店设置',
        arrow: true,
        onCellClick: () => {
          this.onTodo('门店设置')
        }
      })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_18'))
    .clip(true)
  }

  /** 账号与安全 / 支付密码管理 */
  @Builder
  accountGroup() {
    Column() {
      SettingCell({
        title: '账号与安全',
        arrow: true,
        onCellClick: () => {
          this.onTodo('账号与安全')
        }
      })
      this.divider()
      SettingCell({
        title: '支付密码管理',
        description: '管理“余额支付和银行卡支付”的支付密码',
        arrow: true,
        onCellClick: () => {
          this.onTodo('支付密码管理')
        }
      })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_18'))
    .clip(true)
  }

  /** 隐私政策 / 服务协议：内嵌网页页 */
  @Builder
  policyGroup() {
    Column() {
      SettingCell({
        title: '隐私政策',
        arrow: true,
        onCellClick: () => {
          NavigationUtils.goWebPage('隐私政策', HtmlApi.PRIVACY_POLICY)
        }
      })
      this.divider()
      SettingCell({
        title: '服务协议',
        arrow: true,
        onCellClick: () => {
          NavigationUtils.goWebPage('服务协议', HtmlApi.USER_SERVICES_AGREEMENT)
        }
      })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_18'))
    .clip(true)
  }

  /** 清除缓存 / 消息通知 / 关于我们 */
  @Builder
  cacheGroup() {
    Column() {
      SettingCell({
        title: '清除缓存',
        note: this.mCacheSize,
        arrow: true,
        onCellClick: () => {
          this.refreshCacheSize()
          ToastUtils.show('缓存清理待接入')
        }
      })
      this.divider()
      SettingCell({
        title: '消息通知',
        arrow: true,
        onCellClick: () => {
          this.onTodo('消息通知')
        }
      })
      this.divider()
      SettingCell({
        title: '关于我们',
        arrow: true,
        onCellClick: () => {
          this.onTodo('关于我们')
        }
      })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_18'))
    .clip(true)
  }

  /** 退出登录：整行按钮，二次确认后清登录态并回登录页 */
  @Builder
  logoutGroup() {
    Column() {
      SettingCell({
        title: '退出登录',
        titleCenter: true,
        titleColor: $r('app.color.color_FF3C00'),
        onCellClick: () => {
          this.confirmLogout()
        }
      })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_18'))
    .clip(true)
  }

  /** 组内分割线：与 Cell 内边距对齐，左右各缩进 16（设计稿 0.5px 线） */
  @Builder
  divider() {
    Divider()
      .height($r('app.string.lpx_1'))
      .strokeWidth(`${$r('app.string.lpx_1')}`)
      .color($r('app.color.color_F0F0F3'))
      .margin({
        left: $r('app.string.lpx_32'),
        right: $r('app.string.lpx_32')
      })
  }

  /** 读取应用缓存占用，回调在子线程之外的 UI 上下文更新状态 */
  private refreshCacheSize(): void {
    CacheCleanUtil.getAppCacheSize((size: string) => {
      this.mCacheSize = size
    })
  }

  /** 退出登录：先确认，再清内存 / AppStorage / 磁盘登录态，最后回登录页 */
  private confirmLogout(): void {
    CommonConfirmDialog.show(new CommonConfirmDialogParams('提示', '确定要退出登录吗？', '退出', '取消',
      () => {
      },
      () => {
        AppModule.resetLoginData().then(() => {
          NavigationUtils.goLogin({ replace: true })
        })
      }))
  }

  /** 尚未建设的目标页：先给轻提示，等对应页面与 goXxx 就绪后替换 */
  private onTodo(name: string): void {
    ToastUtils.show(`${name}开发中`)
  }
}
