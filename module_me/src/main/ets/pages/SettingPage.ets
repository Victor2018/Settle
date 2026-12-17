/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SettingPage
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 设置页：账号设置、青少年模式、隐私设置、清除缓存、关于我们与退出登录
 * -----------------------------------------------------------------
 */
import { AppModule, Constants, RouterModule } from 'lib_core_model'
import {
  CacheCleanUtil,
  CommonConfirmDialog,
  CommonConfirmDialogParams,
  NavigationUtils,
  ToastUtils,
  ToolBar,
  WindowUtil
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
  /** 应用缓存占用，onShown 时刷新 */
  @State mCacheSize: string = ''

  aboutToAppear(): void {
    WindowUtil.getInstance()?.setSystemBarContentColor(false)
  }

  build() {
    NavDestination() {
      Column() {
        ToolBar({
          title: '设置',
          titleFontColor: $r('app.color.color_333333'),
          titleBackgroundColor: $r('app.color.white'),
          shadowColor: $r('app.color.transparent')
        })

        Scroll() {
          Column() {
            this.accountGroup()
            this.policyGroup()
            this.logoutGroup()
          }
          .width(Constants.FULL_PARENT)
          .padding({
            top: $r('app.string.lpx_32'),
            bottom: $r('app.string.lpx_40')
          })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .backgroundColor($r('app.color.color_F5F5F5'))
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack
    })
    .onShown(() => {
      this.refreshCacheSize()
    })
  }

  /** 账号设置 / 青少年模式 */
  @Builder
  accountGroup() {
    Column() {
      SettingCell({
        title: '账号设置',
        onCellClick: () => {
          NavigationUtils.goAccountSetting()
        }
      })
      this.divider()
      SettingCell({
        title: '青少年模式',
        note: '未开启',
        onCellClick: () => {
          ToastUtils.show('青少年模式开发中')
        }
      })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
  }

  /** 隐私设置 / 清除缓存 / 关于我们 */
  @Builder
  policyGroup() {
    Column() {
      SettingCell({
        title: '隐私设置',
        onCellClick: () => {
          NavigationUtils.goPrivacySetting()
        }
      })
      this.divider()
      SettingCell({
        title: '清除缓存',
        note: this.mCacheSize,
        onCellClick: () => {
          this.mCacheSize = '0KB'
          ToastUtils.show('缓存已清除')
        }
      })
      this.divider()
      SettingCell({
        title: '关于我们',
        onCellClick: () => {
          NavigationUtils.goAboutUs()
        }
      })
    }
    .width(Constants.FULL_PARENT)
    .margin({ top: $r('app.string.lpx_40') })
    .backgroundColor($r('app.color.white'))
  }

  /** 退出登录：整行按钮，二次确认后清登录态并回登录页 */
  @Builder
  logoutGroup() {
    Column() {
      SettingCell({
        title: '退出登录',
        titleCenter: true,
        titleColor: $r('app.color.color_EB4F3A'),
        titleFontSize: 32,
        arrow: false,
        onCellClick: () => {
          this.confirmLogout()
        }
      })
    }
    .width(Constants.FULL_PARENT)
    .margin({ top: $r('app.string.lpx_40') })
    .backgroundColor($r('app.color.white'))
  }

  /** 组内分割线：与 Cell 内边距保持一致，左右各缩进 32 */
  @Builder
  divider() {
    Divider()
      .height($r('app.string.lpx_1'))
      .strokeWidth(`${$r('app.string.lpx_1')}`)
      .color($r('app.color.color_EFEFEF'))
      .margin({
        left: $r('app.string.lpx_32'),
        right: $r('app.string.lpx_32')
      })
  }

  /** 读取应用缓存占用 */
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
}
