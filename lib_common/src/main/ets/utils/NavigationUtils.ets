/*
 * -----------------------------------------------------------------
 * Copyright (C) 2018-2028, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: NavigationUtils
 * Author: Victor
 * Date: 2026/11/27 16:40
 * Description: 业务跳转的统一入口，
 *              页面不再自己拼 RouterModule + 参数对象，而是调这里的 goXxx()，
 *              「跳哪个路由、push 还是 replace、启动模式、参数怎么组装」都收口在本文件。
 *              路由名与参数类型仍由 lib_core_model 的 RouteContracts 锁定，
 *              本类只做业务语义到契约调用的薄封装，不新增路由名。
 *              目标页取参仍走 RouterModule.paramOf（那不是跳转，不在此收口）。
 * -----------------------------------------------------------------
 */
import {
  DramaItemInfo,
  OldProductDetailParams,
  OldStorePageParams,
  PhoneModifyType,
  PlayPageParams,
  PosterPageParams,
  Route,
  RouteContracts,
  RouterModule,
  SmsVerifyPageParams,
  WebPageParams
} from 'lib_core_model'

/**
 * 跳转选项
 * - 不传 = push 入栈 + 带转场动画，业务跳转的默认行为
 * - 启动流程（闪屏 → 主页 / 选择城市）传 replace: true，让闪屏页离开栈；
 *   闪屏切主页再传 animated: false，避免启动时多一次转场
 */
export interface NavOptions {
  /** true 用 replace 替换栈顶，false / 不传 用 push 入栈 */
  replace?: boolean
  /** 是否显示转场动画，默认 true */
  animated?: boolean
}

export class NavigationUtils {
  /** 统一出口：按 NavOptions 选择 push / replace，避免各处重复写启动模式与动画参数 */
  private jump<T>(route: Route<T>, param: T | undefined, launchMode: LaunchMode, options?: NavOptions): void {
    const animated: boolean = options?.animated ?? true
    if (options?.replace === true) {
      RouterModule.get().replace(route, param, launchMode, animated)
    } else {
      RouterModule.get().push(route, param, launchMode, animated)
    }
  }

  /**
   * 去新系统主页：栈中已有主页则回退到它并销毁其上的业务页。
   * 底部 Tab 位置由 BottomTabHost 的内部状态维护，不走路由参数
   */
  goMain(options?: NavOptions): void {
    this.jump(RouteContracts.MainPage, undefined, LaunchMode.POP_TO_SINGLETON, options)
  }

  /** 去老系统主页，语义同 goMain() */
  goOldMain(options?: NavOptions): void {
    this.jump(RouteContracts.OldMainPage, undefined, LaunchMode.POP_TO_SINGLETON, options)
  }

  /**
   * 去登录页：栈中已有登录页则回退到它，避免重复入栈。
   * 会话失效 / 被踢下线的跳转由 HttpProviderImpl 统一处理（先回主干再进登录页），
   * 那一侧在 lib_core_model 内，不能反向依赖本模块，故仍直接调 RouterModule。
   */
  goLogin(options?: NavOptions): void {
    this.jump(RouteContracts.LoginPage, undefined, LaunchMode.POP_TO_SINGLETON, options)
  }

  /** 去闪屏页：仅供窗口根容器 NavigationHost 在 aboutToAppear 里挂首屏使用 */
  goSplash(options?: NavOptions): void {
    this.jump(RouteContracts.SplashPage, undefined, LaunchMode.POP_TO_SINGLETON, options)
  }

  /** 去定位城市页（定位失败 / 未开通服务时的兜底页） */
  goLocationCity(options?: NavOptions): void {
    this.jump(RouteContracts.LocationCityPage, undefined, LaunchMode.STANDARD, options)
  }

  /** 去选择城市页（切换站点） */
  goSelectCity(options?: NavOptions): void {
    this.jump(RouteContracts.SelectCityPage, undefined, LaunchMode.STANDARD, options)
  }

  /** 去设置页（我的 Tab 右上角进入） */
  goSetting(options?: NavOptions): void {
    this.jump(RouteContracts.SettingPage, undefined, LaunchMode.STANDARD, options)
  }

  /** 去搜索页（首页 / 剧场顶部搜索入口） */
  goSearch(options?: NavOptions): void {
    this.jump(RouteContracts.SearchPage, undefined, LaunchMode.STANDARD, options)
  }

  /**
   * 去播放页
   * @param data         待播放的剧集列表
   * @param position     当前播放位置，默认第一集
   * @param playPosition 当前播放进度（秒），默认从头播放
   */
  goPlay(data: DramaItemInfo[], position: number = 0, playPosition: number = 0, options?: NavOptions): void {
    const params = new PlayPageParams()
    params.data = data
    params.position = position
    params.playPosition = playPosition
    this.jump(RouteContracts.PlayPage, params, LaunchMode.STANDARD, options)
  }

  /** 去提现页（首页 / 我的顶部金币现金入口） */
  goWithdraw(options?: NavOptions): void {
    this.jump(RouteContracts.WithdrawPage, undefined, LaunchMode.STANDARD, options)
  }

  /** 去账号设置页（设置页进入） */
  goAccountSetting(options?: NavOptions): void {
    this.jump(RouteContracts.AccountSettingPage, undefined, LaunchMode.STANDARD, options)
  }

  /** 去隐私设置页（设置页进入） */
  goPrivacySetting(options?: NavOptions): void {
    this.jump(RouteContracts.PrivacySettingPage, undefined, LaunchMode.STANDARD, options)
  }

  /** 去关于我们页（设置页进入） */
  goAboutUs(options?: NavOptions): void {
    this.jump(RouteContracts.AboutUsPage, undefined, LaunchMode.STANDARD, options)
  }

  /**
   * 去短信验证码页
   * @param phone      接收验证码的手机号
   * @param modifyType 验证场景（登录 / 修改手机号等），不传按登录处理
   */
  goSmsVerify(phone: string, modifyType?: PhoneModifyType, options?: NavOptions): void {
    const params = new SmsVerifyPageParams()
    params.phone = phone
    params.modifyType = modifyType
    this.jump(RouteContracts.SmsVerifyPage, params, LaunchMode.STANDARD, options)
  }

  /**
   * 去内嵌网页页（服务协议 / 隐私政策 / 活动页等）
   * @param title 标题栏文案，字符串或资源
   * @param url   网页地址，字符串或资源
   */
  goWebPage(title: string | Resource, url: string | Resource, options?: NavOptions): void {
    const params = new WebPageParams()
    params.title = title
    params.url = url
    this.jump(RouteContracts.WebPage, params, LaunchMode.STANDARD, options)
  }

  /**
   * 去图片预览页
   * @param data      图片地址集合
   * @param pageIndex 初始展示的下标，默认第一张
   */
  goPoster(data: Array<string>, pageIndex: number = 0, options?: NavOptions): void {
    const params = new PosterPageParams()
    params.data = data
    params.pageIndex = pageIndex
    this.jump(RouteContracts.PosterPage, params, LaunchMode.STANDARD, options)
  }

  /**
   * 去老系统商品详情页
   * @param productId 商品 entityId
   */
  goOldProductDetail(productId: string, options?: NavOptions): void {
    const params = new OldProductDetailParams()
    params.productId = productId
    this.jump(RouteContracts.OldProductDetailPage, params, LaunchMode.STANDARD, options)
  }

  /**
   * 去老系统销售商店铺页
   * @param storeId 店铺 id
   */
  goOldStore(storeId: string, options?: NavOptions): void {
    const params = new OldStorePageParams()
    params.storeId = storeId
    this.jump(RouteContracts.OldStorePage, params, LaunchMode.STANDARD, options)
  }

  /** 返回上一页：页面里的关闭 / 返回按钮统一调这里，不再直接调 RouterModule.back() */
  back(): void {
    RouterModule.get().back()
  }
}

export default new NavigationUtils()