/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: MeTabContent
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 我的 Tab 内容区：随滚动折叠的头图与标题栏、个人资料、四宫格操作卡、
 *              白色圆角面板内的历史 / 在追 / 点赞 / 已购短剧列表
 * -----------------------------------------------------------------
 */
import { AppModule, Constants, DramaEntity, DramaItemInfo, DramaLocalVM, LoginData, Logger, UserInfo } from 'lib_core_model'
import { lpx2fp, NavigationUtils, TAB_ACTIVE_STORAGE_KEY, TabIds, ToastUtils, WindowUtil } from 'lib_common'
import MeDramaCell from './MeDramaCell'

/** 供入口模块的 Tab 配置通过 wrapBuilder(MeTabView) 挂到 Tab 上 */
@Builder
export function MeTabView() {
  MeTabContent()
}

@Component
export struct MeTabContent {
  private readonly TAG: string = 'MeTabContent'
  /** 头图区高度 */
  private readonly HEADER_HEIGHT: number = 520
  /** 折叠后标题栏高度（顶部避让 80 + 内容 118） */
  private readonly COLLAPSED_HEIGHT: number = 198
  private readonly tabTitles: string[] = ['历史', '在追', '点赞', '已购']
  private scroller: Scroller = new Scroller()

  @State nickName: string = '暮屿用户'
  @State sexValue: number = 0
  @State avatarUrl: string = ''
  @State selectedTab: number = 0
  @State historyList: DramaEntity[] = []
  @State followingList: DramaEntity[] = []
  @State likedList: DramaEntity[] = []
  @State purchasedList: DramaEntity[] = []
  /** 折叠进度 0~1，驱动标题栏底色渐显 */
  @State collapseProgress: number = 0
  /** 是否已折叠：控制标题与设置图标颜色 */
  @State collapsed: boolean = false
  /** 当前激活的底部 Tab（带时间戳），切回我的页时刷新本地记录 */
  @StorageLink(TAB_ACTIVE_STORAGE_KEY) @Watch('onActiveTabChanged') activeTabId: string = ''
  /** 登录态变化时刷新资料与记录 */
  @StorageLink(Constants.LOGIN_DATA_STORAGE_KEY) @Watch('onLoginChanged') loginData: LoginData | null = null

  aboutToAppear(): void {
    this.refreshData()
    // 首次创建时按当前激活 Tab 决定状态栏图标颜色：我的页头图为浅色用深色图标，其余 Tab 头图较深用浅色图标
    const meActive: boolean = this.activeTabKey() === TabIds.ME
    WindowUtil.getInstance()?.setSystemBarContentColor(meActive ? this.collapsed : true)
  }

  /** 记录当前激活 Tab 的稳定 id */
  private activeTabKey(): string {
    return this.activeTabId.split(':')[0]
  }

  onActiveTabChanged(): void {
    if (this.activeTabKey() === TabIds.ME) {
      this.refreshData()
      WindowUtil.getInstance()?.setSystemBarContentColor(this.collapsed)
    } else {
      // 首页 / 剧场 / 福利头部均为深色底图，状态栏图标统一为浅色
      WindowUtil.getInstance()?.setSystemBarContentColor(true)
    }
  }

  onLoginChanged(): void {
    this.refreshData()
  }

  /** 刷新个人资料与四类本地记录，每次读取新实例保证拿到磁盘最新数据 */
  private async refreshData(): Promise<void> {
    await this.refreshProfile()
    const vm: DramaLocalVM = new DramaLocalVM()
    try {
      this.historyList = await vm.getHistory()
      this.followingList = await vm.getFollowing()
      this.likedList = await vm.getLiked()
      this.purchasedList = await vm.getPurchased()
    } catch (err) {
      Logger.error(this.TAG, `refresh records failed: ${JSON.stringify(err)}`)
    }
  }

  private async refreshProfile(): Promise<void> {
    if (!AppModule.isLogin()) {
      this.nickName = '点击登录'
      this.sexValue = 0
      this.avatarUrl = ''
      return
    }
    try {
      const info: UserInfo = await AppModule.getUserInfo()
      const name: string = info.nickName ?? ''
      this.nickName = name.length > 0 ? name : '暮屿用户'
      this.sexValue = info.sex ?? 0
      this.avatarUrl = info.avatar ?? ''
    } catch (err) {
      Logger.error(this.TAG, `refresh profile failed: ${JSON.stringify(err)}`)
    }
  }

  private onProfileClick(): void {
    if (!AppModule.isLogin()) {
      NavigationUtils.goLogin()
      return
    }
    ToastUtils.show('资料编辑开发中')
  }

  private onActionClick(key: string): void {
    if (key === 'withdraw') {
      NavigationUtils.goWithdraw()
      return
    }
    ToastUtils.show(`${key}功能开发中`)
  }

  private actionIcon(key: string): Resource {
    if (key === 'withdraw') {
      return $r('app.media.ic_me_withdrawal')
    }
    if (key === 'message') {
      return $r('app.media.ic_message')
    }
    if (key === 'preference') {
      return $r('app.media.ic_preference')
    }
    return $r('app.media.ic_customer_service')
  }

  private currentList(): DramaEntity[] {
    if (this.selectedTab === 1) {
      return this.followingList
    }
    if (this.selectedTab === 2) {
      return this.likedList
    }
    if (this.selectedTab === 3) {
      return this.purchasedList
    }
    return this.historyList
  }

  /** 滚动时按 520 - 198 的折叠区间更新标题栏底色与状态栏图标颜色 */
  private onScroll(): void {
    const offset: number = Math.abs(this.scroller.currentOffset().yOffset)
    const range: number = this.HEADER_HEIGHT - this.COLLAPSED_HEIGHT
    const progress: number = Math.min(1, offset / range)
    this.collapseProgress = progress
    const isCollapsed: boolean = progress >= 0.5
    if (isCollapsed !== this.collapsed) {
      this.collapsed = isCollapsed
      WindowUtil.getInstance()?.setSystemBarContentColor(isCollapsed)
    }
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll(this.scroller) {
        Stack({ alignContent: Alignment.Top }) {
          Image($r('app.media.img_me_header'))
            .width(Constants.FULL_PARENT)
            .height($r('app.string.lpx_600'))
            .objectFit(ImageFit.Cover)

          Column() {
            this.ProfileHeader()
            this.PanelContent()
          }
          .width(Constants.FULL_PARENT)
        }
        .width(Constants.FULL_PARENT)
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .align(Alignment.Top)
      .onDidScroll(() => {
        this.onScroll()
      })

      this.TitleBar()
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
  }

  /** 头图上的资料区：头像、性别角标、昵称与四宫格操作卡 */
  @Builder
  ProfileHeader() {
    Column() {
      Row() {
        Stack({ alignContent: Alignment.TopEnd }) {
          Image(this.avatarUrl.length > 0 ? this.avatarUrl : $r('app.media.ic_avatar'))
            .width($r('app.string.lpx_110'))
            .height($r('app.string.lpx_110'))
            .objectFit(ImageFit.Cover)
            .borderRadius($r('app.string.lpx_55'))
            .border({
              width: $r('app.string.lpx_4'),
              color: $r('app.color.white')
            })
            .backgroundColor($r('app.color.color_CCCCCC'))

          if (this.sexValue === 1 || this.sexValue === 2) {
            Image(this.sexValue === 1 ? $r('app.media.ic_male') : $r('app.media.ic_female'))
              .width($r('app.string.lpx_50'))
              .height($r('app.string.lpx_50'))
              .objectFit(ImageFit.Contain)
          }
        }
        .width($r('app.string.lpx_110'))
        .height($r('app.string.lpx_110'))
        .onClick(() => {
          this.onProfileClick()
        })

        Text() {
          Span(this.nickName)
            .fontSize(lpx2fp(40))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.color_333333'))
          ImageSpan($r('app.media.ic_header_edit'))
            .width($r('app.string.lpx_40'))
            .height($r('app.string.lpx_40'))
            .verticalAlign(ImageSpanAlignment.CENTER)
            .margin({ left: $r('app.string.lpx_10') })
        }
        .margin({ left: $r('app.string.lpx_25') })
        .onClick(() => {
          this.onProfileClick()
        })
      }
      .width(Constants.FULL_PARENT)
      .alignItems(VerticalAlign.Center)

      Row() {
        this.ActionItem('withdraw', '提现')
        this.ActionItem('message', '消息')
        this.ActionItem('preference', '偏好')
        this.ActionItem('customer', '客服')
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_140'))
      .margin({ top: $r('app.string.lpx_40') })
      .backgroundColor($r('app.color.white'))
      .borderRadius($r('app.string.lpx_12'))
    }
    .width(Constants.FULL_PARENT)
    .height($r('app.string.lpx_520'))
    .padding({
      top: $r('app.string.lpx_128'),
      left: $r('app.string.lpx_32'),
      right: $r('app.string.lpx_32')
    })
    .alignItems(HorizontalAlign.Start)
  }

  /** 四宫格单项：上方图标、下方文案 */
  @Builder
  ActionItem(key: string, label: string) {
    Column() {
      Image(this.actionIcon(key))
        .width($r('app.string.lpx_72'))
        .height($r('app.string.lpx_72'))
        .objectFit(ImageFit.Contain)

      Text(label)
        .fontSize(lpx2fp(28))
        .fontColor($r('app.color.color_333333'))
        .margin({ top: $r('app.string.lpx_5') })
    }
    .layoutWeight(1)
    .height(Constants.FULL_PARENT)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.onActionClick(key)
    })
  }

  /** 白色圆角面板：分类 Tab 与记录列表 */
  @Builder
  PanelContent() {
    Column() {
      Row() {
        ForEach(this.tabTitles, (title: string, index: number) => {
          this.TabItem(title, index)
        }, (title: string) => title)
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_74'))
      .padding({
        left: $r('app.string.lpx_16'),
        right: $r('app.string.lpx_16')
      })

      if (this.currentList().length === 0) {
        this.EmptyView()
      } else {
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.currentList(), (entity: DramaEntity, index: number) => {
            MeDramaCell({
              drama: entity.dramaItem ?? new DramaItemInfo(),
              playPosition: entity.playPosition,
              isRowEnd: index % 3 === 2
            })
          }, (entity: DramaEntity, index?: number) => `${entity.id}_${entity.createDate}_${index}`)
        }
        .width(Constants.FULL_PARENT)
        .padding({
          left: $r('app.string.lpx_32'),
          right: $r('app.string.lpx_12')
        })
        .margin({ top: $r('app.string.lpx_20') })
      }
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
    .borderRadius({ topLeft: $r('app.string.lpx_40'), topRight: $r('app.string.lpx_40') })
    .padding({ bottom: $r('app.string.lpx_40') })
  }

  /** 分类 Tab 单项：文字 + 底部短指示条 */
  @Builder
  TabItem(title: string, index: number) {
    Column() {
      Text(title)
        .fontSize(lpx2fp(32))
        .fontColor(this.selectedTab === index ? $r('app.color.color_333333') : $r('app.color.color_777777'))
        .fontWeight(this.selectedTab === index ? FontWeight.Medium : FontWeight.Regular)

      Row()
        .width($r('app.string.lpx_40'))
        .height($r('app.string.lpx_8'))
        .borderRadius($r('app.string.lpx_4'))
        .backgroundColor(this.selectedTab === index ? $r('app.color.color_EB4F3A') : $r('app.color.transparent'))
        .margin({ top: $r('app.string.lpx_6') })
    }
    .width($r('app.string.lpx_130'))
    .height(Constants.FULL_PARENT)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.selectedTab = index
    })
  }

  /** 空态：无记录时的占位插图与提示 */
  @Builder
  EmptyView() {
    Column() {
      Image($r('app.media.img_no_data'))
        .width($r('app.string.lpx_320'))
        .height($r('app.string.lpx_292'))
        .objectFit(ImageFit.Contain)

      Text('暂无相关内容~')
        .fontSize(lpx2fp(28))
        .fontColor($r('app.color.color_999999'))
        .margin({ top: $r('app.string.lpx_40') })
    }
    .width(Constants.FULL_PARENT)
    .padding({
      top: $r('app.string.lpx_160'),
      bottom: $r('app.string.lpx_120')
    })
    .justifyContent(FlexAlign.Center)
  }

  /** 固定标题栏：折叠前透明、折叠后品牌色渐显，右侧设置入口图标随折叠切换颜色 */
  @Builder
  TitleBar() {
    Stack({ alignContent: Alignment.Top }) {
      Row()
        .width(Constants.FULL_PARENT)
        .height($r('app.string.lpx_198'))
        .backgroundColor($r('app.color.color_FF5722'))
        .opacity(this.collapseProgress)
        .hitTestBehavior(HitTestMode.None)

      Stack({ alignContent: Alignment.End }) {
        Text('我的')
          .width(Constants.FULL_PARENT)
          .height($r('app.string.lpx_118'))
          .textAlign(TextAlign.Center)
          .fontSize(lpx2fp(36))
          .fontWeight(FontWeight.Bold)
          .fontColor(this.collapsed ? $r('app.color.white') : $r('app.color.color_333333'))

        Image(this.collapsed ? $r('app.media.ic_setting_white') : $r('app.media.ic_setting_black'))
          .width($r('app.string.lpx_72'))
          .height($r('app.string.lpx_72'))
          .padding($r('app.string.lpx_14'))
          .objectFit(ImageFit.Contain)
          .margin({ right: $r('app.string.lpx_12') })
          .onClick(() => {
            NavigationUtils.goSetting()
          })
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_198'))
      .padding({ top: $r('app.string.lpx_80') })
      .hitTestBehavior(HitTestMode.Transparent)
    }
    .width(Constants.FULL_PARENT)
    .hitTestBehavior(HitTestMode.Transparent)
  }
}
