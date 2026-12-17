# 设计元素 → ArkUI 组件

## 1. 基础映射

| 设计稿元素 | ArkUI 写法 | 备注 |
| --- | --- | --- |
| Frame（auto-layout vertical） | `Column()` | `padding` / `margin` / `space` 对应 Figma 的 `padding` / `gap` |
| Frame（auto-layout horizontal） | `Row()` | 两端对齐用 `.justifyContent(FlexAlign.SpaceBetween)` |
| Frame（`mode: none`，绝对定位） | `Stack()` 或 `RelativeContainer()` | 重叠层用 `Stack`，多锚点用 `RelativeContainer` |
| Text（单行 / 多行） | `Text()` | **同一视觉行内的多段文本一律 `Text() { Span()... }`**，不要用 `Row` 拼多个 `Text`；混图标用 `ImageSpan`；**不写 `.lineHeight()`**，行高换算成上下 padding（见第 5 节） |
| Rectangle / 分割线 | `Divider()` 或空 `Row().height(1)` | 分割线用 `Divider().color(...)`，1lpx 用 `$r('app.string.lpx_1')` |
| Image / Vector | `Image($r('app.media.xxx'))` | 一律带 `.objectFit(ImageFit.Contain)`，图标宽高都显式给；切图一律从 Figma 直接导 3 倍图，**禁止旋转 / 翻转复用**；返回键不落地（`ToolBar` 内置）。详见 5.1；**小图标与文字同行时用 `Text` + `ImageSpan`**（见 2.3），不要 `Row` 套 `Image` + `Text` |
| Input | `TextInput()` / `TextArea()` | 密码位 `type(InputType.Password)`；光标色 `.caretColor($r('app.color.color_FF3C00'))` |
| Checkbox | `Checkbox()` 或两态 `Image` | 勾选类设计稿多为两张切图（`chk_xxx_normal` / `chk_xxx_checked`），按工程现状用 `Image` |
| Switch | `Toggle({ type: ToggleType.Switch })` | 选中色 `.selectedColor($r('app.color.color_FF3C00'))` |
| Slider / 进度 | `Slider()` / `Progress()` | 轨道切图用 `blockImage` / `trackThickness` |
| 列表（可滚动，条目重复） | `List() { ForEach(...) { ListItem() {...} } }` | 必须写 key 生成函数；长列表才用 `LazyForEach` |
| 长内容页（非列表语义） | `Scroll() { Column() {...} }` | 页面级滚动，不要给 `Column` 套 `layoutWeight` 死高度 |
| 顶部标签 | `Tabs()` + `TabContent` | 顶部导航条样式自绘 `tabBar`，不要引入第三方库 |
| 底部导航 | 工程 `BottomTabHost` + `TabSpec` | 只在 `entry/model/NewHomeTabs`、`module_old/model/OldHomeTabs` 配置，页面里不画 TabBar |
| 系统状态栏 / Home Indicator | **不落地** | 系统绘制；顶部避让已在 `ToolBar`（`padding top 80lpx`）内，底部用安全区或页面内边距 |
| 弹窗 / 半屏浮层 | 工程 `DialogHolder` 体系 | 见 `page-templates.md` 第 5 节 |

## 2. 容器选择规则

1. **文本优先 `Text` + `Span`**：同一视觉行（同一基线）内的多段文本，不管字号 / 颜色 / 字重是否不同，一律用一个 `Text()` 装 `Span()`，**不要 `Row() { Text(); Text() }`**。典型：标签+值、金额+单位、前缀+高亮片段、名称+数量。（适用边界见 2.1）
2. **单子节点不包容器**：`Row() { Text(...) }` / `Column() { Image(...) }` 这类只装一个子节点的容器一律删掉，把 `.width()` / `.padding()` / `.margin()` 直接挂到子节点上。
3. **先看方向**：纵向 `Column`、横向 `Row`、重叠 `Stack`。不要一律 `RelativeContainer`。
4. **一层能做的不要两层**：同方向嵌套、样式包裹层、「间距 Frame」全部合并到一层（详见 2.4）；Figma 里为分组画的空 Frame 用 `margin` / `space` 表达，不生成空 `Column`。
5. **列表语义才用 `List`**：重复行（Cell、商品卡）用 `List` + `ListItem`；纯静态排版用 `Column`。
6. **拉伸用 `layoutWeight`，不写死宽高**：行内剩余空间给中间文本 `.layoutWeight(1)`，等价 Figma 的 `sizing: fill`。
7. **宽度 100% 用 `Constants.FULL_PARENT`**，不要手写 `'100%'`。

### 2.1 写法对照

```ts
// ❌ 三个 Text 拼一行：多一层容器、多三次布局
Row({ space: $r('app.string.lpx_8') }) {
  Text('合计').fontSize(lpx2fp(28)).fontColor($r('app.color.color_8B8D98'))
  Text('¥').fontSize(lpx2fp(24)).fontColor($r('app.color.color_FF3C00'))
  Text('128.00').fontSize(lpx2fp(36)).fontWeight(FontWeight.Bold).fontColor($r('app.color.color_FF3C00'))
}

// ✅ 同一行 → 一个 Text 承载，样式逐 Span 给（Text 上的样式只是默认值）
Text() {
  Span('合计 ').fontSize(lpx2fp(28)).fontColor($r('app.color.color_8B8D98'))
  Span('¥').fontSize(lpx2fp(24)).fontColor($r('app.color.color_FF3C00'))
  Span('128.00').fontSize(lpx2fp(36)).fontWeight(FontWeight.Bold).fontColor($r('app.color.color_FF3C00'))
}
```

### 2.2 Span / ImageSpan 做不到的情况（这些才保留容器）

| 场景 | 能不能用 Span | 正确写法 |
| --- | --- | --- |
| 上下两行（标题 + 副标题） | ✗ 只在一行内排布，控不了换行后的独立样式 | `Column() { Text(); Text() }` |
| 左右两端对齐 | ✗ `Text` 内部没有主轴 | `Row() { Text(); Text() }.justifyContent(FlexAlign.SpaceBetween)` |
| 中间片段占满剩余宽度 | ✗ `Span` 不支持 `width` / `layoutWeight` | `Row` + 中间 `Text().layoutWeight(1)` |
| 片段只要文字可点 | ✓ `Span().onClick()` 可用 | 继续用 `Text` + `Span`；工程实例：`module_login/pages/LocationCityPage` 的「打开定位」片段 |
| 片段要按压背景 / 大热区 | ✗ 热区只有文字本身，Span 没有背景与 `stateStyles` | `Row` + `Text().onClick().stateStyles()` |
| 片段要单独省略号 | ✗ `maxLines` / `textOverflow` 作用于整个 `Text` | 拆成独立 `Text` |
| 小图标与文字同行、整体点击 | ✓ `ImageSpan` + `.verticalAlign()` | 一个 `Text`，见 2.3 |
| 图标要独立点击 / 独立按压态 / 独立背景 | ✗ 交互落在外层 `Text` 上 | `Row() { Image(); Text() }` |
| 图标 + 多行文字列（Cell 左图标） | ✗ 文字本身是 `Column` | `Row() { Image(); Column{...} }` |

判断口径：**先问「这一行文字能不能装进一个 `Text`」，能就 `Text` + `Span`/`ImageSpan`，只有多行、两端对齐、剩余宽度占位、独立热区才上容器**。

### 2.3 小图标 + 文字（最容易多写一层行容器的场景）

设置项、标签、按钮文案、标签页之类「小图标 + 一行文字」的设计，**一律一个 `Text`**：

```ts
// ❌ 多一层 Row，垂直对齐还要手调，图标与文字换行后不跟动
Row({ space: $r('app.string.lpx_8') }) {
  Image($r('app.media.ic_vip'))
    .width($r('app.string.lpx_32'))
    .height($r('app.string.lpx_32'))
    .objectFit(ImageFit.Contain)
  Text('会员中心').fontSize(lpx2fp(28)).fontColor($r('app.color.color_1A1A1A'))
}

// ✅ 图标 + 文字同行 → 一个 Text 承载
Text() {
  ImageSpan($r('app.media.ic_vip'))
    .width($r('app.string.lpx_32'))
    .height($r('app.string.lpx_32'))
    .objectFit(ImageFit.Contain)
    .verticalAlign(ImageSpanAlignment.CENTER)   // 不设会按基线对齐，图标偏下
  Span(' 会员中心')                              // 间距用前导空格，Span / ImageSpan 没有 margin
    .fontSize(lpx2fp(28))
    .fontColor($r('app.color.color_1A1A1A'))
}
.width(Constants.FULL_PARENT)
.onClick(() => {                                 // 整行点击挂外层 Text
  NavigationUtils.goVip()
})
```

ImageSpan 要点：

- 宽高用 `.width()` / `.height()` 给 lpx，**不要靠字号撑图标**。
- 必须显式 `.verticalAlign(ImageSpanAlignment.CENTER)`（或 `TOP` / `BOTTOM` / `BASELINE`），默认基线对齐会错位。
- 与文字的间距用 `Span` 前导空格（`' '` 或窄空格 `'\u2005'`）表达，Span / ImageSpan 不支持 `margin` / `padding`。
- 图标与文字、多个文字片段字号颜色不同都无所谓，逐 `Span` 给样式。
- 一行多个图标（如「限时」「包邮」双标）继续追加 `ImageSpan`，不要拆容器。
- 点击：整行点击挂外层 `Text().onClick()`；只需要某段文字可点就挂该 `Span`。

仍要用 `Row` + `Image` 的情况（别把 Cell 改坏）：

- 图标旁是**多行文字列**（`SettingCell` 的 `leftIcon` + 标题/副标题）；
- 图标要**独立点击或独立按压背景**（右侧关闭 ×、列表右侧箭头）；
- 图标接近行高或需要固定占位（头像、商品图、左侧切图）。

### 2.4 容器嵌套收敛（一层能完成的不要多层）

判定方法：对每一层容器问一句「**这一层承担了哪个子节点做不到的职责**」：

| 职责 | 可以保留的情况 |
| --- | --- |
| 方向排布 | 横向 `Row`、纵向 `Column`（先合并同方向嵌套） |
| 叠放 | `Stack` / `RelativeContainer` |
| 滚动 | `Scroll` / `List` / `SwipeRefreshLayout` |
| 裁剪 + 底色 + 圆角 | `backgroundColor` + `borderRadius` + `clip(true)` 同一节点 |
| 整块内边距 | `.padding()` 自身即可 |
| 列表语义 | `List` + `ListItem`（分隔线用 `divider`，不另包行） |

答不上来 → 合并或删除。同方向嵌套是最常见的浪费，合并手段：

| 现状 | 合并为 | 手法 |
| --- | --- | --- |
| `Column { Column { A B } }` 只为间距 | 一个 `Column({ space })` | 间距交给 `space` / `padding` / `margin` |
| `Column { Column { A B } }` 内层只为背景 / 圆角 | 一层 `Column` 直接带样式 | 样式叠加在同一节点 |
| `Row { Row { ... } }` | 一个 `Row` | `space` 后平铺兄弟节点 |
| 包裹单个子节点的容器 | 删 | 宽高与样式移到子节点 |
| 图片在上、文字在下的「图 + 题」 | 一个 `Column({ space })` | 图片与文字作兄弟节点 |
| `Row` 只为画行尾分割线 | `List().divider(...)` 或兄弟 `Divider` | 线由列表 / 分隔线组件管 |
| `Stack { Column }` 只为错位 | 一个 `Stack` | `.align()` / `.offset()` 表达位置 |

```ts
// ❌ 三层只做了「竖向排列 + 内边距 + 圆角」
Column() {
  Column() {
    Column({ space: $r('app.string.lpx_24') }) {
      Text('门店设置')/* ... */
    }
  }
  .padding($r('app.string.lpx_32'))
}
.backgroundColor($r('app.color.white'))
.borderRadius($r('app.string.lpx_18'))

// ✅ 一层搞定
Column({ space: $r('app.string.lpx_24') }) {
  Text('门店设置')/* ... */
}
.padding($r('app.string.lpx_32'))
.backgroundColor($r('app.color.white'))
.borderRadius($r('app.string.lpx_18'))
.clip(true)
```

层级参考（超过就是信号，回去合并）：

- 页面骨架固定 4 层：`NavDestination > Column(ToolBar + 内容) > Scroll > Column(内容)`。
- 单个 widget 通常 ≤ 3 层（如 `Row > Column > Text`）。
- `@Builder` 拆分组是为了可读，**不是再包一层容器**的理由。

必要嵌套（不要为扁平而牺牲表达力）：

- 横向行里含纵向多行文本列：`Row { Image, Column { Text, Text } }`（`SettingCell`）；
- 卡片内同时有左端纵向堆叠与右端固定元素；
- `ListItem` 内部分区块（标题 + 列表 + 操作栏）。

## 3. 公共组件复用矩阵（写代码前先查这里）

| 设计稿里出现 | 直接用的工程能力 | 位置 / 入口 |
| --- | --- | --- |
| 顶部导航栏（返回 + 标题 + 右侧动作） | `ToolBar` | `import { ToolBar } from 'lib_common'` |
| 页面/模块跳转 | `NavigationUtils.goXxx()` | `lib_common/utils/NavigationUtils.ets`，缺方法就补一个 |
| 下拉刷新（默认，一次返回全量） | `SwipeRefreshLayout` + `RefreshConfig` | `lib_common/widget/refresh/`，参考 `SelectStorePage` / `EmployeeAccountPage` / `SelectCityPage` |
| 下拉刷新 + 分页 / 上拉加载更多 | `LMList` + `RefreshConfig` | 同上，参考 `module_old` 的订单 / 商品列表页 |
| 空数据 / 加载失败 / 到底 | `EmptyLayout` / `LoadFailedLayout` / `LoadEndLayout` | `LMList` 已内置；用 `SwipeRefreshLayout` 时空态在 `itemLayout` 里按 `data.length === 0` 自绘 |
| 加载中遮罩 | `LoadingDialog.show()` / `close()` | `lib_common/dialog/LoadingDialog` |
| 轻提示 | `ToastUtils.show(msg)` | 禁止 `promptAction.showToast` 直调 |
| 二次确认 / 提示弹窗 | `CommonConfirmDialog` / `CommonTipDialog` | 参数类 + `show(params)` |
| 底部 Tab 容器 | `BottomTabHost` + `TabSpec` / `TabIds` | `lib_common/widget/tab/` |
| 尺寸换算（非资源场景） | `lpx2fp` / `lpx2vp` / `lpx2px` | `lib_common/utils/DesignShow.ets` |
| 定时器（倒计时 / 轮播） | `TimeModule` | key 用 `TimeModule.buildKey('页面名','用途')`，`aboutToDisappear` 里 `clear` |
| 金额 / 手机号 / 日期格式化 | `AmountUtil` / `PhoneUtil` / `DateUtil` | `lib_common` |
| 弹窗 / 页面上下文 | `AppContext.get().getUIContext()` | 禁止 `getContext(this)` |

**列表组件选型（先看接口，再选组件）**：

- 一次返回全量、只有下拉刷新 → `SwipeRefreshLayout`。它内部是「List + RefreshHeader + 一个内容 ListItem」，内容区用 `Column` + `ForEach` 平铺（key 必填），空态自己画。
- 接口带 `pageNo/currentPage`、`pageSize` 或返回 `hasMore` → `LMList`。分页累加、到底视图、上拉加载都由 `RefreshConfig` + `LMList` 接管，页面只调 `setData(list, true/false)` 和递增 `currentPage`。
- 两者都是 `@State refreshConfig: RefreshConfig<T>` 传入（组件内部 `@Link`）；首屏在 `onShown()` / `onReady()` 触发，静态页可在 `aboutToAppear()` 里 `setRefreshStatus(true)` 直接进内容态。

**判断「要不要新建公共组件」**：只有**两个及以上模块**会用的才进 `lib_common/widget` 并补 `Index.ets` 导出；只服务一个页面（哪怕重复出现 5 次）就放该模块 `widget/`，在页面内复用。

## 4. 典型页面骨架

```ts
// 有标题栏的普通页
NavDestination() {
  Column() {
    ToolBar({ title: '设置' })          // 标题栏：返回键 / 标题 / 右侧动作都在内部
    Scroll() {                          // 内容超出一屏才加 Scroll
      Column() { /* 设计稿内容 */ }
        .width(Constants.FULL_PARENT)
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }
  .width(Constants.FULL_PARENT)
  .height(Constants.FULL_PARENT)
  .backgroundColor($r('app.color.color_F9F9FB'))   // 页面底色取设计稿根 Frame fill
}
.hideTitleBar(true)
```

- 页面底色取设计稿**根 Frame 的 fill**，通常是 `color_F9F9FB` / `white`。
- 设计稿里的 `NavBar 导航栏 - H5` 一律换成 `ToolBar`：它的高度（118lpx）与顶部避让（80lpx）已经写死，照设计稿 48 会顶到状态栏。
- 底部有固定操作按钮时，按钮区用 `Row` 固定在 `Column` 末尾，内容区 `layoutWeight(1)`，不要用绝对定位。

## 5. 行组件（Cell）拆法

设计稿里的 `Cell 单元格` 是典型可复用单元（设置页、我的、订单列表都在用）：

```
widget/SettingCell.ets      // 模块内复用，不进 Index.ets
  ├─ 入参：title / description / note / arrow / leftIcon / onCellClick
  ├─ 高度：内容自适应（padding 上下 14→28lpx）
  └─ 布局：Row { 左图标? | Column{ 标题 + 副标题 } layoutWeight(1) | 右侧值 note? | 箭头? }
```

规则：

- 标题与副标题是**上下两行**，必须两个 `Text`（Span 管不了换行后的独立样式），不要硬塞进一个 `Text`。
- 文本行高**不写 `lineHeight`**：设计稿的 `lineHeight` 换成上下 padding `(lineHeight - fontSize) / 2`（`SettingCell` 标题 14/22 → `.padding({ top: lpx_8, bottom: lpx_8 })`，副标题 12/20 → 同为 `lpx_8`）；写死行盒在换字体 / 大字号下会裁切。
- `leftIcon` 与文字列是「图标 + 多行文字」组合，**保留 `Row` + `Image`**，不要改成 `ImageSpan`；只有「小图标 + 一行文字」才走 `Text` + `ImageSpan`（见 2.3）。
- 若设计稿把「标题 + 右侧值」画在同一行、只是字号颜色不同（如「手机号 138****8000」），这一段用 `Text() { Span(); Span() }`，不要为了两个样式建一层 `Row`；只有需要两端对齐时才保留 `Row` + `SpaceBetween`。
- 组件只做展示与事件上抛（`onCellClick: () => void`），**不发请求**；回调字段**不能叫 `onClick`**，它与组件自带的 `onClick` 属性重名，编译期直接报 `Property 'onClick' ... is not assignable`。
- 按压态用 `.stateStyles({ pressed: { .backgroundColor(...) } })`，不要自己写触摸监听。
- 箭头图标按设计稿**导出独立的右箭头切图**（`ic_arrow_right`，落到使用模块的 `media`），不要复用 `ic_back_black` 旋转 180°（旋转后的粗细、圆角、颜色与设计稿对不上），也不要用 `Text('>')`。导出写法：`download_figma_images` 传行内**箭头实例节点**的 id（如 `I5:1058;1668;579`），`pngScale: 3`，输出 54×54 对应设计稿 18×18。
- 分隔线由容器负责（组内 `Divider`，最后一行不画），不要每行都画一条导致首尾多线。

### 5.1 图片与切图（返回键 / 图标 / 倍率）

| 图片类型 | 落点 | 怎么来 |
| --- | --- | --- |
| 导航返回键（`<`） | **不落地** | `ToolBar` 已内置 `lib_common/media/ic_back_black` + `NavigationUtils.back()`，页面不画、不导、不复制 |
| 公共组件自带图标（刷新 / 空态 / 网络错误 / 占位） | `lib_common/media` | 已有，直接用，不要重复导 |
| 页面与业务图标（行右箭头、Tab 图标、功能图标、插图） | **使用模块** `media` | 按该图标**自己的 nodeId** 从 Figma 导出 |
| 品牌 logo / 闪屏 / 启动图 | 归属模块 `media`（闪屏 → `entry`） | 同上 |

硬规则：

1. **一律导 3 倍图**：`download_figma_images` 的 `pngScale: 3`（设计 18×18 → 54×54）；文件名不体现倍率（不写 `@3x`），引擎按 lpx 尺寸缩放。
2. **直接导 Figma 图标，禁止旋转/翻转/调色复用**：右箭头就导 `ic_arrow_right`，不要拿 `ic_back_black` 加 `.rotate({ angle: 180 })`（粗细、圆角、颜色都对不上）；选中态就导两张（`_normal` / `_checked`）；禁用态用 `.opacity()` 而不是导第三张。
3. **不要跨模块搬图**：`lib_common` 的图标不要复制到业务模块，业务模块的图标也不要往公共库塞。真跨模块共用只有两条路：组件进 `lib_common`（图随组件走），或图片进 `AppScope/media`（仅限确实被 ≥2 个模块直接 `$r` 引用的图）。
4. `AppScope/resources/base/media` 只放 `app_icon.svg/png`，**不放任何 UI 图标**。
5. 导出后重命名为 `ic_xxx` / `img_xxx` / `chk_xxx`（见 `resource-naming.md`）再复制进模块 `media`，格式统一 PNG。
6. 业务代码里出现 `.rotate()`、`.flip()` 调图标，评审直接打回。

## 6. 输入类

| 设计稿 | 写法要点 |
| --- | --- |
| 手机号 / 验证码框 | `TextInput({ text: $$this.phone })`，`type` 按内容定，`.maxLength()` 与设计一致 |
| 验证码分格输入 | 参考 `module_login/widget/VerifyCodeInput`，键盘绑定由页面 `onShown` 驱动 `@Prop pageVisible` |
| 搜索框 | `Search()` 组件，`.placeholderFont({ size: lpx2fp(28) })`，图标用 `searchIcon` |
| 多行备注 | `TextArea()`，`.height($r('app.string.lpx_160'))` 级别，不用 `TextInput` 硬撑 |

输入框一律：光标色、占位色取设计稿；`placeholderColor($r('app.color.color_BDBDBD'))` 是工程常见值。

## 7. 交互态与动效

- 设计稿只画常态时，不要自造 hover / focus 态；按压态用 `stateStyles`，禁用态用 `.enabled(false)` + `.opacity(0.4)`。
- 过渡动画时长用 `Constants.DURATION`（300），不要散写数字。
- 骨架屏 / loading 占位：用 `LoadingDialog` 或工程 `EmptyLayout`，不自绘骨架。

## 8. 反模式（评审必打回）

| 反模式 | 正确做法 |
| --- | --- |
| 页面里手写一个 48 高的标题栏 | 用 `ToolBar` |
| 给 `Column` 写死 `height` 再用 `Scroll` | 内容区 `layoutWeight(1)`，让 `Scroll` 自适应 |
| `ForEach` 不给 key / 用 index 当 key | 用业务唯一 id，无 id 时用 `字段+index` |
| 图标用 `Text('×')`、`Text('>')` 顶替 | 用切图，风格与设计一致 |
| 用 `.rotate({ angle: 180 })` 把返回键当右箭头、或翻转/调色复用一张图 | 按设计稿直接导该图标（3 倍图）到使用模块 `media`，禁止旋转复用 |
| 把 `lib_common` 的图标复制到业务模块，或把业务图标塞进 `AppScope/media` | 图随归属走：公共组件图标留在 `lib_common`，业务图标留使用模块 |
| 给 `Text` / `TextInput` 写 `.lineHeight()` | 行盒被写死，换字体 / 大字号 / 深色模式下裁切或行距失真；行高统一换算成上下 `padding`：`(设计行高 - 字号) / 2` |
| 把 Figma 的分组空 Frame 逐层写成嵌套 `Column` | 用 `margin` / `space` 扁平化 |
| `Column { Column { Column {...} } }` 同方向层层包裹 | 合并为一个 `Column({ space })`，背景 / 圆角 / padding 挂同一节点 |
| 行内再包一层 `Row` 只为画分割线 | `List().divider(...)` 或兄弟 `Divider` |
| 同一行三段文本写成 `Row() { Text(); Text(); Text() }` | 一个 `Text() { Span(); Span(); Span() }`，字号 / 颜色逐 Span 给 |
| 小图标 + 文字写成 `Row() { Image(); Text() }` | 一个 `Text() { ImageSpan().verticalAlign(ImageSpanAlignment.CENTER); Span() }`，间距用前导空格 |
| `Row() { Text(...) }` / `Column() { Image(...) }` 只包一个子节点 | 删掉容器，`.width()` / `.padding()` 直接挂子节点 |
| 在组件里 `new` 弹窗 controller / 直接发请求 | 弹窗走 `DialogHolder`，请求走 VM |
| 为了对齐引入 `Grid` 或第三方布局库 | `Row` + `layoutWeight` + `justifyContent` 足够 |
