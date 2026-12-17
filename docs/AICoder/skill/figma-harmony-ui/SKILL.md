---
name: figma-harmony-ui
description: 将 Figma / MasterGo / 即时设计 / 蓝湖设计稿转换为符合本工程规范的 HarmonyOS ArkTS 页面与组件。使用场景：当用户提供设计工具链接或设计稿截图，需要生成 NavDestination 页面、模块内 widget 组件、列表与下拉刷新、动态弹窗、页面路由注册六步（Builder / router_map / RouterPath / RouteContracts / RouteParams / NavigationUtils），或需要把设计稿尺寸 / 颜色 / 字体换算成 lpx 与 app.color 资源时触发。适用于本工程（单 @Entry + Navigation 路由表 + HSP 模块化 + lpx 适配）。
version: 1.4.0
---

# Figma to HarmonyOS ArkTS

把设计稿落成本工程能直接编译的页面与组件：**先复用 `lib_common` 已有能力，再按 lpx / app.color 换算尺寸与颜色，最后补齐路由注册**。

**适用范围**：`D:\GitProjects\AI\ydj_purchaser_hm`（单 HAP + 9 个 HSP，单 `@Entry` + Navigation 路由表，750 基准 lpx 适配）。

## 触发关键词

### 设计工具
`Figma`、`figma.com`、`MasterGo`、`即时设计`、`蓝湖`、`Sketch`、`设计稿`、`设计图`、`切图`

### 转换动作
`设计稿转代码`、`UI 稿转 ArkTS`、`出页面`、`还原设计稿`、`生成页面`、`生成组件`、`补齐路由`

### 技术术语
`lpx`、`750 设计稿`、`ArkUI`、`NavDestination`、`router_map`、`ToolBar`、`SwipeRefreshLayout`、`LMList`、`DialogHolder`

### 示例触发语句
```
✓ https://www.figma.com/design/xxx?node-id=5-1045 按这个设计稿出设置页
✓ 把这个 Figma 页面的尺寸换算成 lpx 并生成 ArkTS 页面
✓ 设计稿转代码，页面挂到 module_me，路由名 SettingPage
✓ 这个设计稿里的列表用项目的下拉刷新组件，不要自己写
```

## 开工前必读

| 文件 | 内容 |
| --- | --- |
| `references/figma-fetch.md` | 怎么从 Figma 取节点数据、导出切图（含实测限制与降级方案） |
| `references/design-to-arkui-mapping.md` | 设计元素 → ArkUI 组件、容器选择、公共组件复用矩阵 |
| `references/lpx-color-font.md` | 尺寸 / 字号 / 字重 / 圆角 / 颜色换算规则 |
| `references/resource-naming.md` | 颜色、图片、字符串资源的命名与落点 |
| `references/page-templates.md` | 页面、子组件、列表页、Cell 组、弹窗、路由注册的完整模板 |

## 工作流程

### Step 1: 取设计数据

1. 从 URL 解析 `fileKey`（`figma.com/design/{fileKey}/...`）与 `nodeId`（`node-id=5-1045` → `5:1045`）。
2. 调 `mcp__figma_mcp__get_figma_data`（`fileKey` + `nodeId`）。**不要一上来就加 `depth`**：先看默认输出，节点太大再逐级收窄。
3. 需要颜色 / 间距变量、组件清单时走 `mx_figma` 的 `get_local_variables` / `get_file_components`（详见 references）。
4. 图标与插图用 `mcp__figma_mcp__download_figma_images` 导出，**一律 `pngScale: 3`**（设计 18×18 → 54×54）；只能落到 `shared_client` 目录，需再复制进**使用模块**的 `media`。导航返回键**不要导**，`ToolBar` 已内置。
5. 拿不到数据（链接失效、无权限、只有截图）→ 以截图为准，并明确列出「图中量不出来的值」向用户确认，**不许猜**。

### Step 2: 判定设计基准宽

**这一步决定后面所有数字**。看根 Frame 的 `dimensions.width`：

| 设计稿宽 | 换算 | 例：Figma 16px 字号 |
| --- | --- | --- |
| 750 | `lpx = px × 1` | `lpx2fp(16)` |
| 375 | `lpx = px × 2` | `lpx2fp(32)` |
| 390 / 393 | `lpx = px × 750 / 宽`，四舍五入取整 | `lpx2fp(31)` / `lpx2fp(31)` |

本工程实测：优大集 APP 的设计稿是 **375 宽**（`设置` 页根 Frame 375×812），所以所有尺寸都要 ×2 后再取整。

### Step 3: 定落点

| 要写的东西 | 放哪 | 是否改 Index.ets |
| --- | --- | --- |
| 完整页面（有路由） | 归属业务模块 `pages/XxxPage.ets` | 不导出 |
| 页面内可复用的块（面板 / 输入区 / 行） | 该模块 `widget/XxxPanel.ets` | 不导出 |
| 两个以上模块要用的组件 | `lib_common/widget/` | 补一行导出 |
| 弹窗 | 业务弹窗进模块 `dialog/`；通用弹窗进 `lib_common/dialog/` | 通用的才补导出 |
| 颜色 | `AppScope/resources/base/element/color.json` | — |
| 图片 | 公共组件自带图标 → `lib_common/media`（已存在，勿重复导）；**其余一律使用模块** `src/main/resources/base/media/`；返回键不落地（`ToolBar` 内置）；`AppScope/media` 只放 `app_icon` | — |
| 文案 | 单模块用 → 模块 `string.json`；≥2 模块用 → `AppScope` | — |

页面归属按业务判断：登录/验证码/选址 → `module_login`；四个 Tab 内容 → `module_home|dish|shopping_cart|me`；老系统 → `module_old`；跨模块容器页 → `lib_common/pages`；启动闪屏 → `entry`。

### Step 4: 生成代码

按 `references/page-templates.md` 出文件，硬性要求：

- 页面形态固定：`@Builder XxxPageBuilder(name, param)` + `@Component struct XxxPage` + `NavDestination`，`.hideTitleBar(true)`，业务副作用挂 `.onShown()` / `.onHidden()`。**页面母本看 `lib_common/src/main/ets/pages/WebPage.ets`**：`@Builder export function WebPageBuilder(name: string, param: Object)` 写在 `@Component export struct WebPage` 之前，`navPathStack = RouterModule.get().navStack` + `private TAG`。
- 尺寸一律 `$r('app.string.lpx_N')`（N 为 750 基准整数，表内 1~750 连续）；字号一律 `lpx2fp(N)`；颜色一律 `$r('app.color.color_XXXXXX')`。
- 标题栏用 `ToolBar`，不要照设计稿重画（状态栏避让、返回键已在内）；底部导航用 `BottomTabHost` + `TabSpec`，不在页面里画 TabBar。
- **文本优先 `Text` + `Span`**：同一视觉行（同一基线）内的多段文本——标签+值、金额+单位、前缀+高亮片段——用一个 `Text()` 装 `Span()`，**不要 `Row() { Text(); Text() }`**；**小图标 + 一行文字**（设置项、标签、按钮文案）用 `Text() { ImageSpan().verticalAlign(ImageSpanAlignment.CENTER); Span() }`，不要 `Row() { Image(); Text() }`。`Row() { Text() }` 这类单子节点容器直接删掉，`.width()` / `.padding()` 挂到子节点。边界见 `references/design-to-arkui-mapping.md` 第 2.2 / 2.3 节（上下两行、两端对齐、`layoutWeight`、独立热区、图标+多行文字列才保留容器）。
- **容器不叠层**：同方向嵌套、「间距 Frame」、只为背景 / 圆角 / padding 的包裹层一律合成一层。每层必须能回答「承担了什么子节点做不到的职责」（方向排布 / 滚动 / 叠放 / 裁剪底色 / 内边距 / 列表语义），答不上来就合并。参考层级：页面骨架 4 层（`NavDestination > Column > Scroll > Column`），单 widget ≤ 3 层，详见 `references/design-to-arkui-mapping.md` 第 2.4 节。
- **下拉刷新默认用 `SwipeRefreshLayout`** + `RefreshConfig`（内容 / 加载 / 失败三态 + 下拉手势）：内容区自己用 `Column` + `ForEach`（key 必填）铺列表，空态在 `itemLayout` 里自绘。**只有接口分页、需要上拉加载更多时才用 `LMList`** + `RefreshConfig`（自带加载 / 失败 / 空 / 到底四态与上拉加载，`itemLayout` 按 `(data, index)` 渲染）。判据：接口有 `pageNo/currentPage` 或 `hasMore` → `LMList`；一次返回全量 → `SwipeRefreshLayout`。
- 弹窗走 `DialogHolder` 体系（参数类 + 内容组件 + `new DialogHolder<T>(wrapBuilder(Builder))`），页面只 `show()` / `close()`；轻提示用 `ToastUtils`，加载态用 `LoadingDialog`。
- **图片处理（全局硬规则，详见 `references/design-to-arkui-mapping.md` 第 5.1 节）**：
  - **返回按钮不自己画也不自己导**：导航栏一律 `ToolBar`，它内部用 `lib_common/media/ic_back_black` + `NavigationUtils.back()`；页面里出现返回箭头切图或返回按钮都是错的。
  - **其他图片各自模块自行从 Figma 下载**：行右箭头、Tab 图标、功能图标、插图都按该图标自己的 nodeId 导出，落到**使用模块**的 `media`；不要从别的模块复制、也不要把业务图标塞进 `AppScope/media`。
  - **一颗图标一张图，禁止旋转 / 翻转 / 调色复用**：不要在代码里用 `.rotate({ angle: 180 })` 把返回键当右箭头；右箭头就导 `ic_arrow_right`（实例：`module_me/media/ic_arrow_right.png`）。
  - **Figma 图片一律下载 3 倍图**：`pngScale: 3`（设计 18 → 54×54），文件名不写 `@3x`，显示尺寸仍用 lpx。
  - 引用一律 `Image($r('app.media.xxx')).objectFit(ImageFit.Contain)`，宽高显式给 lpx。
- **文本不写 `lineHeight`**：设计稿行高只用来算 padding，上下各 `(lineHeight - fontSize) / 2`（375 稿先 ×2 再取整，如 14/22 → `lpx_8`）；`Text` / `TextInput` / `TextArea` 一律适用，多行段间距用 `.lineSpacing(...)`。详见 `references/lpx-color-font.md` 第 3 节。
- 设计稿里的**状态栏、Home Indicator 不落地**（系统绘制，`ToolBar` 已含顶部避让）。

### Step 5: 建页面 + 注册路由（固定六步，缺一白屏）

新页面照 `lib_common/src/main/ets/pages/WebPage.ets` 的形态写，**先建页面（含 `XxxPageBuilder`），再动路由表**，顺序不能跳：

| 步 | 改哪 | 改什么 |
| --- | --- | --- |
| 1 | 模块 `pages/XxxPage.ets` | `XxxPage` struct + **同文件内的 `export function XxxPageBuilder(name: string, param: Object)`**（Builder 在 struct 之前） |
| 2 | 模块 `resources/base/profile/router_map.json` | `name` / `pageSourceFile` / `buildFunction` / `data.description` |
| 3 | `lib_core_model/router/RouterPath.ets` | `static readonly XXX_PAGE = 'XxxPage'` |
| 4 | `lib_core_model/router/RouteContracts.ets` | `new Route<void>(RouterPath.XXX_PAGE)` 或 `new Route<XxxParams>(...)` |
| 5 | `lib_core_model/router/RouteParams.ets` | 有参页面加参数类（无参跳过） |
| 6 | `lib_common/utils/NavigationUtils.ets` | `goXxx(options?: NavOptions)`：内部组装参数 + `this.jump(route, params, LaunchMode.STANDARD, options)` |

- `module.json5` 必须已有 `"routerMap": "$profile:router_map"`（HSP 漏配 = 跳转后白屏）；空模块的 `router_map.json` 是 `{ "routerMap": [] }`。
- `buildFunction` 必须等于页面里导出的 Builder 名；`router_map.name`、`RouterPath` 常量值、`RouteContracts` 字段名三处对齐。**漏改编译不报错，只白屏**。
- 页面跳转一律 `NavigationUtils.goXxx()`，页面里不出现 `RouterModule.get().push`；需要外部入口时先往 `NavigationUtils` 补方法再在页面调用。
- `RouteContracts` 必须用 `new Route<T>(RouterPath.X)`，不要写成对象字面量。

### Step 6: 自检与编译

按文末检查清单逐条过，然后单模块编译：

```powershell
$env:DEVECO_SDK_HOME="D:\soft\DevEcoStudio\sdk"
& "D:\soft\DevEcoStudio\tools\node\node.exe" "D:\soft\DevEcoStudio\tools\hvigor\bin\hvigorw.js" `
  --mode module -p module=<模块>@default -p product=default assembleHsp
```

改的是 `entry` 用 `assembleHap`；改公共包后行为没变，先 `clean` 再编。

## 硬性红线

| 禁止 | 原因 |
| --- | --- |
| 硬编码颜色 / 尺寸 / 字号 | 换机型与改设计都对不上；颜色只有 AppScope 一份 |
| `$r('[lib_common].color.x')` 跨包写法 | 资源名不参与编译校验，写错静默失效 |
| `getContext(this)` | 非 UI 类统一从 `AppContext` 取 |
| `@ohos.router` | 已全面废弃，跳转走 `RouterModule` + `RouteContracts` |
| 页面里直接 `new` 弹窗 controller | 统一 `DialogHolder`，否则层级与释放都管不住 |
| 子组件自己监听 `onVisibleAreaChange` 做键盘 / 生命周期副作用 | 转场期间抓不到 `ratio=1`，由页面 `onShown` 驱动 `@Prop` + `@Watch` |
| 自己写 TabBar / 下拉刷新 / 空态 | `lib_common` 已收口：下拉刷新默认 `SwipeRefreshLayout`、分页才 `LMList`，重写会与主题、登录引导不一致 |
| 非分页列表用 `LMList`，或分页接口不用 `LMList` | 选型看接口：全量一次返回 → `SwipeRefreshLayout`；有分页 / 上拉加载更多 → `LMList`。用错会多出「到底」行或加载不了下一页 |
| 同一行多段文本或「小图标 + 一行文字」用 `Row` 拼 `Text` / `Image`；`Row() { Text() }` 只包一个子节点 | 同行内容合成一个 `Text`：文字用 `Span`、小图标用 `ImageSpan`（必给 `.verticalAlign(ImageSpanAlignment.CENTER)`）；无布局职责的容器删掉 |
| 同方向 `Column` / `Row` 层层嵌套，或为背景 / 圆角再包一层 | 合并为一层，`space` + `padding` + 背景圆角挂同一节点 |
| 类内 `static` 方法 | 项目统一实例方法 + `readonly` 成员 |
| 页面里自己画返回按钮、或把 `ic_back_black` 复制进业务模块 | 返回键收口在 `ToolBar`（`lib_common/media`），页面只管 `ToolBar({ title })` |
| 用 `.rotate()` / `.flip()` / 调色复用一张图充当另一个图标 | 一颗图标一张图，按设计稿直接导（含 3 倍图），旋转后的粗细/圆角/颜色与设计对不上 |
| 切图不是 3 倍图（`pngScale` 不是 3） | 小图标在 3 倍屏上发虚；统一 `pngScale: 3` |
| 给 `Text` / `TextInput` 写 `.lineHeight()` | 行盒被字体度量写死，换字体 / 大字号 / 深色模式下裁切；行高统一换算成上下 padding |

## 检查清单

### 结构
- [ ] 页面照 `WebPage` 形态：`export function XxxPageBuilder(name: string, param: Object)` + `export struct XxxPage` + `NavDestination` + `.hideTitleBar(true)`
- [ ] 新页面六步齐全：Builder → `router_map.json` → `RouterPath` → `RouteContracts` → `RouteParams` → `NavigationUtils.goXxx()`，三处 name 一致
- [ ] 页面跳转走 `NavigationUtils`，未直接调用 `RouterModule.get().push`
- [ ] 可复用块已抽到模块 `widget/`，跨模块能力才进 `lib_common` 并补 `Index.ets`
- [ ] 容器层级已收敛：无同方向重复嵌套、无只为间距 / 背景的包裹层（页面 ≤ 4 层、widget ≤ 3 层）
- [ ] 列表选型正确：全量数据用 `SwipeRefreshLayout`（空态在 `itemLayout` 自绘），分页 / 上拉加载更多才用 `LMList`；`ForEach` 有 key
- [ ] 文件头保留 `Copyright (C) 2026-2035, by Victor` + `File / Author / Date / Description`（中文描述）

### 视觉
- [ ] 尺寸用 `$r('app.string.lpx_N')`，且 N = 设计值 ×（750 / 设计稿宽）
- [ ] 同一视觉行的多段文本、小图标 + 一行文字已合并为 `Text` + `Span` / `ImageSpan`，无 `Row` 拼 `Text`、无单子节点空容器
- [ ] 字号用 `lpx2fp(N)`，字重按 Regular / Medium / Bold 三档映射
- [ ] 文本无 `.lineHeight()`，行高已换算成上下 padding `(行高 - 字号) / 2`
- [ ] 颜色用 `$r('app.color.color_XXXXXX')`，新色已进 `AppScope` 且复用已有同色值
- [ ] 返回键来自 `ToolBar`，页面里无返回箭头切图、无自绘返回按钮
- [ ] 图片从 Figma 直接导（`pngScale: 3`）到**使用模块** `media`，无旋转/翻转复用，无跨模块复制
- [ ] 图片命名符合 `ic_` / `img_` / `chk_` / `tab_` 约定，`AppScope/media` 未新增 UI 图标
- [ ] `Image` 带 `.objectFit`（图标位 `ImageFit.Contain`）

### 工程
- [ ] import 顺序：三方 SDK → 工程内包（`lib_core_model` / `lib_common`）→ 模块内相对路径，组间不留空行
- [ ] 业务数据用 `?? ''` / `?? []` 兜底，不出现裸断言
- [ ] 定时器走 `TimeModule`，且 `aboutToDisappear` / `onHidden` 释放
- [ ] 单模块 `assembleHsp` 通过

## 更新日志

### v1.4.0
- 列表选型对调：**下拉刷新默认 `SwipeRefreshLayout`**（全量数据、三态、空态在 `itemLayout` 自绘）；**仅分页 / 上拉加载更多用 `LMList`**（四态 + 到底视图）
- 判据写进红线与检查清单：接口有 `pageNo/currentPage` 或 `hasMore` → `LMList`，一次返回全量 → `SwipeRefreshLayout`
- `references/page-templates.md` 第 3 节改为「默认 `SwipeRefreshLayout` 模板在前、分页 `LMList` 模板在后」，两套模板都带首屏加载、空态与错误处理

### v1.3.1
- 新增文本硬规则：`Text` / `TextInput` / `TextArea` 一律不写 `lineHeight`，设计稿行高换算成上下 padding `(lineHeight - fontSize) / 2`（`references/lpx-color-font.md` 第 3 节、`design-to-arkui-mapping.md` 第 1 / 5 / 8 节、`page-templates.md` 行组件模板同步）
- 红线与检查清单各增 1 条

### v1.3.0
- 新增图片处理全局规则（`design-to-arkui-mapping.md` 5.1）：返回键不落地（`ToolBar` 内置 `lib_common/media/ic_back_black`）、其余图片各自模块自行从 Figma 下载、禁止旋转/翻转/调色复用、一律 `pngScale: 3`、`AppScope/media` 只放 `app_icon`
- 红线新增 3 条：自画/复制返回键、旋转复用图标、非 3 倍图

### v1.2.0
- 页面以 `lib_common/src/main/ets/pages/WebPage.ets` 为母本：`XxxPageBuilder` 与页面 struct 同文件、Builder 在前、签名固定 `(name: string, param: Object)`
- 路由注册从「四件套」拆成固定六步：建页（含 Builder）→ `router_map.json`（补 `data.description`）→ `RouterPath` → `RouteContracts`（`new Route<T>(...)`）→ `RouteParams` → `NavigationUtils.goXxx()`

### v1.1.0
- 新增「文本优先 `Text` + `Span`」硬规则：同一行多段文本不用 `Row` 拼；删除单子节点空容器；补 Span 做不到的情况边界
- 新增「小图标 + 一行文字」专项：用 `Text` + `ImageSpan`（`.verticalAlign(ImageSpanAlignment.CENTER)` + 前导空格控间距），仅「图标 + 多行文字列」或需独立热区时才保留 `Row` + `Image`
- 新增「容器嵌套收敛」：同方向嵌套 / 间距 Frame / 背景包裹层合并为一层，给出逐层职责判定与页面 4 层、widget 3 层参考上限

### v1.0.0
- 首版：Figma 取数 → 基准宽判定 → 落点 → ArkTS 生成 → 路由四件套 → 编译自检
- 沉淀 375 稿 ×2 换算、`ToolBar`/`LMList`/`DialogHolder` 复用矩阵、图片导出路径限制
