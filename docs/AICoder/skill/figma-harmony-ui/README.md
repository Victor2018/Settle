# Figma to HarmonyOS ArkTS Skill

把 Figma / MasterGo / 即时设计 / 蓝湖设计稿转换为本工程可编译的 ArkTS 页面与组件。

**适用范围**：`ydj_purchaser_hm`（单 HAP + 9 个 HSP、单 `@Entry` + Navigation 路由表、750 基准 lpx 适配、颜色集中在 AppScope）。

## 功能特性

- 从 Figma 链接取节点数据（`figma_mcp`），需要设计变量 / 组件库时走 `mx_figma`
- 自动判定设计稿基准宽（750 / 375 / 390 / 393）并换算成工程 lpx
- 按工程既有能力出代码：`ToolBar`、`SwipeRefreshLayout`（下拉刷新默认）、`LMList`（分页）、`DialogHolder`、`ToastUtils`、`NavigationUtils`
- 文本行收敛：同一行多段文本用 `Text` + `Span`、小图标 + 文字用 `ImageSpan`，不生成无职责的 `Row` / `Column` 容器
- 容器层级收敛：同方向嵌套、间距 Frame、只为背景 / 圆角的包裹层合并为一层
- 补齐页面路由六步：页面内 `XxxPageBuilder` → `router_map.json` → `RouterPath` → `RouteContracts` → `RouteParams` → `NavigationUtils.goXxx()`
- 颜色 / 图片 / 文案按「就近 + 单一来源」落位，不产生跨包引用
- 图片处理统一：返回键不落地（`ToolBar` 内置 `lib_common` 公共图）、其余图标各模块自行从 Figma 直导 3 倍图、禁止旋转 / 翻转复用
- 输出待确认清单（截图量不出的间距、缺失切图、未定义的交互态），不猜值

## 安装

项目内这份是**规范来源**（随代码走评审），本机生效需要复制到用户级技能目录：

```powershell
# 1. 复制到用户级技能目录
Copy-Item -Recurse -Force `
  "D:\GitProjects\AI\ydj_purchaser_hm\docs\AICoder\skill\figma-harmony-ui" `
  "$env:USERPROFILE\.qoder-cn\skills\figma-harmony-ui"

# 2. 重载技能列表（或在 IDE 里重启会话）
/skills reload

# 3. 确认已加载
/skills list
```

前置能力：本机已配置 `figma_mcp`（`get_figma_data` / `download_figma_images`）。若要用设计变量、样式库，另需 `mx_figma`（`figma` skill + `MORPHIXAI_API_KEY`）。

## 文件结构

```
docs/AICoder/skill/figma-harmony-ui/
├── SKILL.md                                  # 主文件：触发条件 + 工作流 + 红线 + 检查清单
├── README.md                                 # 本文件
└── references/
    ├── figma-fetch.md                        # 取数：URL 解析、节点解读、切图导出、降级方案
    ├── design-to-arkui-mapping.md            # 元素/容器映射 + 公共组件复用矩阵 + 反模式
    ├── lpx-color-font.md                     # 尺寸 / 字号 / 字重 / 圆角 / 颜色换算
    ├── resource-naming.md                    # 颜色、图片、文案的命名与落点
    └── page-templates.md                     # 页面、组件、列表、弹窗、路由、Tab 模板
```

每个 reference 只讲一类事，避免「一个文件包打天下」导致规则互相打架。

## 使用方法

```
用户：https://www.figma.com/design/meEH07D58aTVSVeNlbnsAF/优大集APP?node-id=5-1045 按这个出设置页
```

Skill 执行顺序：

| 步骤 | 动作 |
| --- | --- |
| 1 | 解析 `fileKey` / `nodeId`，`get_figma_data` 取节点树 |
| 2 | 看根 Frame 宽度判定基准（本工程设计稿是 375 → ×2） |
| 3 | 定落点：页面进哪个 `module_*`，可复用块进 `widget/`，颜色进 AppScope |
| 4 | 按模板出页面（照 `lib_common/pages/WebPage.ets`，同文件带 `XxxPageBuilder`）、行组件、列表、弹窗 |
| 5 | 注册路由：`router_map.json` → `RouterPath` → `RouteContracts` → `RouteParams` → `NavigationUtils.goXxx()` |
| 6 | 逐条过检查清单，单模块 `assembleHsp` 验证 |

## 速查

### 尺寸

| 设计稿 | 换算 |
| --- | --- |
| 375 稿 16px | `$r('app.string.lpx_32')` |
| 375 稿 16px 字号 | `lpx2fp(32)` |
| 375 稿 9px 圆角 | `$r('app.string.lpx_18')` |
| 分割线 | `$r('app.string.lpx_1')`（线条类特例） |

### 颜色

- 全部走 `$r('app.color.color_XXXXXX')`，来源只有 `AppScope/resources/base/element/color.json`
- 命名禁止语义化（不写 `color_title`），不透明 6 位、半透明 ARGB 8 位
- 白色用 `white`，品牌色用 `color_FF3C00` / `color_accent`

### 组件

| 设计稿里出现 | 用什么 |
| --- | --- |
| 顶部导航栏 | `ToolBar`（不要再画 48 高的自定义标题栏） |
| 底部 Tab | `BottomTabHost` + `TabSpec` / `TabIds` |
| 下拉刷新（默认，无分页） | `SwipeRefreshLayout` + `RefreshConfig` |
| 下拉刷新 + 分页 / 上拉加载更多 | `LMList` + `RefreshConfig` |
| 弹窗 | `DialogHolder` 体系（参数类 + 内容组件 + 单例） |
| 轻提示 / 加载 | `ToastUtils` / `LoadingDialog` |
| 页面跳转 | `NavigationUtils.goXxx()` |

### 文本行

| 场景 | 写法 |
| --- | --- |
| 同行多段文本（字号 / 颜色不同） | `Text() { Span(); Span() }`，样式逐 Span 给 |
| 小图标 + 一行文字（设置项、标签、按钮文案） | `Text() { ImageSpan().verticalAlign(ImageSpanAlignment.CENTER); Span() }`，间距用前导空格 |
| 图标 + 多行文字列（Cell 左图标） | `Row() { Image(); Column{...} }` |
| 图标需独立点击 / 按压背景 | `Row() { Image(); Text().onClick() }` |
| 行高 | **不写 `.lineHeight()`**：设计稿行高换算成上下 padding `(lineHeight - fontSize) / 2`（14/22 → `lpx_8`） |
| 只有一个子节点的容器 | 删掉，`.width()` / `.padding()` 挂子节点 |
| 同方向 `Column` 套 `Column`（只为间距 / 背景） | 合并为一个 `Column({ space })`，样式挂同一节点 |
| 页面层级 | 骨架 4 层（`NavDestination > Column > Scroll > Column`），单 widget ≤ 3 层 |

### 图片

| 场景 | 做法 |
| --- | --- |
| 导航返回键 | 不导、不画：`ToolBar` 已内置 `lib_common/media/ic_back_black` + `NavigationUtils.back()` |
| 公共组件图标（刷新 / 空态 / 网误） | 用 `lib_common/media` 已有的，不重复导 |
| 页面与业务图标（行右箭头 / Tab / 功能 / 插图） | 按图标自己的 `nodeId` 从 Figma 导到**使用模块** `media` |
| 倍率 | 一律 `pngScale: 3`（18 设计 → 54×54），文件名不写 `@3x` |
| 复用 | 一颗图标一张图，**禁止 `.rotate()` / `.flip()` / 调色**充当另一图标 |
| `AppScope/media` | 只放 `app_icon`，不放 UI 图标 |

## 新增页面（固定六步）

页面母本：`lib_common/src/main/ets/pages/WebPage.ets`。

```ts
@Builder
export function SettingPageBuilder(name: string, param: Object) {
  SettingPage()
}

@Component
export struct SettingPage { /* NavDestination ... */ }
```

| 步 | 改哪 |
| --- | --- |
| 1 | 模块 `pages/XxxPage.ets`：页面 struct + 同文件内的 `XxxPageBuilder`（Builder 在前，签名 `(name: string, param: Object)`） |
| 2 | 模块 `resources/base/profile/router_map.json`：`name` / `pageSourceFile` / `buildFunction` / `data.description` |
| 3 | `lib_core_model/router/RouterPath.ets`：`static readonly XXX_PAGE = 'XxxPage'` |
| 4 | `lib_core_model/router/RouteContracts.ets`：`new Route<void>(...)` / `new Route<XxxParams>(...)` |
| 5 | `lib_core_model/router/RouteParams.ets`：有参页面加参数类 |
| 6 | `lib_common/utils/NavigationUtils.ets`：`goXxx(options?: NavOptions)` 内部组装参数 + `this.jump(...)` |

`module.json5` 必须已有 `"routerMap": "$profile:router_map"`；三处 name 对齐，漏改只白屏。

## 与其它技能的关系

| 技能 | 负责 |
| --- | --- |
| `figma-harmony-ui`（本技能） | 设计稿 → 页面 / 组件 / 路由 / 资源 |
| `harmony-api-ds` | 接口文档 → `Api` / `Req` / `Service` / `DS` / `VM` 链路 |

页面里需要真实数据时，先用 `harmony-api-ds` 生成网络链路，再回到本技能把列表组件（默认 `SwipeRefreshLayout`，分页用 `LMList`）的 `itemLayout` 接上 VM 返回的模型；不要把请求逻辑写进组件。

## 版本

v1.4.0（2026-12-04）

- 列表选型对调：下拉刷新默认 `SwipeRefreshLayout`（全量数据，空态在 `itemLayout` 自绘）；仅分页 / 上拉加载更多用 `LMList`
- 模板第 3 节改为默认 `SwipeRefreshLayout` 模板在前、分页 `LMList` 模板在后

v1.3.1（2026-11-30）

- 新增文本硬规则：`Text` / `TextInput` / `TextArea` 一律不写 `lineHeight`，行高换算成上下 padding `(lineHeight - fontSize) / 2`

v1.3.0（2026-11-30）

- 新增图片处理全局规则：返回键用 `lib_common` 公共图（不落地）、其他图片各模块自行从 Figma 直导 3 倍图、禁止旋转 / 翻转复用、`AppScope/media` 只放 `app_icon`

v1.2.0（2026-11-30）

- 页面以 `lib_common/pages/WebPage.ets` 为母本；路由从四件套改为固定六步，新增 `NavigationUtils.goXxx()` 入口要求

v1.1.0（2026-11-30）

- 新增文本行收敛规则：「同一行多段文本用 `Text` + `Span`」「小图标 + 一行文字用 `ImageSpan`」，并明确 Span / ImageSpan 做不到的五类边界

v1.0.0（2026-11-30）

- 首版：Figma 取数、基准宽判定、lpx / 颜色 / 字号换算、资源命名、页面与组件模板、路由四件套
- 实测基线：优大集 APP `设置` 页（`node-id=5-1045`，375×812）
