# 代码模板

模板取自本工程现有实现，可直接照抄替换名字。**页面形态以 `lib_common/src/main/ets/pages/WebPage.ets` 为母本**（其余参考 `SmsVerifyPage`、`SelectCityPage`、`CommonConfirmDialog`、`ToolBar`）。尺寸示例按 **375 稿 ×2** 换算。

## 1. 页面（新页面标准形态）

`module_xxx/src/main/ets/pages/XxxPage.ets`

```ts
/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SettingPage
 * Author: Victor
 * Date: 2026/11/30 16:00
 * Description: 设置页：分组入口列表
 * -----------------------------------------------------------------
 */
import { Constants, RouterModule, RouteContracts, SettingPageParams } from 'lib_core_model'
import { lpx2fp, NavigationUtils, ToastUtils, ToolBar } from 'lib_common'
import SettingCell from '../widget/SettingCell'

@Builder
export function SettingPageBuilder(name: string, param: Object) {
  SettingPage()
}

@Component
export struct SettingPage {
  navPathStack = RouterModule.get().navStack
  private TAG = 'SettingPage'

  @State params: SettingPageParams = new SettingPageParams()

  build() {
    NavDestination() {
      Column() {
        // 设计稿的 NavBar → 工程 ToolBar（高度 118lpx + 顶部避让 80lpx）
        ToolBar({ title: '设置' })

        Scroll() {
          Column({ space: $r('app.string.lpx_16') }) {   // 分空间距 8 → 16lpx
            this.firstGroup()
            this.secondGroup()
          }
          .width(Constants.FULL_PARENT)
          .padding({ left: $r('app.string.lpx_24'), right: $r('app.string.lpx_24') })  // 12 → 24lpx
          .margin({ top: $r('app.string.lpx_16') })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .backgroundColor($r('app.color.color_F9F9FB'))    // 设计稿根 Frame fill：Gray1
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack
      // 参数读取收口到 RouterModule.paramOf，缺失时给默认值
      this.params = RouterModule.get().paramOf(context, RouteContracts.SettingPage) ?? new SettingPageParams()
    })
    // 页面级副作用（刷新数据 / 弹键盘 / 弹窗）放这里，不放 aboutToAppear
    .onShown(() => {
    })
    .onHidden(() => {
    })
  }

  /** 第一组：门店设置（单行卡片） */
  @Builder firstGroup() {
    Column() {
      SettingCell({
        title: '门店设置',
        arrow: true,
        onCellClick: () => {
          // 示例：goStoreSetting 需先在 lib_common/utils/NavigationUtils 补上，工程目前没有该路由
          NavigationUtils.goStoreSetting()
        }
      })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_18'))            // 9 → 18lpx
    .clip(true)
  }

  /** 第二组：账号与安全 / 支付密码管理（组内带分割线） */
  @Builder secondGroup() {
    Column() {
      SettingCell({
        title: '账号与安全',
        arrow: true,
        onCellClick: () => {
          NavigationUtils.goAccountSecurity()
        }
      })
      Divider()
        .strokeWidth($r('app.string.lpx_1'))
        .color($r('app.color.color_EFEFEF'))
        .margin({ left: $r('app.string.lpx_32') })
      SettingCell({
        title: '支付密码管理',
        arrow: true,
        onCellClick: () => {
          NavigationUtils.goPayPassword()
        }
      })
    }
    .width(Constants.FULL_PARENT)
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_18'))
    .clip(true)
  }
}
```

要点：

- **页面文件 = `XxxPageBuilder` + `XxxPage` struct，两者同文件、Builder 写在 struct 之前**，照 `WebPage.ets` 的形态：

```ts
@Builder
export function SettingPageBuilder(name: string, param: Object) {
  SettingPage()
}

@Component
export struct SettingPage { /* ... */ }
```

- Builder 签名固定 `(name: string, param: Object)`（`router_map.buildFunction` 按名字找它，签名不对或没导出就白屏）；struct 用 `export struct`，不用 `export default`。
- 页面固定成员：`navPathStack = RouterModule.get().navStack`、`private TAG = 'SettingPage'`，有参时 `@State params: SettingPageParams = new SettingPageParams()`。
- 结构固定 `NavDestination > Column { ToolBar, 内容 }`，内容超一屏用 `Scroll + layoutWeight(1)`。
- `@Builder` 拆分组，页面 build 不超过一屏长度；`@Builder` 内不要再套 `NavDestination`。
- 同一行内的多段文本（如「合计 ¥128.00」）用 `Text() { Span(); Span() }`；「小图标 + 一行文字」用 `Text() { ImageSpan().verticalAlign(ImageSpanAlignment.CENTER); Span() }`；都不要用 `Row` 拼多个 `Text` / `Image`。只有需要两端对齐、`layoutWeight`、独立热区或「图标 + 多行文字列」时才上容器（边界见 `design-to-arkui-mapping.md` 第 2.2 / 2.3 节）。
- 状态用 `@State`，跨组件共享用 `@Link`；不要给子组件私有 `@State` 存页面数据。
- 分组卡片那一层 `Column` 是**必要的**（承载白底 + 圆角 + `clip(true)`），不要再往里套「间距 `Column`」：间距直接用同层的 `space` / `.padding()`。
- `@Builder` 只是把 build 拆短，**不要因为拆了 `@Builder` 就在里面再包一层 `Column`**；一层能排完就一层。

## 2. 模块内组件

`module_xxx/src/main/ets/widget/SettingCell.ets`（不导出到 `Index.ets`，不进 `router_map.json`）

```ts
/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: SettingCell
 * Author: Victor
 * Date: 2026/11/30 16:00
 * Description: 设置页行组件：标题 + 副标题 + 右侧值 + 箭头
 * -----------------------------------------------------------------
 */
import { Constants } from 'lib_core_model'
import { lpx2fp } from 'lib_common'

@Component
export default struct SettingCell {
  @Prop title: string = ''
  @Prop description?: string = ''
  @Prop note?: string = ''
  @Prop arrow: boolean = false
  @Prop leftIcon?: Resource = undefined
  /** 回调不能叫 onClick：与组件自带 onClick 属性重名会编译报错 */
  onCellClick: () => void = () => {
  }

  build() {
    Row({ space: $r('app.string.lpx_24') }) {          // gap 12 → 24lpx
      if (this.leftIcon) {
        Image(this.leftIcon)
          .width($r('app.string.lpx_48'))
          .height($r('app.string.lpx_48'))
          .objectFit(ImageFit.Contain)
      }

      Column({ space: $r('app.string.lpx_8') }) {
        Text(this.title)
          .width(Constants.FULL_PARENT)
          .fontSize(lpx2fp(32))                        // 16 → 32
          .padding({ top: $r('app.string.lpx_8'), bottom: $r('app.string.lpx_8') }) // 行高 24 → (24-16)/2
          .fontWeight(FontWeight.Medium)               // 500
          .fontColor($r('app.color.color_1A1A1A'))
        if (this.description !== '') {
          Text(this.description)
            .width(Constants.FULL_PARENT)
            .fontSize(lpx2fp(28))                      // 14 → 28
            .padding({ top: $r('app.string.lpx_8'), bottom: $r('app.string.lpx_8') }) // 行高 22 → (22-14)/2
            .fontColor($r('app.color.color_8B8D98'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      if (this.note !== '') {
        Text(this.note)
          .fontSize(lpx2fp(28))
          .padding({ top: $r('app.string.lpx_8'), bottom: $r('app.string.lpx_8') }) // 行高 22 → (22-14)/2
          .fontColor($r('app.color.color_8B8D98'))
      }

      if (this.arrow) {
        // 箭头用设计稿导出的 ic_arrow_right（落在本模块 media，18×18 设计稿 @3x 导出），不复用返回图标
        Image($r('app.media.ic_arrow_right'))
          .width($r('app.string.lpx_36'))
          .height($r('app.string.lpx_36'))
          .objectFit(ImageFit.Contain)
      }
    }
    .width(Constants.FULL_PARENT)
    .padding({
      left: $r('app.string.lpx_32'),                   // 16 → 32
      right: $r('app.string.lpx_32'),
      top: $r('app.string.lpx_28'),                    // 14 → 28
      bottom: $r('app.string.lpx_28')
    })
    .alignItems(VerticalAlign.Center)
    .stateStyles({
      pressed: {
        .backgroundColor($r('app.color.color_F9F9FB'))
      },
      normal: {
        .backgroundColor($r('app.color.white'))
      }
    })
    .onClick(() => {
      this.onCellClick()
    })
  }
}
```

要点：组件只展示 + 上抛事件；文案/图标来自入参；按压态用 `stateStyles`。

- 回调字段名用 `onCellClick` / `onXxxClick`，**不能叫 `onClick`**：会与组件自带的 `onClick` 属性冲突，编译报 `Property 'onClick' ... is not assignable to the same property in base type`。

- 文本行高**不写 `.lineHeight()`**：设计稿 `lineHeight` 换成上下 padding `(lineHeight - fontSize) / 2`（上例 24/16、22/14 均 → `lpx_8`）；行盒写死会在换字体 / 大字号下裁切。

- `leftIcon` 是「图标 + 两行文字」，**保留 `Row` + `Image`**（写进 `Text` 就必须用 `ImageSpan`，但它管不了上下两行的独立样式）。
- 行内图标（箭头 / `leftIcon`）的切图从 Figma 直导 3 倍图、放**本模块** `media`；**不要旋转复用返回键**，也不要复制 `lib_common` 的图（返回键只属于 `ToolBar`）。
- 若单元格里还有「小图标 + 一行文字」的小标签（如「新客」「限时」），该标签内部用 `Text` + `ImageSpan`，不要因此再加一层 `Row`。

## 3. 列表页（下拉刷新默认 `SwipeRefreshLayout`；分页才 `LMList`）

先看接口再选组件：

| 接口形态 | 用哪个 |
| --- | --- |
| 一次返回全量，只需下拉刷新 | `SwipeRefreshLayout`（内容 / 加载 / 失败三态，空态自绘） |
| 带 `pageNo` / `pageSize` / `hasMore`，需要上拉加载更多 | `LMList`（加载 / 失败 / 空 / 到底四态 + 上拉加载） |

两者都由 `RefreshConfig.pageState` 决定出内容 / 加载 / 失败，页面声明 `@State refreshConfig: RefreshConfig<T>` 传入（组件内部是 `@Link`）。

### 3.1 默认：`SwipeRefreshLayout`（非分页）

```ts
import { ApiError, Constants, StoreChooseInfo, StoreVM } from 'lib_core_model'
import { lpx2fp, RefreshConfig, SwipeRefreshLayout, ToastUtils, ToolBar } from 'lib_common'

@Component
export struct StoreListPage {
  private TAG = 'StoreListPage'

  /** 非分页：列表数据自己持有，refreshConfig 只管内容 / 加载 / 失败三态 */
  @State storeList: StoreChooseInfo[] = []
  @State refreshConfig: RefreshConfig<object> = new RefreshConfig<object>()

  private loadData(): void {
    StoreVM.sendStoreListRequest().then((list: StoreChooseInfo[]) => {
      this.storeList = list ?? []
      this.refreshConfig.setRefreshStatus(true)
    }).catch((err: ApiError) => {
      this.refreshConfig.setRefreshStatus(false)
      ToastUtils.show(err.message)
    })
  }

  build() {
    NavDestination() {
      Column() {
        ToolBar({ title: '选择门店' })
        SwipeRefreshLayout({
          refreshConfig: this.refreshConfig,
          itemLayout: (): void => this.itemLayout(),
          onRefresh: () => {
            this.loadData()
          }
        })
          .width(Constants.FULL_PARENT)
          .layoutWeight(1)
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
      .backgroundColor($r('app.color.color_F9F9FB'))
    }
    .hideTitleBar(true)
    .onShown(() => {
      this.loadData()
    })
  }

  /** 内容整体作为 SwipeRefreshLayout 的 ListItem 随外层滚动；空态在这里自绘 */
  @Builder itemLayout() {
    if (this.storeList.length === 0) {
      Column() {
        Text('暂无数据')
          .fontSize(lpx2fp(28))
          .fontColor($r('app.color.color_999999'))
      }
      .width(Constants.FULL_PARENT)
      .height($r('app.string.lpx_400'))
      .justifyContent(FlexAlign.Center)
    } else {
      Column({ space: $r('app.string.lpx_16') }) {
        ForEach(this.storeList, (item: StoreChooseInfo) => {
          this.storeCell(item)
        }, (item: StoreChooseInfo) => `${item.storeId ?? ''}`)
      }
      .width(Constants.FULL_PARENT)
      .padding({ left: $r('app.string.lpx_24'), right: $r('app.string.lpx_24'), bottom: $r('app.string.lpx_24') })
    }
  }

  @Builder storeCell(item: StoreChooseInfo) {
    Text(item.storeName ?? '')
      .width(Constants.FULL_PARENT)
      .padding($r('app.string.lpx_32'))
      .fontSize(lpx2fp(28))
      .fontColor($r('app.color.color_1A1A1A'))
      .backgroundColor($r('app.color.white'))
      .borderRadius($r('app.string.lpx_18'))
  }
}
```

- `refreshConfig` 必须 `@State`；组件内部 `@Link`，父级不加装饰器下拉状态不刷新。
- 内容区**不要再套一层可滚动的 `List`**：外层就是 List，内部用 `Column` + `ForEach`（key 必填）。确需内层列表（如 `SelectCityPage`）时要给高度并确认无双滚动。
- 空态、到底文案 `SwipeRefreshLayout` 都不内置：空态在 `itemLayout` 里按 `data.length === 0` 画；不分页所以没有「到底」行。
- 静态内容页（宫格 / 表单）也要下拉刷新时，`aboutToAppear()` 里先 `refreshConfig.setRefreshStatus(true)` 进内容态，请求失败保留旧数据（参考 `MeTabContent`）。

### 3.2 分页 / 上拉加载更多：`LMList`

`LMList` 自带加载中 / 失败 / 空数据 / 到底四个视图与上拉加载；页面只负责拉数据，分页字段交给 `RefreshConfig`：

```ts
import { ApiError, Constants, GoodsInfo, GoodsVM } from 'lib_core_model'
import { LMList, lpx2fp, RefreshConfig, ToolBar } from 'lib_common'

@Component
export struct GoodsListPage {
  @State refreshConfig: RefreshConfig<GoodsInfo> = new RefreshConfig<GoodsInfo>()

  /** 下拉刷新：当前页归 1，整表替换 */
  private reload(): void {
    this.refreshConfig.currentPage = 1
    this.loadPage()
  }

  /** 首屏 / 下拉 / 上拉共用；currentPage 由组件在触发时维护 */
  private loadPage(): void {
    GoodsVM.sendGoodsListRequest(this.refreshConfig.currentPage).then((list: GoodsInfo[]) => {
      this.refreshConfig.setData(list, true)
    }).catch((err: ApiError) => {
      this.refreshConfig.setData([], false)
    })
  }

  build() {
    NavDestination() {
      Column() {
        ToolBar({ title: '商品' })
        LMList({
          refreshConfig: this.refreshConfig,
          itemLayout: (item: object, index: number) => {
            this.itemLayout(item as GoodsInfo, index)
          },
          emptyLayout: () => {
            this.emptyLayout()
          },
          onRefresh: (): void => {
            this.reload()
          },
          onLoadMore: (): void => {
            this.loadPage()
          }
        })
          .layoutWeight(1)
      }
      .width(Constants.FULL_PARENT)
      .height(Constants.FULL_PARENT)
    }
    .hideTitleBar(true)
    .onShown(() => {
      this.reload()
    })
  }

  @Builder itemLayout(item: GoodsInfo, index: number) {
    // 行内只有一个文本时不要再包一层 Row：宽度 / 内边距直接挂 Text
    Text(item.name ?? '')
      .width(Constants.FULL_PARENT)
      .padding($r('app.string.lpx_32'))
      .fontSize(lpx2fp(28))
      .fontColor($r('app.color.color_1A1A1A'))
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
  }

  @Builder emptyLayout() {
    Text('暂无数据')
      .fontSize(lpx2fp(28))
      .fontColor($r('app.color.color_999999'))
  }
}
```

- `currentPage` 的递增 / 归 1 由组件内部（`PullUpLoadMore` / `PullDownRefresh`）完成，页面**不要自己 `++`**；只在 `reload()` 里显式置 1。
- `setData(list, true)` 会按 `currentPage === 1` 判断「替换」还是「追加」，并据 `list.length >= PAGE_SIZE` 自动更新 `hasMore`；失败用 `setData([], false)` 进失败视图。
- `emptyLayout` / `loadEndLayout` / `headerLayout` 不传时用内置空态 / 到底视图 / 空占位。

## 4. 新建页面的落地顺序（照这个顺序做，别跳步）

新页面创建后必须走完下面六步，缺任何一步都只表现为**运行时白屏或跳不过去**，编译不报错。页面形态照 `lib_common/src/main/ets/pages/WebPage.ets`。

| 步 | 改哪 | 改什么 |
| --- | --- | --- |
| ① | 模块 `pages/XxxPage.ets` | 页面 struct + **同文件内的 `XxxPageBuilder`**（见第 1 节） |
| ② | 模块 `resources/base/profile/router_map.json` | 注册 `name` / `pageSourceFile` / `buildFunction` / `data.description` |
| ③ | `lib_core_model/router/RouterPath.ets` | 加路由名常量 |
| ④ | `lib_core_model/router/RouteContracts.ets` | 加契约 `new Route<T>(...)` |
| ⑤ | `lib_core_model/router/RouteParams.ets` | 有参页面加参数类（无参跳过） |
| ⑥ | `lib_common/utils/NavigationUtils.ets` | 加 `goXxx()` 跳转入口 |

**① 页面 + Builder**：见第 1 节，`export function XxxPageBuilder(name: string, param: Object)` 必须在页面文件里导出。

**② `module_xxx/src/main/resources/base/profile/router_map.json`**

```json
{
  "routerMap": [
    {
      "name": "SettingPage",
      "pageSourceFile": "src/main/ets/pages/SettingPage.ets",
      "buildFunction": "SettingPageBuilder",
      "data": {
        "description": "this is module_me SettingPage"
      }
    }
  ]
}
```

- `pageSourceFile` 相对模块根，`.ets` 后缀不能省；`buildFunction` 必须等于页面里导出的 Builder 函数名。
- `data.description` 按工程惯例补上（`this is {模块} {页面}`）。
- 模块 `module.json5` 必须已有 `"routerMap": "$profile:router_map"`（HSP 漏配 = 跳转后白屏）。
- 空模块（现在的 `module_me` / `module_home` / `module_dish` / `module_shopping_cart`）里是 `{ "routerMap": [] }`，把条目插进数组。

**③ `lib_core_model/src/main/ets/router/RouterPath.ets`**

```ts
/** 设置页 */
static readonly SETTING_PAGE = 'SettingPage'
```

写在 `export default class RouterPath` 内，与既有常量同风格（全大写 + `_PAGE` 后缀）。

**④ `lib_core_model/src/main/ets/router/RouteContracts.ets`**

```ts
// 无参
static readonly SettingPage = new Route<void>(RouterPath.SETTING_PAGE)
// 有参
static readonly SettingPage = new Route<SettingPageParams>(RouterPath.SETTING_PAGE)
```

- 必须用 **`new Route<T>(RouterPath.X)`**（工程现状），不要写成 `{ name: RouterPath.X }` 对象字面量。
- 有参页面的参数类 import 加到文件头 `import { ... } from './RouteParams'` 那一行。

**⑤ `lib_core_model/src/main/ets/router/RouteParams.ets`（有参才需要）**

```ts
/** 设置页参数 */
export class SettingPageParams {
  from?: string//来源标识
}
```

**⑥ `lib_common/src/main/ets/utils/NavigationUtils.ets`**

```ts
/** 跳设置页 */
goSetting(options?: NavOptions): void {
  const params = new SettingPageParams()
  this.jump(RouteContracts.SettingPage, params, LaunchMode.STANDARD, options)
}
```

- 一律走私有 `jump(route, param, launchMode, options)`，不要自己写 `RouterModule.get().push`。
- 启动流程（闪屏 → 主页 / 选择城市）用 `LaunchMode.POP_TO_SINGLETON`，普通业务页 `STANDARD`。
- 参数在 `goXxx()` 内部组装（`new XxxParams()` + 逐字段赋值），页面只调 `NavigationUtils.goSetting()`。
- 参数类 import 加进文件头 `from 'lib_core_model'` 那组。

一致性：`router_map.name`、`RouterPath` 常量的值、`RouteContracts` 的字段名三处对齐，`buildFunction` = 页面导出的 Builder 名。**漏改编译不报错，只白屏**。

新增页面自查：

- [ ] 页面文件里有 `export function XxxPageBuilder(name: string, param: Object)`
- [ ] `router_map.json` 的 `name` / `pageSourceFile` / `buildFunction` 与实际一致，`data.description` 已写
- [ ] 模块 `module.json5` 有 `"routerMap": "$profile:router_map"`
- [ ] `RouterPath` 有常量、`RouteContracts` 有 `new Route<T>(...)`
- [ ] `NavigationUtils` 有 `goXxx()`，页面不直接调 `RouterModule.get().push`

## 5. 动态弹窗

`module_xxx/src/main/ets/dialog/XxxDialog.ets`

```ts
import { Constants } from 'lib_core_model'
import { DialogHolder, lpx2fp } from 'lib_common'

/** 弹窗参数 */
export class XxxDialogParams {
  title: string = ''
  confirm: () => void = () => {
  }
}

@Component
struct XxxDialogContent {
  params: XxxDialogParams = new XxxDialogParams()

  build() {
    Column() {
      Text(this.params.title)
        .fontSize(lpx2fp(36))
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.color_1A1A1A'))
      Text('确定')
        .width(Constants.FULL_PARENT)
        .height($r('app.string.lpx_80'))
        .margin({ top: $r('app.string.lpx_48') })
        .backgroundColor($r('app.color.color_FF5B15'))
        .borderRadius($r('app.string.lpx_12'))
        .fontSize(lpx2fp(32))
        .fontColor($r('app.color.white'))
        .textAlign(TextAlign.Center)
        .onClick(() => {
          xxxDialog.close()
          this.params.confirm()
        })
    }
    .width('90%')
    .padding($r('app.string.lpx_48'))
    .backgroundColor($r('app.color.white'))
    .borderRadius($r('app.string.lpx_24'))
  }
}

@Builder
function XxxDialogBuilder(params: XxxDialogParams) {
  XxxDialogContent({ params: params })
}

const xxxDialog = new DialogHolder<XxxDialogParams>(wrapBuilder(XxxDialogBuilder))
export default xxxDialog
```

页面调用：

```ts
const params = new XxxDialogParams()
params.title = '确认删除？'
params.confirm = () => {
  this.deleteItem()
}
// 需要被新页面覆盖时传页面自己的 UIContext 与 NavDestination id
xxxDialog.show(params, { uiContext: this.getUIContext(), ownerNavId: 'setting' })
```

- 通用弹窗直接用 `CommonConfirmDialog` / `CommonTipDialog` / `LoadingDialog`，不要重复造。
- 依赖业务 VM 的弹窗放**使用它的模块**（如 `module_login/dialog/SliderVerifyDialog`），不进 `lib_common`。

## 6. Tab 内容（四个 Tab 模块）

`module_xxx/src/main/ets/widget/XxxTabContent.ets`

```ts
@Builder
export function XxxTabView() {
  XxxTabContent()
}

@Component
export struct XxxTabContent {
  build() {
    Column() {
      /* 本 Tab 自身内容 */
    }
    .width(Constants.FULL_PARENT)
    .height(Constants.FULL_PARENT)
  }
}
```

- 工具栏、底色、登录引导条由 `lib_common/widget/tab/BottomTabHost` 按 `TabSpec` 渲染，**Tab 内容里不要再画标题栏**。
- 新增 Tab 项改 `entry/model/NewHomeTabs`（`NEW_TABS`）或 `module_old/model/OldHomeTabs`（`OLD_TABS`），`id` 必须取 `TabIds`，禁止用数组下标判 Tab。

## 7. import 顺序

```ts
import { window } from '@kit.ArkUI'                       // 三方 SDK
import { Constants, RouterModule } from 'lib_core_model'  // 工程内包
import { lpx2fp, ToolBar } from 'lib_common'              // 工程内包
import SettingCell from '../widget/SettingCell'           // 模块内相对路径
```

三组之间不留空行，组内保持原序；同模块默认导出的文件用 `import X from './Xxx'`。

## 8. 提交前自查

- [ ] 换算过的每个数字都能在设计稿上找到来源（或在待确认清单里）
- [ ] 页面/组件文件名与 struct 名一致，页面名以 `Page` 结尾
- [ ] 页面文件内的 `XxxPageBuilder` 已导出，签名 `(name: string, param: Object)`
- [ ] 新建页面六步齐全：页面 + Builder → `router_map.json` → `RouterPath` → `RouteContracts` → `RouteParams` → `NavigationUtils.goXxx()`
- [ ] 页面不直接调 `RouterModule.get().push`，跳转走 `NavigationUtils`
- [ ] 没有复制的 `@Entry`，页面必须是 `NavDestination`
- [ ] 业务请求走 VM，页面不出现 `HttpClient` / `DS` 直调
- [ ] 单模块 `assembleHsp` 通过
