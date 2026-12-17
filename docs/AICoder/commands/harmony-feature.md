---
description: HarmonyOS 功能开发流水线：Figma 出 UI → 接口链路 → 数据上屏 → 双规范审查
---

# HarmonyOS 功能开发流水线

按固定顺序交付一个完整功能：**UI 先行 → 接口链路 → 数据上屏 → 代码审查**。四个阶段是依赖顺序，不可跳、不可乱序；每阶段自检通过才能进入下一阶段。

## 输入

按以下优先级解析，不要求固定格式：

1. **命令后的参数**：顺序任意，按内容识别
   - 设计稿链接：`figma.com` / `mastergo.com` / `js.design` / `lanhuapp.com` 等
   - 接口文档链接：含 `swagger` / `doc.html` / `knife4j` 的地址
   - 其余第一段非链接文本：功能/页面名称
   - `-y`：一次性跑完，不设中途确认点
2. **当前对话中已出现的链接**：按同一规则识别设计稿与接口文档
3. 仍缺失的，在一条消息里一次问全，不要多轮挤牙膏

工程根目录即当前工作目录，不需要额外传路径；开始前确认根目录存在 `build-profile.json5` 与 `oh-package.json5`（单 `@Entry` + Navigation 路由表 + `entry` HAP 加多个 HSP），不存在就停下来让我切换工作区，不要新建工程或目录。模块归属、路由落点、网络层位置从代码推断，推断不出再问。

```
/harmony-feature 登录页 https://www.figma.com/design/xxx https://api.xx.com/doc.html#/login -y
/harmony-feature https://www.figma.com/design/xxx 登录页
/harmony-feature          # 什么都不带，问齐后直接跑
```

## 前置准备（只做一次）

- 读取两个 Skill 及 references（工程内为准，本机 `C:\Users\81544\.qoder-cn\skills\` 下有同名副本）：
  - figma-harmony-ui：`docs/AICoder/skill/figma-harmony-ui/SKILL.md` 及 `references/`（figma-fetch、design-to-arkui-mapping、lpx-color-font、resource-naming、page-templates）
  - harmony-api-ds：`docs/AICoder/skill/harmony-api-ds/SKILL.md`、`references/code-templates.md`
- 扫描项目现有实现，形成「本项目约定」清单：模块归属、页面母本 `lib_common/src/main/ets/pages/WebPage.ets`、`ToolBar` / `LMList` + `RefreshConfig` / `SwipeRefreshLayout` / `BottomTabHost` + `TabSpec` / `DialogHolder` / `ToastUtils` / `LoadingDialog` / `TimeModule`、`lpx` 标尺 + `lpx2fp`、`AppScope/color.json`、路由六步（Builder / router_map.json / RouterPath / RouteContracts / RouteParams / NavigationUtils）、网络六层（Page → VM → DS → Service → ApiClient → HttpClient → HttpCore）与 `BaseReq` / `BaseRes<T>` / `AbsDS` / `ApiError`。后续生成一律以此为准；与 Skill 默认值冲突时以项目现有约定为准并说明。
- 明确本次范围：新增文件、需要改动的既有文件、可复用的组件。只做本功能，不顺带重构。
- 若带 `-y`，仍要在每阶段输出简短的门禁摘要后继续。

## 阶段一：UI（figma-harmony-ui）

- 通过 Figma MCP 读取节点结构、`layout_xxx` / `EL-xxx` 引用、颜色变量与文字样式；先看根 Frame 的 `dimensions.width` 定基准宽（本工程设计稿为 375，尺寸一律 ×2 后取整）。图标导出为 3x PNG（`pngScale: 3`）到**使用模块**的 `src/main/resources/base/media/`；返回键不导（`ToolBar` 内置 `ic_back_black`）。链接不可用时要求提供切图与标注，不凭截图臆测尺寸。
- 产出：模块内 `pages/XxxPage.ets`（同文件 `XxxPageBuilder(name, param)` + `struct` + `NavDestination` + `.hideTitleBar(true)`）、可复用块 `widget/`、新增颜色写入 `AppScope/color.json`、文案按跨模块与否落 `string.json`，并补齐路由六步（`router_map.json` 的 `buildFunction` 必须等于导出 Builder 名）。
- 此阶段不写网络代码：列表用静态占位或空列表，待阶段二、三再替换。
- 自检：
  - 标题栏用 `ToolBar`，页面内无自绘返回按钮；底部导航用 `BottomTabHost`，页面内不画 TabBar
  - 尺寸 `$r('app.string.lpx_N')`、字号 `lpx2fp(N)`、颜色 `$r('app.color.color_XXXXXX')`；无硬编码，无 `$r('[lib_common].color.x')` 跨包写法
  - 文本不写 `.lineHeight()`（行高换算成上下 padding）；同一视觉行多段文本用 `Text` + `Span`，小图标 + 一行文字用 `ImageSpan`；无 `Row() { Text() }` 单子节点空容器
  - 容器层级收敛：同方向不重复嵌套，无只为间距 / 背景的包裹层（页面 ≤ 4 层、widget ≤ 3 层）
  - 图片命名 `ic_` / `img_` / `chk_` / `tab_`，`Image` 带 `.objectFit`，无旋转 / 翻转 / 调色复用
  - 文件头保留 `Copyright (C) 2026-2035, by Victor` + 中文 `Description`；类内无 `static` 方法
- 交付：文件清单 + 自检结果 + 与设计稿的已知偏差。未带 `-y` 时在此停下等我确认。

## 阶段二：接口链路（harmony-api-ds）

- 按文档取契约（Knife4j：`swagger-config` → 分组 `v3/api-docs` → `paths` / `components.schemas`，`$ref` 递归展开），生成 `api/{模块}Api`、`model/request/{动作}{模块}Req`、`model/bean/{模块}Data`、`service/{模块}Service`、`datasource/{模块}DS`、`vm/{模块}VM`，并在 `ApiClient` 注册字段 + getter、在 `lib_core_model/Index.ets` 补导出。
- 已存在的文件用最小 diff 追加，不重写整个文件；新增文件放对目录、import 顺序为「三方 SDK → 工程内包 → 模块内相对路径」。
- 规范：字段全部 `?:` 且带中文注释；数组用原生 `T[]`（禁止 `@kit.ArkTS` 的 `List`）；无返回值泛型用 `void`，禁止 `Object` / `any`；统一 `BaseRes<T>`，不建 `ResultXxx` 壳；DS 每个方法只有一行 `return this.dispatch(ApiClient.xxx().yyy(...))`；VM 只依赖 DS 与模型；401 / 409 由 `AbsDS` + `SessionManager` 处理，VM 与页面不再判 code。
- 此阶段不做 UI 绑定。交付：文件清单 + 文档字段到 ArkTS 属性的映射表 + 对文档未明确处的假设（逐条列出）。未带 `-y` 时在此停下等我确认。

## 阶段三：数据上屏

- 打通链路：DS → VM → 页面（`LMList` 的 `RefreshConfig` 或页面 `onShown()` 触发首屏加载）。
- 必须实现四态：加载中 / 有数据 / 空 / 失败。分页列表用 `LMList` + `RefreshConfig`（自带加载 / 失败 / 空 / 到底四态）；非分页用 `SwipeRefreshLayout` 或原生 `List` + `ForEach`（必须给 key）；禁止自写空态与下拉刷新。
- 页面只做展示与转发，业务判断下沉 VM；空态与错误文案用字符串资源；请求时机（进入页面 / 刷新 / 分页）与设计稿交互一致。
- 生命周期：副作用挂 `NavDestination` 的 `.onShown()` / `.onHidden()`，子组件通过 `@Prop` + `@Watch` 接收；键盘弹起等转场相关逻辑由页面 `onShown` 驱动，不在子组件监听 `onVisibleAreaChange`；定时器走 `TimeModule` 并在 `aboutToDisappear` / `onHidden` 释放；业务数据用 `?? ''` / `?? []` 兜底。
- 弹窗走 `DialogHolder` 体系（参数类 + 内容组件 + `new DialogHolder<T>(wrapBuilder(Builder))`），页面只 `show()` / `close()`；轻提示 `ToastUtils`，加载态 `LoadingDialog`。
- 交付：数据流说明（触发 → 接口 → VM → UI）+ 改动文件清单。

## 阶段四：审查

- 按阶段一、阶段二的规范审查本次全部改动：UI 与资源按 figma-harmony-ui 的检查清单，网络链路按 harmony-api-ds 的检查清单，另加正确性、性能、兼容性（低版本 API 守卫、深色模式、大字号）。
- 输出：概览（变更范围、阻塞问题数、总体判断）→ 问题表（级别 / 位置 path:line / 问题 / 影响 / 建议）→ 阻塞与重要问题的最小修复方案。
- 只审查不修改。我确认后，才按 P0 / P1 / P2 修复，且只改本次范围内的代码。

## 编译校验

改动 HSP 模块时编该模块（`lib_core_model` / `lib_common` / `module_*`），改 `entry` 用 `assembleHap`；改公共包后行为没变，先 `clean` 再编：

```powershell
$env:DEVECO_SDK_HOME="D:\soft\DevEcoStudio\sdk"
& "D:\soft\DevEcoStudio\tools\node\node.exe" "D:\soft\DevEcoStudio\tools\hvigor\bin\hvigorw.js" `
  --mode module -p module=<模块>@default -p product=default assembleHsp
```

## 硬性约束

- UI 未定稿不写接口绑定；接口未就绪不得用硬编码假数据冒充真实上屏（临时占位必须集中标注、可一键清除）。
- 设计稿与接口冲突（字段缺失、交互无法实现）时立即提出并给可选方案，不自行折中。
- 每阶段结束必须给出「已完成 / 待确认 / 下一步」，不静默推进、不跨阶段返工。
- 规范类结论必须能指到 Skill 的具体文件与规则，不臆造。
- 不修改无关代码，不新增未使用的依赖、工具类或抽象层。
- 以下写法一律不允许：硬编码颜色 / 尺寸 / 字号；`$r('[包名].color.x')` 跨包引用；`@ohos.router`；`getContext(this)`；页面直接 `new` 弹窗控制器；类内 `static` 方法；HSP 漏配 `routerMap`；`route name` 在 `router_map.json` / `RouterPath` / `RouteContracts` 三处不一致（漏改不报编译错，只白屏）。
