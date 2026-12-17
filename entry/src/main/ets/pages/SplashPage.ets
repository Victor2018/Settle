/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SplashPage
 * Author: Victor
 * Date: 2026/11/27 15:52
 * Description: 启动闪屏页：闪屏广告请求、隐私政策弹窗与主干跳转入口。
 *              闪屏是应用启动的第一站（先于任何业务模块），跳转目标是新系统首页 / 老系统首页 / 选址页，
 *              横向跨越所有业务模块，故归属最上层 entry；lib_common 只保留通用 UI 能力，不承载业务页面。
 *              首启隐私弹窗使用 lib_common 的通用 PrivacyPolicyDialog（其他模块后续也要用），
 *              页面 show() 时传自身 NavDestination 的 id，弹窗悬浮在本页层级。
 * -----------------------------------------------------------------
 */

import { AppModule, Constants, Logger, OldSysVM, PreferenceUtil, RouterModule } from 'lib_core_model'
import { AppUtil, lpx2fp, NavigationUtils, PrivacyPolicyDialog, PrivacyPolicyDialogParams, TimeModule, ToastUtils } from 'lib_common'
import { SplashInfo } from '../model/SplashInfo'

@Builder
export function SplashPageBuilder(name: string, param: Object) {
  SplashPage()
}

@Component
struct SplashPage {
  navPathStack = RouterModule.get().navStack;
  private TAG = 'SplashPage'
  private readonly mNavDestinationId: string = 'splash_nav_destination';
  private swiperController: SwiperController = new SwiperController()
  @State hasAgreePrivacy: boolean = false//是否同意隐私政策
  @State enterAppBtnVisible: boolean = false//进入app按钮是否可见
  @State enterAppBtnOpacity: number = 0//进入app按钮透明度
  @State countDownSeconds: number = 3;
  // 倒计时定时器在 TimeModule 中登记，页面隐藏 / 销毁 / 跳转时统一释放
  private readonly mCountDownKey: string = TimeModule.buildKey('SplashPage', 'countDown');
  @State mAdUrl: string = '';

  splashImageArray: Array<SplashInfo> = [
    new SplashInfo('1', '第一张图片标题', $r('app.media.img_splash1')),
    new SplashInfo('2', '第二张图片标题', $r('app.media.img_splash2')),
    new SplashInfo('3', '第三张图片标题', $r('app.media.img_splash3'))
  ]

  // 老系统广告：有广告则倒计时展示，无广告或请求失败直接进首页
  private async sendSplashAdRequest(): Promise<void> {
    Logger.info(this.TAG, 'sendSplashAdRequest()......')
    try {
      const data = await OldSysVM.sendSplashAdRequest('2', '1')
      const count = data.list?.length ?? 0
      Logger.info(this.TAG, 'sendSplashAdRequest()......count = ' + count)
      if (count > 0) {
        this.mAdUrl = data.list?.[0].image ?? ''
        this.startCountDown()
        return
      }
      this.toMainPage()
    } catch (err) {
      // VM 失败统一 reject ApiError（普通类，非 Error 子类），message 与 Error.message 同名，这里按 Error 读取
      const error = err as Error
      Logger.error(this.TAG, `sendSplashAdRequest failed, message = ${error.message}`)
      ToastUtils.show(error.message)
      this.toMainPage()
    }
  }

  aboutToAppear(): void {
    Logger.info(this.TAG, 'aboutToAppear()......')
    this.initStartup()
  }

  // 启动流程：未同意隐私政策先弹协议，同意后按系统标识决定直接进首页还是先播广告
  private async initStartup(): Promise<void> {
    const hasAgreePrivacy = await PreferenceUtil.getBoolean(Constants.HAS_AGREE_PRIVACY_KEY)
    Logger.info(this.TAG, 'hasAgreePrivacy = ' + hasAgreePrivacy)
    this.hasAgreePrivacy = hasAgreePrivacy
    if (!hasAgreePrivacy) {
      this.showPrivacyPolicyDialog()
      return
    }

    const systemFlag: number = await AppModule.getSystemFlag()
    Logger.info(this.TAG, 'systemFlag = ' + systemFlag)
    // 新系统直接进入首页，老系统请求老系统的广告页面展示广告后进入老系统首页
      this.sendSplashAdRequest()
  }

  private showPrivacyPolicyDialog() {
    // 内嵌到本页 NavDestination 层级，弹窗随本页一起被上层页面覆盖
    PrivacyPolicyDialog.show(new PrivacyPolicyDialogParams(() => {
      AppUtil.exitApp()
    }, () => {
      this.saveAgreePrivacy()
    }), { uiContext: this.getUIContext(), ownerNavId: this.mNavDestinationId })
  }

  private handleHidden() {
    this.stopCountDown()
  }

  private startCountDown() {
    if (!TimeModule.isRunning(this.mCountDownKey)) {
      TimeModule.setInterval(this.mCountDownKey, () => {
        this.countDownSeconds--;
        if (this.countDownSeconds < 0) {
          return
        }
        if (this.countDownSeconds == 0) {
          this.toMainPage()
        }
      }, Constants.AD_INTERVAL_TIME);
    }
  }

  private stopCountDown() {
    TimeModule.clear(this.mCountDownKey)
  }

  toMainPage() {
    Logger.error(this.TAG, 'toMainPage()......')
    this.stopCountDown()
    NavigationUtils.goMain({ replace: true, animated: false })
  }

  saveAgreePrivacy() {
    PreferenceUtil.put(Constants.HAS_AGREE_PRIVACY_KEY, true)
  }

  aboutToDisappear() {
    // 页面销毁时先停倒计时，再释放弹窗内容节点，避免残留
    this.stopCountDown()
    PrivacyPolicyDialog.close()
  }

  build() {
    NavDestination(){
      if (this.hasAgreePrivacy) {
        this.adContent()
      } else {
        this.splashGuideContent()
      }
    }
    .id(this.mNavDestinationId)
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack;
    })
    .onHidden(() => {
      this.handleHidden()
    })
    .onBackPressed(() => {
      AppUtil.exitApp()
      return true
    })
  }

  @Builder adContent() {
    Stack({ alignContent: Alignment.TopEnd }) {

      Image($r('app.media.img_splash'))
        .width(Constants.FULL_PARENT)
        .height(Constants.FULL_PARENT)

      Column() {

        Image(this.mAdUrl)
          .width(Constants.FULL_PARENT)
          .layoutWeight(1)

        Row() {
          Image($r('app.media.ic_splash_logo'))
            .width($r('app.string.lpx_120'))
            .height($r('app.string.lpx_120'))

          Column() {
            Text('选好课 上获课')
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.color_333333'))
              .fontSize(lpx2fp(40))
              .textAlign(TextAlign.Start)

            Text('中国知识付费交易市场')
              .fontColor($r('app.color.color_777777'))
              .fontSize(lpx2fp(32))
              .textAlign(TextAlign.Start)
              .margin({top:$r('app.string.lpx_5')})
          }
          .margin({left:$r('app.string.lpx_24')})
          .alignItems(HorizontalAlign.Start)

        }
        .width(Constants.FULL_PARENT)
        .height('20%')
        .backgroundColor($r('app.color.white'))
        .justifyContent(FlexAlign.Center)
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)

      Text($r('app.string.advertising_text_title', this.countDownSeconds))
        .fontColor($r('app.color.white'))
        .fontSize(lpx2fp(24))
        .backgroundColor($r('app.color.color_33000000'))
        .border({
          radius: $r('app.string.lpx_8')
        })
        .margin({
          top: $r('app.string.lpx_128'),
          right: $r('app.string.lpx_32')
        })
        .padding({
          left: $r('app.string.lpx_12'),
          top: $r('app.string.lpx_8'),
          right: $r('app.string.lpx_12'),
          bottom: $r('app.string.lpx_8')
        })
        .onClick(() => {
          this.toMainPage()
        })
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
  }

  @Builder splashGuideContent() {
    Stack({ alignContent: Alignment.Bottom }) {
      Swiper(this.swiperController) {
        ForEach(this.splashImageArray, (item: SplashInfo) => { // ForEach循环渲染 item即是imageArray数组的每一项
          Image(item.image)
            .objectFit(ImageFit.Fill) // 图片铺满
            .width(Constants.FULL_PARENT)
            .height(Constants.FULL_PARENT) // 固定高度
        })
      }
      .cachedCount(3)
      .index(0)
      .autoPlay(false)
      .interval(1000)
      .indicator( // 设置圆点导航点样式
        new DotIndicator()
          .itemWidth($r('app.string.lpx_16'))
          .itemHeight($r('app.string.lpx_16'))
          .selectedItemWidth($r('app.string.lpx_16'))
          .selectedItemHeight($r('app.string.lpx_16'))
          .color($r('app.color.color_1400001E'))
          .selectedColor($r('app.color.color_ED1B24'))
          .bottom($r('app.string.lpx_60'))
      )
      .loop(false)
      .duration(300)
      .itemSpace(0)
      .effectMode(EdgeEffect.None)
      .curve(Curve.Linear)
      .displayMode(SwiperDisplayMode.Stretch)
      .onChange((index: number) => {
        this.enterAppBtnVisible = index == 2
        if (this.enterAppBtnVisible) {
          this.enterAppBtnOpacity = 1
        } else {
          this.enterAppBtnOpacity = 0
        }
      })
      Button($r('app.string.click_launch_app'))
        .width('70%')
        .height($r('app.string.lpx_88'))
        .margin({ bottom: $r('app.string.lpx_120') })
        .backgroundColor($r('app.color.color_FF3C00'))
        .fontWeight(FontWeight.Bold)
        .fontSize(lpx2fp(32))
        .fontColor($r('app.color.white'))
        .visibility(this.enterAppBtnVisible ? Visibility.Visible : Visibility.Hidden)
        .margin({bottom:$r('app.string.lpx_150')})
        .opacity(this.enterAppBtnOpacity)
        .animation({
          duration: 1000, // 动画时长
          curve: Curve.FastOutSlowIn, // 动画曲线
          delay: 0, // 动画延迟
          iterations: 1, // 播放次数
          playMode: PlayMode.Normal // 动画模式
        }) // 对Button组件的宽高属性进行动画配置
        .onClick(() => {
          this.toMainPage()
        })
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
  }
}