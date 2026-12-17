# 暮屿（Settle）项目文档

> [!WARNING]
> **本项目仅供学习与技术交流使用，严禁任何形式的商业用途。**
>
> - 项目中涉及的网络接口均来自 **开眼视频（Eyepetizer）** 的公开测试接口（`baobab.kaiyanapp.com`），接口地址、音视频内容及相关数据版权均归开眼视频及其权利人所有。
> - 本项目不存储、不生产、不分发任何音视频内容，所有内容均通过上述接口实时获取，仅用于验证 HarmonyOS 客户端技术方案的学习演示。
> - 请勿将本项目用于商业运营、内容分发、应用市场上架等盈利或违规场景，由此产生的一切法律与经济责任由使用者自行承担。

## 目录

- [免责声明](#免责声明)
- [一、项目概览](#一项目概览)
  - [应用截图](#应用截图)
  - [技术栈](#技术栈)
  - [快速上手](#快速上手)
- [二、工程结构](#二工程结构)
  - [2.1 模块清单](#21-模块清单)
  - [2.2 依赖方向](#22-依赖方向)
  - [2.3 包入口](#23-包入口)
- [三、分层架构](#三分层架构)
  - [3.1 分层图](#31-分层图)
  - [3.2 分层职责](#32-分层职责)
  - [3.3 各模块职责](#33-各模块职责)
- [四、导航架构](#四导航架构)
  - [4.1 启动链路](#41-启动链路)
  - [4.2 RouterModule 与 RouteContracts](#42-routermodule-与-routecontracts)
  - [4.3 路由表](#43-路由表)
  - [4.4 页面模板](#44-页面模板)
  - [4.5 页面编写要点](#45-页面编写要点)
  - [4.6 状态管理与页面壳](#46-状态管理与页面壳)
- [五、网络链路](#五网络链路)
  - [5.1 调用链](#51-调用链)
  - [5.2 各层文件与职责](#52-各层文件与职责)
  - [5.3 关键约定](#53-关键约定)
  - [5.4 域名与环境](#54-域名与环境)
- [六、资源与尺寸](#六资源与尺寸)
  - [6.1 颜色](#61-颜色)
  - [6.2 字符串与图片](#62-字符串与图片)
  - [6.3 尺寸适配（lpx）](#63-尺寸适配lpx)
- [七、公共 UI 与工具（lib_common）](#七公共-ui-与工具lib_common)
- [八、编码规范](#八编码规范)
  - [8.1 通用编码约定](#81-通用编码约定)
  - [8.2 UI 开发规范](#82-ui-开发规范)
- [九、启动与权限](#九启动与权限)
- [十、构建渠道与调试](#十构建渠道与调试)
  - [10.1 基础环境](#101-基础环境)
  - [10.2 五个 product](#102-五个-product)
  - [10.3 渠道是怎么生效的](#103-渠道是怎么生效的)
  - [10.4 命令行构建](#104-命令行构建)
  - [10.5 编译产物与签名](#105-编译产物与签名)
  - [10.6 常见构建错误](#106-常见构建错误)
  - [10.7 分发脚本与辅助文件](#107-分发脚本与辅助文件)
- [十一、构建性能与代码质量](#十一构建性能与代码质量)
- [十二、常见任务指引](#十二常见任务指引)
  - [12.1 常见任务速查](#121-常见任务速查)
  - [12.2 新建业务模块模板](#122-新建业务模块模板)
  - [12.3 常见故障对照](#123-常见故障对照)
- [十三、目录速查](#十三目录速查)
- [十四、关键决策速查](#十四关键决策速查)
- [十五、AICoder 技能说明](#十五aicoder-技能说明)
  - [15.1 存放与加载](#151-存放与加载)
  - [15.2 harmony-api-ds（接口对接）](#152-harmony-api-ds接口对接)
  - [15.3 figma-harmony-ui（设计稿落地）](#153-figma-harmony-ui设计稿落地)
  - [15.4 两个技能的分工](#154-两个技能的分工)
  - [15.5 Subagent（code-reviewer）](#155-subagentcode-reviewer)
  - [15.6 Commands（harmony-feature）](#156-commandsharmony-feature)
  - [15.7 后续新增技能与注意事项](#157-后续新增技能与注意事项)
- [十六、相关文档索引](#十六相关文档索引)

---

## 免责声明

- **使用范围**：本项目为个人学习 HarmonyOS 组件化架构、ArkTS / ArkUI 与视频播放方案的练手 Demo，仅限学习、研究与技术交流，**禁止任何形式的商业使用**。
- **接口归属**：项目中的网络接口源于 **开眼视频（Eyepetizer）** 公开测试接口，接口及内容版权归原平台所有，本项目仅作为接口调用示例，无任何商业合作或官方关联。
- **数据责任**：项目不存储、不缓存、不分发接口返回的音视频与数据，若接口失效、变更或被关闭，项目不再保证功能可用。
- **使用风险**：使用者应自行确认使用行为符合当地法律法规与接口提供方的服务条款，因使用本项目（尤其是商业使用）引发的一切后果由使用者自行承担，作者不承担任何连带责任。

> 若上述内容与您的权益存在冲突，请联系作者，本项目将立即删除相关代码或内容。

---

## 一、项目概览

> **暮屿 Settle** · 每一幕都是心屿

**暮屿** 是一款 HarmonyOS 短剧应用，**每一幕都是心屿**。产品围绕剧集浏览、视频播放与个人中心等核心场景展开，以「幕」为内容单元、「屿」为情感落点，为观众提供沉浸式的追剧体验。

项目采用 **单 HAP + 多 HSP 模块化 + Navigation 路由表** 的架构：入口只负责生命周期与主框架，业务页面、公共 UI、网络与数据模型各自独立成包，模块之间靠**具名路由**解耦，不互相引用页面实现。

| 项 | 值 |
| --- | --- |
| 应用名称 | 暮屿（`AppScope/resources/base/element/string.json`） |
| 应用包名 | `com.victor.settle`（`AppScope/app.json5`） |
| 版本信息 | `versionName: 1.0.0` / `versionCode: 1000000` |
| 开发语言 | ArkTS（`.ets`）+ Stage 模型 |
| targetSdkVersion | `26.0.1` |
| compatibleSdkVersion | `6.1.1(24)` |
| 运行时 / 设备 | `HarmonyOS` / `phone` |
| 构建产物 | 5 个 product（`default` / `dev` / `test` / `beta` / `online`），1 个 HAP + 7 个 HSP，共 8 个模块、232 个 `.ets` |
| 严格模式 | `caseSensitiveCheck`、`useNormalizedOHMUrl` 均开启 |
| 屏幕适配 | lpx 750 设计基准（`designWidth: 750`） |
| 网络请求 | 自研 `lib_http`，基于 `@kit.NetworkKit` 封装 |
| 视频播放 | ArkUI `Video` |
| 测试框架 | Hypium（`@ohos/hypium` 1.0.29） |

四条贯穿全工程的主线，后面各章都是围绕它们展开：

1. **组件化**：模块只能单向依赖，业务模块之间零耦合，跨模块复用一律下沉到 `lib_common` / `lib_core_model`。
2. **导航统一**：唯一 `@Entry` 容器 + `Navigation`，所有页面都是 `router_map.json` 注册的 `NavDestination`，跳转走类型安全的契约对象。
3. **网络分层**：`Page → VM → DS → Service → HttpClient → HttpCore`，越往下越不知道业务。
4. **沉浸式短剧体验**：首页「剧单 / 推荐」双流、剧场「热榜 / 找剧」、全屏竖屏播放，以及本地追剧记录、收藏与进度续播。

### 应用截图

| 首页 · 推荐流 | 首页 · 剧单 | 搜索 · 分组热榜 |
| :---: | :---: | :---: |
| <img src="docs/images/st_1.png" width="230" /> | <img src="docs/images/st_2.png" width="230" /> | <img src="docs/images/st_3.png" width="230" /> |
| 推荐信息流：沉浸式剧集卡片，支持收藏、点赞、分享与「免费看全集」 | 剧单分类：按主题聚合的剧集瀑布流，横向滑动查看更多 | 搜索页：搜索历史、分类排行榜与关键词搜索入口 |

| 剧场 · 热榜 | 剧场 · 找剧 | 播放 · 剧集详情 |
| :---: | :---: | :---: |
| <img src="docs/images/st_5.png" width="230" /> | <img src="docs/images/st_6.png" width="230" /> | <img src="docs/images/st_4.png" width="230" /> |
| 剧场热榜：推荐榜 / 热播榜 / 新剧榜 / 热搜榜多维度排行 | 找剧：甜宠、逆袭、热血、脑洞、反转等题材筛选 | 播放页：竖屏沉浸式播放，支持选集、倍速、收藏与分享 |

| 福利 · 金币任务 | 福利 · 提现 | 我的 · 个人中心 |
| :---: | :---: | :---: |
| <img src="docs/images/st_7.png" width="230" /> | <img src="docs/images/st_8.png" width="230" /> | <img src="docs/images/st_9.png" width="230" /> |
| 福利中心：金币收益、新人限时福利与「每日看剧赚钱」任务 | 提现页：微信余额提现、可选金额与到账规则说明 | 个人中心：提现 / 消息 / 偏好 / 客服入口与历史、在追、点赞、已购 |

### 技术栈

| 类别 | 技术 | 版本 / 说明 |
|------|------|------|
| 语言 | ArkTS | HarmonyOS 应用开发语言 |
| UI 框架 | ArkUI | 声明式 UI、Navigation 路由表 |
| 构建工具 | hvigor | 模型版本 26.0.1 |
| IDE | DevEco Studio | 26.0.1.290 |
| 编译环境 | HarmonyOS SDK | targetSdkVersion 26.0.1 |
| 兼容版本 | compatibleSdkVersion | 6.1.1(24) |
| 运行环境 | runtimeOS | HarmonyOS |
| 架构模式 | 单 HAP + HSP 模块化 + Navigation | - |
| 网络请求 | 自研 `lib_http` | 基于 `@kit.NetworkKit` 封装 |
| 本地存储 | 首选项 / AppStorage | 轻量配置与全局状态 |
| 视频播放 | ArkUI `Video` | 播放、暂停、进度、倍速 |
| 屏幕适配 | lpx 750 设计基准 | `designWidth: 750` |
| 测试框架 | Hypium | `@ohos/hypium` 1.0.29 |

### 快速上手

```powershell
# 1. 安装依赖（新增或修改 file: 依赖后必须执行，否则报 Cannot find module 'lib_xxx/...'）
ohpm install --all

# 2. 编译应用壳 HAP（工程无 hvigorw 包装脚本，直接调 DevEco 内置 hvigor，详见第十章）
$env:DEVECO_SDK_HOME = "D:\soft\DevEcoStudio\sdk"
& "D:\soft\DevEcoStudio\tools\node\node.exe" "D:\soft\DevEcoStudio\tools\hvigor\bin\hvigorw.js" `
  --mode module -p module=entry@default -p product=default assembleHap

# 3. 运行：DevEco Studio 选择 default product + phone 模拟器 / 真机
#    切环境不改代码，只换 product（dev / test / beta / online），详见 10.2 / 10.3
```

---

## 二、工程结构

### 2.1 模块清单

| 模块 | 类型 | `.ets` | Index 导出 | 职责 |
| --- | --- | --- | --- | --- |
| `entry` | entry（HAP） | 7 | — | 应用入口：`EntryAbility`、`NavigationHost`（唯一 `@Entry`）、`SplashPage`、`MainPage`、`HomeTabs`（`NEW_TABS`）与 `SplashInfo`。无 `Index.ets`（不被任何模块依赖） |
| `lib_http` | shared（HSP） | 19 | 11 | 网络基础层，**零业务依赖**：`HttpClient` / `HttpConfig`（含 `HttpProvider`） / `SessionManager` / `AbsDS` / `Request` / `HttpCore` / `HttpResponseParser` / 拦截器 / 上传 / `BaseRes` / `ApiError` / `JsonUtils` |
| `lib_core_model` | shared（HSP） | 115 | 117 | 核心模型层：路由契约、Api 常量（12）、bean / request、Service（9 + `ApiClient`）、DataSource（9）、ViewModel（14）、`AppModule`（登录态）、`HttpProviderImpl`、`WebConfig` 等核心工具 |
| `lib_common` | shared（HSP） | 50 | 46 | 公共 UI 与通用工具：动态弹窗（6）、`ToolBar`、`BottomTabHost`、下拉刷新组件族（15）、`WebPage` / `PosterPage`、启动初始化 `AppInitModule`、定时器 `TimeModule`、22 个工具类文件 |
| `module_home` | shared（HSP） | 14 | 1 | 首页 Tab 内容（`HomeTabContent` / `HomeTabView`）+ 搜索页 `SearchPage`、播放页 `PlayPage` + 3 个业务弹窗 + 本地追剧记录（`DramaLocalStore` / `DramaLocalVM`） |
| `module_theater` | shared（HSP） | 8 | 1 | 剧场 Tab 内容（`TheaterTabContent` / `TheaterTabView`）：热榜 / 找剧及 2 个模块内工具 |
| `module_welfare` | shared（HSP） | 7 | 1 | 福利 Tab 内容（`WelfareTabContent` / `WelfareTabView`）：新人福利、每日看剧、日常任务卡片 |
| `module_me` | shared（HSP） | 12 | 1 | 我的 Tab 内容（`MeTabContent` / `MeTabView`）+ 设置、账号设置、隐私设置、关于我们、提现 5 个页面 + 3 个业务弹窗 |

> 业务模块与基础库全部是 HSP（HarmonyOS Shared Package），统一通过各自根目录的 `Index.ets` 对外导出；`entry` 是唯一 HAP。

### 2.2 依赖方向

```
entry (HAP)
 ├── lib_http ────────── 零业务依赖，域名 / token / UA / 会话失效全部由宿主注入
 ├── lib_core_model ──── lib_http
 ├── lib_common ──────── lib_core_model, lib_http
 ├── module_home ─────── lib_common, lib_core_model
 ├── module_theater ──── lib_common, lib_core_model
 ├── module_welfare ──── lib_common, lib_core_model
 └── module_me ───────── lib_common, lib_core_model
```

约束（违反任意一条都会导致循环依赖或包体积重复）：

- 依赖单向流动，**业务模块之间不互相依赖**；两个模块都要用的东西下沉到 `lib_common` / `lib_core_model`。
- `lib_http` 禁止 import `lib_core_model` 或任何业务模块；`lib_core_model` 禁止 import 任何 UI 模块（这也是 `AppContext`、`DesignShow`、`ToastUtils` 放在 `lib_common` 而不是核心层的原因）。
- 工具类落点判断：**核心链路（api / service / datasource / vm / module / router）自己要用的**放 `lib_core_model/utils`（`Constants` / `Logger` / `WebConfig` / `PreferenceUtil` / `DeviceUtil` / `Md5Util` / `AESCipherUtil`）；只在 UI 侧用到的放 `lib_common/utils`；只服务单个业务页面的放该模块 `utils/`。
- 无第三方加密库：MD5 与 AES/ECB/PKCS7 直接用系统 `@kit.CryptoArchitectureKit`，实现见 `lib_core_model/utils/Md5Util.ets` / `AESCipherUtil.ets`。
- 各模块 `oh_modules` 下是依赖模块的**源码副本**，全仓文本检索必须限定 `src` 目录，否则会命中副本、误判引用。

### 2.3 包入口

- 每个模块根目录的 `Index.ets` 就是 `oh-package.json5` 的 `main`，是唯一对外的收口点；新增对外能力**只在这里补一行导出**。
- 跨模块引用一律 `import { Xxx } from '<包名>'`，全仓无 `from '<包名>/src/...'` 深路径；模块内部文件之间用相对路径，禁止 import 自己的包名。
- barrel 内用 `export { default as X }` 把默认导出的单例 / struct 转成具名导出。
- 收口规模：`lib_core_model` 117 条 export、`lib_common` 46 条、`lib_http` 11 条，四个业务模块各 1 条；导出按「弹窗 → 页面与路由 → 组件 → 工具」等分组顺序排列，并在文件头注释中说明分组。
- 路由参数模型（`WebPageParams` / `PosterPageParams` / `PlayPageParams` 等）的唯一来源是 `lib_core_model`，`lib_common` 不再转发，业务侧直接从 `'lib_core_model'` 导入。

---

## 三、分层架构

### 3.1 分层图

```
┌──────────────────────────────────────────────┐
│ entry 壳层 (HAP)                              │
│  EntryAbility → NavigationHost(@Entry)        │
│  路由栈根：SplashPage → MainPage               │
├──────────────────────────────────────────────┤
│ 页面层（HSP）                                  │
│  module_* 页面 + lib_common 容器页             │
│  全部是 NavDestination，经 router_map 注册      │
├──────────────────────────────────────────────┤
│ ViewModel（lib_core_model/vm，14 个）          │
│  DramaHomeVM / HomeVM / TheaterVM /           │
│  SearchKeywordVM / DramaLocalVM / SplashVM /  │
│  UserVM / AccountVM / AuthVM / CaptchaVM /    │
│  OrderVM 等 —— 只做业务编排，只依赖 DS          │
├──────────────────────────────────────────────┤
│ DataSource（lib_core_model/datasource，9 个）   │
│  DramaHomeDS / TheaterDS / SplashDS / UserDS /│
│  AccountDS / AuthDS / CaptchaDS / OrderDS /   │
│  OldSysDS —— 调 Service + AbsDS.dispatch 分流  │
├──────────────────────────────────────────────┤
│ Service（lib_core_model/service，10 个文件）    │
│  ApiClient（统一持有）+ 9 个 XxxService 声明    │
├──────────────────────────────────────────────┤
│ 网络基础层（lib_http，零业务依赖）               │
│  HttpClient → Request → HttpCore →             │
│  HttpResponseParser / 拦截器 / SessionManager  │
├──────────────────────────────────────────────┤
│ 模型层（lib_core_model/model）                  │
│  bean/*（47 个）、request/*（9 个）             │
├──────────────────────────────────────────────┤
│ 基础设施                                        │
│  RouterModule / AppModule / AppContext /       │
│  PreferenceUtil / TimeModule / 弹窗 / 刷新组件   │
└──────────────────────────────────────────────┘
```

### 3.2 分层职责

| 层 | 位置 | 只做这些事 | 禁止 |
| --- | --- | --- | --- |
| 页面 | `module_*/pages`、`lib_common/pages` | 渲染、事件转发、页面级状态、跳转 | 出现 `Request` / `http` / `Service` / `DS` 直调 |
| 组件 | `module_*/widget`、`lib_common/widget` | 展示与事件上抛，状态用 `@Link` 挂在页面 | 自带业务请求、跨模块 import 别的业务模块 |
| ViewModel | `lib_core_model/vm` | 业务编排（参数加工、结果落地），返回 `Promise<T>` | 横向调用别的 VM（要用对方数据就调对方的下游 DS） |
| DataSource | `lib_core_model/datasource` | 取 Service、`dispatch` 分流、把响应转成业务数据 | 拼 UI 文案、做页面跳转 |
| Service | `lib_core_model/service` | 路径引用 + 参数组装，返回 `BaseRes<T>` | 直接 `new` 底层请求（只能调 `HttpClient`） |
| 传输 | `lib_http` | 发请求、反解、拦截器、会话失效识别 | import 任何业务包 |

### 3.3 各模块职责

| 模块 | 说明 |
|------|------|
| **entry** | 应用壳工程（HAP）：`EntryAbility` 负责生命周期回调与转调；`pages/NavigationHost` 为全应用唯一 `@Entry`，只托管全局 `NavPathStack`；`SplashPage` 启动页、`MainPage` 主框架页；`model/HomeTabs.ets` 配置底部 `TabSpec`；`EntryBackupAbility` 用于备份恢复 |
| **lib_http** | 网络传输层：`HttpClient`（get / post / oldGet / oldForm / getByDomain / upload）、`HttpCore`、`HttpResponseParser`、`AbsDS`、`SessionManager`、`HttpConfig`（全局配置与宿主注入契约）、基础参数与日志拦截器、`BaseRes`、`ApiError`、`JsonUtils` |
| **lib_core_model** | 核心数据层：API 路径常量（`AccountApi` / `UserApi` / `DramaApi` / `HomeApi` / `TheaterApi` / `SplashApi` 等 12 个）、Service 与 `ApiClient`、DataSource、ViewModel（含 `DramaLocalVM`）、本地短剧记录、路由表（`RouterPath` / `RouteContracts` / `RouteParams` / `RouterModule`）、`AppModule`、`HttpProviderImpl`、`WebConfig`、加解密与偏好存储工具 |
| **lib_common** | 公共基础库：通用组件（`ToolBar`、`LMList`、`SwipeRefreshLayout`、`BottomTabHost`）、弹窗体系（`DialogHolder`、`LoadingDialog`、`CommonTipDialog`、`PrivacyPolicyDialog` 等）、工具类（`NavigationUtils`、`WindowUtil`、`ToastUtils`、`AppContext`、`DesignShow` 等）、根容器页（`WebPage` / `PosterPage`）、应用初始化模块（`AppInitModule`、`TimeModule`） |
| **module_home** | 首页模块：顶部「剧单 / 推荐」Tabs；剧单分类列表；推荐流沉浸式视频卡片（自动播放、互动状态、观看历史与进度续播）；搜索页 `SearchPage`；播放详情页 `PlayPage`（选集、倍速、播放设置、品牌标语条）；本地追剧 / 收藏数据存储 |
| **module_theater** | 剧场模块：「热榜 / 找剧」子页左右滑动切换；热榜含推荐榜、热播榜、新剧榜、热搜榜四个子榜；找剧含 17 个题材分类页签与分页榜单 |
| **module_welfare** | 福利模块：可折叠头图与资产区、折叠后标题栏固定显示；金币 / 现金去提现入口、新人福利、每日看剧、日常任务卡片 |
| **module_me** | 个人中心模块：可折叠头图与标题栏、个人资料、提现 / 消息 / 偏好 / 客服四宫格、历史 / 在追 / 点赞 / 已购短剧列表；设置、账号设置、隐私设置、关于我们、提现等页面 |

> 模块内部按 `pages`（路由页）、`widget`（页面内组件）、`dialog`（业务弹窗）、`utils` / `model`（工具与状态）组织；路由页在各自 `resources/base/profile/router_map.json` 中注册。

---

## 四、导航架构

### 4.1 启动链路

1. `EntryAbility.onCreate` 调 `AppInitModule.initAbility(this.context)`：依次注入 `AppContext`、初始化 `PreferenceUtil`、`HttpClient.init(HttpProviderImpl)`、`AppModule.init()`（读盘载入登录态），幂等。
2. `EntryAbility.onWindowStageCreate` 调 `AppInitModule.initWindowStage(windowStage, 'pages/NavigationHost')`——`loadContent` 的参数是**文件路径**，不是路由名。
3. `NavigationHost` 只承载 `Navigation` 容器，不写业务：把 `RouterModule.get().navStack` 交给它，`aboutToAppear` 里 `replace` 到闪屏页。
4. `SplashPage` 先读 `HAS_AGREE_PRIVACY_KEY`：未同意则弹出 `PrivacyPolicyDialog`（不同意退出、同意后落盘）；已同意则请求开屏广告（`OldSysVM.sendSplashAdRequest`），有广告倒计时展示，无广告或请求失败直接 `NavigationUtils.goMain({ replace: true, animated: false })` 进入主页。
5. 其余所有页面都是 `NavDestination`，由 `NavPathStack` 调度；**不再使用已废弃的 `@ohos.router`**。

```ts
// entry/src/main/ets/pages/NavigationHost.ets
@Entry
@Component
struct NavigationHost {
  navPathStack: NavPathStack = RouterModule.get().navStack

  aboutToAppear(): void {
    // 挂首个路由页：replace 不留空壳，不带动画避免启动多一次转场
    NavigationUtils.goSplash({ replace: true, animated: false })
  }

  build() {
    Navigation(this.navPathStack) {
      // 容器本身不渲染业务内容，所有可见页面都是栈内的 NavDestination
    }
      .hideTitleBar(true)
      .hideToolBar(true)
  }
}
```

### 4.2 RouterModule 与 RouteContracts

跳转**不接受裸字符串**：`push / replace / backTo` 的入参是 `router/RouteContracts.ets` 里的契约对象（`Route<T>` = 路由名 + 参数类型）。路由名写错、参数类型不符、给无参路由传参，都在编译期报错。

| `RouterModule` 方法 | 说明 |
| --- | --- |
| `get()` | 获取单例 |
| `navStack` | 全局路由栈（readonly） |
| `push(route, param?, launchMode?, animated?)` | 入栈；`launchMode` 用系统 `LaunchMode`，默认 `STANDARD`，回主干 / 回登录页用 `POP_TO_SINGLETON` |
| `replace(route, param?, launchMode?, animated?)` | 替换栈顶（栈空等价 push），闪屏进主页用它 |
| `back(result?)` / `backTo(route)` | 出栈 / 回到指定具名页面（不存在则清栈） |
| `paramOf(context, route)` | 目标页 `onReady` 取参：`as` 断言收口在这一处，缺失返回 `undefined` |
| `backOtherThenMainPage()` | 回主页并关闭其余业务页（登录失效 / 被踢下线） |

```ts
import { RouterModule, RouteContracts, WebPageParams } from 'lib_core_model'

// 业务侧优先走 NavigationUtils.goXxx()；确无对应入口时再传契约对象
const params = new WebPageParams()
params.title = '隐私协议'
params.url = 'https://example.com/privacy'
RouterModule.get().push(RouteContracts.WebPage, params)          // 有参路由，类型由契约锁定

const data = RouterModule.get().paramOf(context, RouteContracts.WebPage) ?? new WebPageParams()
```

- `RouterPath.ets` 只存路由名常量，业务代码不直接引用，统一经 `RouteContracts`。
- 路由参数模型（`WebPageParams` / `PosterPageParams` / `PlayPageParams` / `SmsVerifyPageParams` 等）与 `PhoneModifyType` 住在 `lib_core_model`（`router/RouteParams.ets`、`model/bean/PhoneModifyType.ets`），避免契约层反向依赖 `lib_common`。
- 业务页面优先调 `lib_common` 的 `NavigationUtils.goXxx()`，启动模式、`push / replace` 选择与参数组装已在那里收口（`NavOptions`：`replace` / `animated`）。

### 4.3 路由表

当前在 `router_map.json` 中生效的具名路由共 11 条：

| 所属模块 | 路由名 | 源文件 | Builder |
| --- | --- | --- | --- |
| `entry` | `SplashPage` | `src/main/ets/pages/SplashPage.ets` | `SplashPageBuilder` |
| `entry` | `MainPage` | `src/main/ets/pages/MainPage.ets` | `MainPageBuilder` |
| `lib_common` | `WebPage` | `src/main/ets/pages/WebPage.ets` | `WebPageBuilder` |
| `lib_common` | `PosterPage` | `src/main/ets/pages/PosterPage.ets` | `PosterPageBuilder` |
| `module_home` | `SearchPage` | `src/main/ets/pages/SearchPage.ets` | `SearchPageBuilder` |
| `module_home` | `PlayPage` | `src/main/ets/pages/PlayPage.ets` | `PlayPageBuilder` |
| `module_me` | `SettingPage` | `src/main/ets/pages/SettingPage.ets` | `SettingPageBuilder` |
| `module_me` | `AccountSettingPage` | `src/main/ets/pages/AccountSettingPage.ets` | `AccountSettingPageBuilder` |
| `module_me` | `PrivacySettingPage` | `src/main/ets/pages/PrivacySettingPage.ets` | `PrivacySettingPageBuilder` |
| `module_me` | `AboutUsPage` | `src/main/ets/pages/AboutUsPage.ets` | `AboutUsPageBuilder` |
| `module_me` | `WithdrawPage` | `src/main/ets/pages/WithdrawPage.ets` | `WithdrawPageBuilder` |

几个刻意为之的选择与注意点：

- **闪屏页放 `entry`**：它是启动第一站，直接切主框架页，放任何单个业务模块都会引入反向依赖。
- **剧场 / 福利模块的 `router_map.json` 为空**：它们对外提供的是 Tab 内容组件（`XxxTabContent`）而非独立页面。
- **`RouteContracts` / `RouterPath` 中保留了部分历史契约**（`LoginPage`、`SmsVerifyPage`、`LocationCityPage`、`SelectCityPage`、`OldMainPage`、`OldProductDetailPage`、`OldStorePage`），对应页面与路由表条目目前未在当前工程落地；直接调用相关 `goXxx()` 会因路由未注册而白屏，使用前需先补齐页面与 `router_map.json`。
- **HSP 不声明 `module.json5` 的 `pages`、也没有 `main_pages.json`**：页面全部经 `routerMap` 注册，只有 `entry` 保留 `pages/NavigationHost` 作为窗口根容器。

### 4.4 页面模板

```ts
// 1. 固定签名 Builder，供 router_map.json 的 buildFunction 引用
@Builder
export function XxxPageBuilder(name: string, param: Object) {
  XxxPage()
}

// 2. 页面本体是 NavDestination，不是 @Entry
@Component
export struct XxxPage {
  navPathStack = RouterModule.get().navStack
  private readonly mNavDestinationId: string = 'xxx_nav_destination'

  build() {
    NavDestination() { /* 内容 */ }
      .id(this.mNavDestinationId)
      .hideTitleBar(true)
      .onReady((context: NavDestinationContext) => {
        this.navPathStack = context.pathStack
        this.params = RouterModule.get().paramOf(context, RouteContracts.XxxPage) ?? new XxxParams()
      })
      .onShown(() => { /* 刷新数据 / 弹键盘 / 弹窗 */ })
      .onHidden(() => { /* 停定时器 / 解绑输入法 */ })
      .onBackPressed(() => false)   // 返回 true 表示已消费
  }
}
```

### 4.5 页面编写要点

- **业务逻辑放 `onShown` / `onHidden`，不放 `aboutToAppear`**。`aboutToAppear` 只做与宿主无关的初始化；返回键退到空白容器的坑由根页面在 `onBackPressed` 里消费掉（主框架页通过 `BottomTabHost` 实现双击退出）。
- **页面超重时先抽组件、再抽逻辑**：一个 `NavDestination` 页面只留一个，可复用输入区 / 面板抽成模块内 `widget/` 的普通 `@Component`（不进 `Index.ets`、不进 `router_map.json`）。跨组件共享的输入值必须 `@Link` 挂在页面上，不能放子组件自有 `@State`。
- **依赖页面生命周期的副作用不要交给子组件自己的 `onVisibleAreaChange`**：转场期间子组件抓不到 `ratio=1`，回调整段不触发（表现为「键盘弹出但输不进字」，且编译运行都不报错）。正确做法是页面在 `onShown` / `onHidden` 改一个状态，用 `@Prop` + `@Watch` 传给子组件执行绑定 / 解绑。
- **弹窗统一用动态弹窗单例**：文件内含参数类 + 内容组件 + 单例，页面只调 `XxxDialog.show(...)` / `close()`，不声明 `CustomDialogController` 字段；挂载 / 层级 / 释放由 `lib_common/utils/DialogHolder` 统一实现（`UIContext.PromptAction#openCustomDialog` + `ComponentContent`）。需要弹窗随页面被新页面覆盖时，`show()` 传页面自己的 `this.getUIContext()` 与 `NavDestination` 的 id（如 `PlayPage` 的 `dialogOptions()`）。
- **底部 Tab 页不各写一份**：`MainPage` 只渲染 `lib_common` 的 `BottomTabHost`，差异只在自己那份 `TabSpec[]`；TabBar 视图、页面壳（工具栏 / 底色 / 登录引导条）、双击退出、登录态回首页都在 `BottomTabHost` 里，登录态由它 `@StorageLink` 订阅。

### 4.6 状态管理与页面壳

- **应用初始化**：`EntryAbility` 将上下文注入、HttpClient 宿主注入、登录态载入、窗口配置统一交给 `lib_common` 的 `AppInitModule`（详见第九章）。
- **底部导航**：`BottomTabHost` 按 `TabSpec[]` 渲染 Tabs 与 TabBar（首页 / 剧场 / 福利 / 我的），各业务模块提供 `XxxTabView`（`wrapBuilder` 注入）与 `XxxTabContent`；`TabSpec` 支持 `hideToolBar`、`header`、`loginGuide`、`pageColor`、`pageGradient`、`paddingHorizontal` 等配置。
- **全局状态**：通过 `AppStorage` 发布，组件使用 `@StorageLink` + `@Watch` 订阅，例如：
  - `TAB_ACTIVE_STORAGE_KEY`：当前激活底部 Tab（值为 `tabId:时间戳`），切回 Tab 时刷新数据
  - `TAB_SWITCH_STORAGE_KEY`：请求底部 Tab 切换到指定 id（`switchBottomTab(id)`）
  - `TAB_BADGE_STORAGE_KEY`：Tab 角标映射（`setTabBadge(id, count)`）
  - `HOST_VISIBLE_STORAGE_KEY`：主页面是否可见，业务页覆盖时暂停首页视频播放
  - `LOGIN_DATA_STORAGE_KEY`：登录态变化，触发资料与记录刷新
  - `NAVIGATION_INDICATOR_HEIGHT_KEY`：底部导航条避让高度
  - 模块内状态：`HomeRecommendState`（推荐流当前页 `HOME_RECOMMEND_INDEX_KEY` 与前台可播放状态 `HOME_RECOMMEND_FOREGROUND_KEY`）、`TheaterFoundState`（找剧当前分类 `THEATER_FOUND_INDEX_KEY`）
- **本地持久化**：统一走 `lib_core_model/utils/PreferenceUtil.ets`（库名 `ydj_hm.db`），键集中在 `lib_core_model/utils/Constants.ets`（如 `LOGIN_DATA_KEY`、`USER_INFO_DATA_KEY`、`LOGIN_TOKEN_KEY`、`DEVICE_ID_KEY`、`HAS_AGREE_PRIVACY_KEY`、`SYS_FLAG_KEY`）；登录态单一数据源是 `AppModule`。
- **状态栏**：通过 `WindowUtil.setSystemBarContentColor(...)` 随头图折叠与 Tab 切换调整状态栏图标深浅色。

---

## 五、网络链路

### 5.1 调用链

```
Page/组件
 └─ XxxVM.xxxRequest()                    业务编排：只调 DS
     └─ XxxDS.xxx()                       取 ApiClient 的 Service，响应交 dispatch 分流
         └─ AbsDS.dispatch<T>()           模板方法：成功 resolve(data)，失败 reject(ApiError)
             └─ ApiClient.xxx()           取实例（Service 由 ApiClient 构造时创建并持有）
                 └─ XxxService.xxx()      路径引用 + 参数组装
                     └─ HttpClient.get/post/oldGet/oldForm()   唯一 new Request 的位置
                         └─ HttpCore.send<T>()                  await prepareHeader() → http.request
                             └─ HttpResponseParser.parseResponse()   反解 + code 归一化 + message 兜底
```

### 5.2 各层文件与职责

| 层 | 文件 | 职责 |
| --- | --- | --- |
| 接口常量 | `lib_core_model/api/*.ets`（12 个） | 只放路径常量（`static readonly`），路径无前导 `/` |
| 接口声明 | `service/*Service.ets`（9 个） | 一个业务一个 Service，类默认导出，实例由 `ApiClient` 创建 |
| Service 管理 | `service/ApiClient.ets` | 应用级 API 客户端，持有 `account / auth / captcha / dramaHome / oldSys / order / splash / theater / user` |
| 数据源 | `datasource/*DS.ets`（9 个） | 继承 `lib_http/datasource/AbsDS`，调 Service 并过 `dispatch` |
| 分流 | `lib_http/datasource/AbsDS.ets` | `dispatch` 模板方法、成功 / 失败分流、401/409 交 `SessionManager` |
| 全局配置 | `lib_http/HttpConfig.ets` | `TIME_OUT` / `logEnable` / 全局 header 表 / `HttpProvider` 注入契约 |
| 传输 | `lib_http/HttpClient.ets` | 唯一允许 `new Request` 的位置：`init`、`addHeader`、GET / POST / 老系统 GET / 老系统表单 / 指定域名 GET / 上传 |
| 请求组装 | `lib_http/core/Request.ets` | url、query、path 参数、JSON body、表单 body、请求头、超时 |
| 发送 | `lib_http/core/HttpCore.ets` | `http.createHttp()`、文件上传 `request.uploadFile` |
| 反解 | `lib_http/core/HttpResponseParser.ets` | HTTP 状态判断、`code/err` 归一化、`message/msg` 兜底 |
| 拦截器 | `lib_http/interceptor/*.ets` | `BasicParamsInterceptor`（Content-Type / VersionCode / token / 全局头）、`LogInterceptor` |
| 响应壳 | `lib_http/model/BaseRes.ets` | `BaseRes<T>` 归网络层，`lib_core_model` 的 `Index.ets` 直接再导出 |
| 宿主注入 | `lib_core_model/module/HttpProviderImpl.ets` | 域名（`WebConfig`）、token（`AppModule`）、老系统 UA（`DeviceUtil`）、会话失效动作 |
| 会话 | `lib_http/SessionManager.ets` | 401/409 的唯一识别入口，归一化后上报宿主 |
| 错误载体 | `lib_http/model/ApiError.ets` | Promise 失败的唯一载体（`code` + `message`），由 `AbsDS` 构造 |
| 上传 | `lib_http/core/UploadImgRequest.ets` 等 | 上传请求组装、上传结果模型与上传中状态 |

### 5.3 关键约定

- **状态码**：`'0'` 成功、`'401'` 验签失败 / 登录失效、`'409'` 其他设备登录被踢、`'network error'` 请求本身失败、默认 `'-1'`。
- **错误载体唯一**：失败统一 `reject(new ApiError(code, message))`，`reject` 只传一个参数；网络层异常不向下 reject，而是 `resolve` 一个 `code='network error'` 的失败响应，再由 `AbsDS` 转 `ApiError`。
- **状态码必须归一化**：报文里的 `code` 可能是 number 也可能是 string，必须经 `parseResponse` 转成字符串再比较，禁止在调用方写 `=== 0`。
- **VM 只编排**：文件内不得出现 `Request`、`http`、`HttpCore`、`Service`，只依赖对应 DS；VM 之间不横向调用，需要别的业务数据就走对方的下游 DS。
- **Service 只由 `ApiClient` 创建**：DS 只写 `ApiClient.xxx()` 这类取法，不得 import 具体 Service（`ApiClient → Service → HttpClient` 单向）。
- **老系统接口**统一走 `HttpClient.oldGet()` / `oldForm()`：自动切 `OLD_*` 域名、`x-www-form-urlencoded` 提交、按接口补 `user-agent`；成功 / 失败字段是 `err` / `msg`。
- **Token**：`Request.prepareHeader()` → `BasicParamsInterceptor.build()` 异步取 token 写入 `ydj-token-front` 头，因此 `HttpCore.send` 必须先 `await prepareHeader()` 再发。
- **`lib_http` 零业务依赖**：需要新业务信息时给 `HttpProvider` 加方法并在 `HttpProviderImpl` 实现；注入入口只有一处——`AppInitModule.initAbility()` 里的 `HttpClient.init(HttpProviderImpl)`。
- **响应壳兼容**：`HttpResponseParser` 兼容统一响应壳（`code` / `err` + `data`）、老系统 `err` / `msg` 以及无响应壳的裸报文接口，不为单一接口增加专用字段。
- **禁止** `new Promise` 使用 `async` executor（内部抛错不会被 reject 捕获）。

### 5.4 域名与环境

环境与域名集中于 `lib_core_model/utils/WebConfig.ets`，但**当前环境不是手改的**：由构建渠道（product）在编译期注入 `BUILD_MODEL_CODE`，`WebConfig` 据此 `switch` 出对应域名（机制见 10.3）。四套环境各影响三组域名：新系统 `*_BASE_URL`、老系统 `OLD_*_BASE_URL`、H5 `H5_*_BASE_URL`（配合 `getTopicUrl()` 拼专题页）。域名不进 `lib_http`：由 `HttpProviderImpl.getBaseUrl()` 转交，`lib_http` 只向 `HttpConfig` 要当前域名。

---

## 六、资源与尺寸

### 6.1 颜色

**全项目颜色只维护一份**，落在 `AppScope/resources/base/element/color.json`（152 条：`white` / `transparent` / 品牌橙 `color_FF3C00` 与 `color_accent`、文字灰阶、遮罩色等），业务侧一律 `$r('app.color.xxx')`。

- `$r('app.xxx')` 在每个 HAP/HSP 内解析的是「**本模块 resources + AppScope**」，所以放 AppScope 既能被所有模块直接取用，又不涉及跨包语法。
- **禁止** `$r('[lib_common].color.xxx')` 这类带 `[]` 包名的跨 HSP 写法：包名与资源名都不参与编译期校验，写错只在运行时静默失效（控件变色 / 透明），且把颜色归属扩散到几十个调用点。
- `lib_common` 与各业务模块不再持有自己的 `color.json`；新增颜色直接往 AppScope 这份表里加并复用已有色值，不要另建同色异名条目。
- **例外**：`entry` 的 `start_window_background` 仍在 `entry/src/main/resources/base|dark/element/color.json`——`module.json5` 的 `startWindowBackground` 只接受 `$color:name`，不支持跨包引用，且需要 base / dark 两套值。
- 当前颜色**没有深色变体**；若要支持暗色主题，需在 `AppScope/resources/dark/element/color.json` 补同名覆盖项。

### 6.2 字符串与图片

与颜色相反，**就近放置**：只有被两个以上模块使用的才放 `AppScope/resources`，单模块专用的一律放该模块的 `src/main/resources/base/element|media`。

| 位置 | element | media | 说明 |
| --- | --- | --- | --- |
| `AppScope` | color 152、string 1、lpx 751 | 6 | 颜色表 + `app_name` + 尺寸标尺 + 应用图标与启动素材 |
| `entry` | color 1（+ dark 1）、string 13 | 16 | 启动窗口背景、闪屏与底部 Tab 图标、权限 reason、Tab 文案 |
| `lib_common` | string 19 | 10 | 刷新 / 空态 / 网络错误 / 返回图标，隐私政策与协议文案 |
| `lib_http` | string 1 | 0 | 仅 `shared_desc`（供 `module.json5` 的 description） |
| `lib_core_model` | — | — | 无 resources |
| `module_home` | string 1 | 29 | 仅 `shared_desc` 与首页 / 搜索 / 播放页切图 |
| `module_theater` | string 1、float 1 | 5 | `shared_desc`、占位字号与剧场切图 |
| `module_welfare` | string 1、float 1 | 9 | `shared_desc`、占位字号与福利切图 |
| `module_me` | string 1、float 1 | 20 | `shared_desc`、占位字号与我的页切图 |

`module.json5` 里 `requestPermissions[].reason`、`icon`、`label`、`startWindowIcon`、`startWindowBackground` 引用的资源必须能在「本模块 + AppScope」解析，不能跨 HSP 引用其他模块的资源。

### 6.3 尺寸适配（lpx）

- 设计稿宽度按 **750** 标注，尺寸以 `$r('app.string.lpx_XX')` 引用，标尺表在 `AppScope/resources/base/element/design_750_750_lpx.json`：`lpx_1 ~ lpx_750`（共 751 条，另有一条历史别名 `750lpx`），值形如 `"24.00lpx"`，设计稿 1px 对应 1lpx。`entry` 的 `main_pages.json` 中 `window.designWidth` 为 `750`、`autoDesignWidth` 为 `false`。
- 换算统一走 `lib_common/utils/DesignShow.ets` 导出的 `lpx2fp` / `lpx2vp` / `lpx2px` / `px2lpx` / `vp2lpx`，内部用 `AppContext` 注入的 `UIContext` 完成像素换算；另有 `getVp / getFp / getVp2 / getPx / adaptDimension` 等基于 `DesignShow` 的适配方法，**不再用全局 `px2vp` / `px2fp`**。
- 这张表是连续查表资源（文件在用、条目未必都被引用），保持连续不裁剪——裁剪后新增设计尺寸将无资源可引用。

---

## 七、公共 UI 与工具（lib_common）

| 目录 | 数量 | 内容 |
| --- | --- | --- |
| `dialog/` | 6 | `CommonConfirmDialog`、`CommonTipDialog`、`LoadingDialog`、`PermissionUseTipDialog`、`PrivacyPolicyDialog`（首启隐私政策，不同意即退出）、`PrivacyPolicyTipDialog`。均为动态弹窗单例，页面只调 `show()` / `close()`；依赖业务数据或 VM 的弹窗不进公共库（如 `module_home/dialog` 的选集 / 倍速 / 播放设置弹窗、`module_me/dialog` 的注销 / 换绑手机 / 推荐关闭确认弹窗） |
| `widget/` | 18 | `ToolBar`（1，统一标题栏 / 返回）；`widget/tab/`（2：`BottomTabHost`、`TabSpec`，含 `TabIds` / `TabPageGradient` / `switchBottomTab` / `setTabBadge` 等）；`widget/refresh/`（15：`LMList`、`RefreshConfig`、`RefreshState`、`PageState`、`CommonDataSource`、`PullDownRefresh`、`PullUpLoadMore`、`SwipeRefreshLayout`、`RefreshHeader`、`RefreshLoading`、`EmptyLayout`、`LoadFailedLayout`、`LoadEndLayout`、`LoadMoreLayout`、`RefreshLayoutPrams`） |
| `pages/` | 2 | 通用容器页：`WebPage`（带进度条 H5，返回键优先回退网页历史）、`PosterPage`（图片预览） |
| `module/` | 2 | `AppInitModule`（启动初始化与装配）、`TimeModule`（定时器登记表） |
| `utils/` | 22 | 21 个 `.ets` + `PictureSelectUtil.ts`：`AppContext`、`AppUtil`、`AppStorageConstants`、`CacheCleanUtil`、`AmountUtil`、`DramaShowUtil`、`DateUtil`、`EmailUtil`、`PhoneUtil`、`TimeUtil`、`BitmapUtil`、`ClipboardUtil`、`LocationUtil`、`PermissionHelper`、`PermissionsUtil`、`PictureSelectUtil`、`DesignShow`、`DialogHolder`、`ToastUtils`、`WindowUtil`、`NavigationUtils`、`Calc`（内部使用） |

- 列表页统一 `LMList` + `RefreshConfig`，通过 `@BuilderParam` 注入 `itemLayout` / `emptyLayout` / `loadEndLayout`，由 `PageState` 驱动「加载中 / 成功 / 失败 / 空数据」四态；一次性返回数据用 `SwipeRefreshLayout`。
- 只服务单个业务页面的格式化 / 展示工具留在该业务模块（如 `module_home/utils/DramaUiUtil`、`module_theater/utils/TheaterUiUtil`、`module_me/utils/MeUiUtil`）。
- 组件与工具统一从包入口导入：`import { ToolBar, LMList, RefreshConfig } from 'lib_common'`。

---

## 八、编码规范

### 8.1 通用编码约定

1. **注释用中文**：新增类、方法、复杂逻辑一律中文注释；文件头保留 `Copyright (C) 2026-2035, by Victor` 与 `File / Author / Date / Description` 模板（历史文件中的旧年份头不改动）。
2. **类内不用 `static` 方法**：写成实例方法，原静态属性改 `readonly` 成员，类内统一 `this.xxx`；对外 `export default new X()` 暴露单例。`Api` / `Constants` / `RouterPath` / `RouteContracts` 这类纯常量类仍用 `static readonly` 字段（既有 `RouterModule.get()` 等历史写法保持兼容，新增代码按实例方法写）。
3. **导入方式**：跨模块走包入口 `import { Xxx } from '<包名>'`，禁止 `<包名>/src/...` 深路径；同模块内引用默认导出的文件仍用 `import X from './Xxx'`。**顺序固定为「三方 SDK → 工程内包 → 模块内相对路径」**，组内保持原序、组间不留空行；各模块 `Index.ets` 的 `export ... from` 同样按此顺序。

   ```ts
   import { window } from '@kit.ArkUI'      // 三方 SDK
   import { Logger } from 'lib_core_model'  // 工程内包
   import AppContext from './AppContext'    // 模块内相对路径
   ```

4. **Promise 规范**：单错误载体 `ApiError`；`reject` 只传一个参数；`new Promise` 内不用 `async` executor；保证资源释放与最终态完整。
5. **ArkTS 语言限制**：
   - **不支持方法重载**：同义不同参只能换名（如 `PhoneUtil` 的脱敏方法按场景分开命名）。
   - **不支持构造签名类型 / 反射**：不能按类取 Service 实例，`ApiClient` 用「私有字段 + 同名 getter」持有。
   - **`HashMap` 不支持下标赋值**：必须 `set()` / `get()` / `forEach()`。
6. **禁止 `getContext(this)`**：非 UI 工具类统一从 `AppContext` 取上下文；吐司统一 `ToastUtils`（内部用 `UIContext.PromptAction`）。
7. **禁止废弃路由**：不新增 `@ohos.router`，跳转走 `RouterModule` + `RouteContracts`，优先 `NavigationUtils.goXxx()`。
8. **权限成对申请**：`LOCATION` 必须与 `APPROXIMATELY_LOCATION` 在同一次 `requestPermissionsFromUser` 里一起申请，否则系统不弹授权框。
9. **资源落点**：颜色统一进 `AppScope`（6.1），字符串与图片就近放置（6.2）；`$r()` 的资源名**不参与编译期校验**，改名 / 删资源后必须核对「本模块 + AppScope」是否都取得到。
10. **定时器规范**：`setTimeout` / `setInterval` 一律走 `TimeModule`。key 用 `TimeModule.buildKey('页面名', '用途')`；需取消的用 `setTimeout(key, cb, delay)` / `setInterval(...)`（同 key 重复注册先清旧），短命去抖用 `setTimeoutOnce`；页面在 `aboutToDisappear` 或 `onHidden` 里 `clear(key)` / `clearByPrefix('页面名:')`，退出应用时 `AppUtil.exitApp()` 已 `clearAll()`。

### 8.2 UI 开发规范

1. **尺寸适配**：设计稿基准宽 750，尺寸一律使用 `$r('app.string.lpx_N')`（N 为 750 基准整数），字号使用 `lpx2fp(N)`，颜色使用 `$r('app.color.color_XXXXXX')`。
2. **页面形态**：路由页固定为 `export function XxxPageBuilder(name: string, param: Object)` + `export struct XxxPage` + `NavDestination`，`.hideTitleBar(true)`，业务副作用挂 `.onShown()` / `.onHidden()`。
3. **文本排版**：同一视觉行的多段文本合并为一个 `Text` + `Span`，小图标 + 一行文字使用 `ImageSpan`（`verticalAlign(ImageSpanAlignment.CENTER)`）；文本不写 `lineHeight`，行高换算为上下 padding；同一方向不层层嵌套容器。
4. **图片资源**：设计切图统一 3 倍图，文件名不带 `@3x`，命名规范为 `ic_xxx`（小图标）、`img_xxx`（大图），引用时使用 `Image($r('app.media.xxx')).objectFit(...)` 并显式给出 lpx 宽高；返回键由 `ToolBar` 内置，不在业务模块重复放图。
5. **公共组件**：标题栏用 `ToolBar`；下拉刷新一次性返回数据用 `SwipeRefreshLayout`，分页 / 上拉加载更多用 `LMList`（配合 `RefreshConfig` 的加载 / 成功 / 失败 / 空态）；底部导航用 `BottomTabHost` + `TabSpec`。
6. **弹窗与提示**：弹窗统一走 `DialogHolder`（参数类 + 内容组件 + `new DialogHolder<T>(wrapBuilder(Builder))`），轻提示用 `ToastUtils`，加载态用 `LoadingDialog`。
7. **代码约束**：类内不使用 `static` 方法，统一实例方法 + `readonly` 成员；不使用 `@ohos.router`；不使用 `getContext(this)`，非 UI 类从 `AppContext` 取上下文；业务数据使用 `?? ''` / `?? []` 兜底。
8. **文件头**：源文件统一保留 `Copyright (C) 2026-2035, by Victor` 与 `File / Author / Date / Description` 注释。

---

## 九、启动与权限

`EntryAbility` 只保留生命周期回调与转调，初始化全部在 `lib_common/src/main/ets/module/AppInitModule.ets`：

| 时机 | 动作 |
| --- | --- |
| `onCreate` → `AppInitModule.initAbility(context)` | 先注入上下文（`AppContext.setAbilityContext`；`PreferenceUtil.init` 让核心层自持同一份上下文，core 不能反向依赖 `lib_common`），再做应用装配：`HttpClient.init(HttpProviderImpl)`（域名 / token / 老系统 UA / 会话失效，必须在首个请求前完成）+ `AppModule.init()`（读盘载入登录态）。幂等，重复调用直接忽略 |
| `onWindowStageCreate` → `initWindowStage(windowStage, 'pages/NavigationHost')` | 注册 `windowStageEvent` 日志；`WindowUtil` 设置竖屏；`loadContent` 加载唯一条目页；`setColorMode(COLOR_MODE_NOT_SET)` 跟随系统深浅色 |
| `loadContent` 回调 → `applyWindowConfig` | 注入主窗口 `UIContext`；`setWindowLayoutFullScreen(true)` 全屏；读取导航条避让高度写入 `AppStorage`（`NAVIGATION_INDICATOR_HEIGHT_KEY`） |

启动窗口用 `startWindowIcon` + `startWindowBackground`（背景色 `app.color.start_window_background`，entry 内 base 白 / dark 黑）。另外注册 `EntryBackupAbility`（`type: backup`）用于备份恢复。首启隐私流程在 `SplashPage`：`HAS_AGREE_PRIVACY_KEY` 未同意时弹出 `PrivacyPolicyDialog`（内嵌于本页 `NavDestination` 层级），同意后落盘，不同意调用 `AppUtil.exitApp()`。

`entry/src/main/module.json5` 声明的权限：

| 权限 | 用途 |
| --- | --- |
| `ohos.permission.INTERNET` | 网络请求 |
| `ohos.permission.READ_MEDIA` | 选择图片 |
| `ohos.permission.CAMERA` | 拍照 |
| `ohos.permission.APPROXIMATELY_LOCATION` + `ohos.permission.LOCATION` | 定位（必须成对申请） |
| `ohos.permission.APP_TRACKING_CONSENT` | 广告标识（OAID） |

---

## 十、构建渠道与调试

### 10.1 基础环境

1. 确保已安装 **DevEco Studio 26.0.1.290**（或兼容版本）及 **HarmonyOS SDK**
2. 配置根目录 `local.properties` 中的 SDK 路径（仅保存本机路径，不应提交到版本库）
3. 确保网络可访问华为镜像仓库及接口域名
4. 在 DevEco Studio 中配置自动签名，或使用工程内 `.sign/sign-config.json5` 的签名配置

### 10.2 五个 product

根 `build-profile.json5` 的 `app.products` 定义了 5 个构建渠道。**渠道只决定编译期注入的两个常量**，其余行为全由它们推导：

| product | `BUILD_MODEL` | `BUILD_MODEL_CODE` | 用途 |
| --- | --- | --- | --- |
| `default` | `DEV` | `0` | hvigor 强制保留的默认产品，配置等同 dev；IDE 直接运行时用的就是它 |
| `dev` | `DEV` | `0` | 开发环境 |
| `test` | `TEST` | `1` | 测试环境 |
| `beta` | `BETA` | `2` | 体验 / 预发环境 |
| `online` | `ONLINE` | `3` | 线上环境 |

公共构建配置：

- `targetSdkVersion`：`26.0.1`；`compatibleSdkVersion`：`6.1.1(24)`；`runtimeOS`：`HarmonyOS`
- `strictMode`：`caseSensitiveCheck: true`、`useNormalizedOHMUrl: true`
- `buildModeSet`：`debug` / `release`（通过 `-p buildMode=debug|release` 选择，发布包用 `release`；release 默认不开混淆）

两条不能踩的线：

- **`default` 不能删也不能改名**：hvigor 找不到 default product 直接报 `00303040`。不能像其他平台的风格配置那样用渠道名完全替掉默认构建类型，只能在 default 之上叠加。
- **8 个模块的 `targets[].applyToProducts` 必须列全 5 个 product**（目前都已列全）。漏一个，该 product 下模块找不到 target，直接构建失败；这个字段也不能抽成公共配置。

### 10.3 渠道是怎么生效的

```
build-profile.json5  products[].buildOption.arkOptions.buildProfileFields
        └─ 构建期为每个模块生成 BuildProfile（含 HSP 的 lib_core_model）
             └─ WebConfig：import BuildProfile from 'BuildProfile'
                  BUILD_MODEL      = BuildProfile.BUILD_MODEL_CODE   // 0 / 1 / 2 / 3
                  BUILD_MODEL_NAME = BuildProfile.BUILD_MODEL        // DEV / TEST / BETA / ONLINE
                       └─ getBaseUrl(isOldSystem) / getH5BaseUrl() 按 code switch 出对应域名
```

**切环境不需要改任何代码**，只换 product：IDE 里选对应 product 运行，或命令行传 `-p product=dev|test|beta|online`。新系统 / 老系统 / H5 三组域名随同一个 code 一起切，不要再回去手改 `WebConfig` 的常量或 `BUILD_MODEL`。

### 10.4 命令行构建

工程无 `hvigorw` 包装脚本，直接调 DevEco 内置 hvigor：

```powershell
# 设置 SDK 路径（按本机实际安装目录调整）
$env:DEVECO_SDK_HOME = "D:\soft\DevEcoStudio\sdk"

# 单模块编译：应用壳 HAP
& "D:\soft\DevEcoStudio\tools\node\node.exe" "D:\soft\DevEcoStudio\tools\hvigor\bin\hvigorw.js" `
  --mode module -p module=entry@default -p product=default assembleHap

# 单模块编译：HSP（以 module_home 为例，lib_common 同理）
& "D:\soft\DevEcoStudio\tools\node\node.exe" "D:\soft\DevEcoStudio\tools\hvigor\bin\hvigorw.js" `
  --mode module -p module=module_home@default -p product=default assembleHsp
```

| 目标 | 命令 |
|------|------|
| 应用壳 HAP | `hvigorw --mode module -p module=entry@default -p product=default assembleHap` |
| 指定产品 | 将 `-p product=default` 替换为 `dev` / `test` / `beta` / `online` |
| 业务模块 HSP | `hvigorw --mode module -p module=module_home@default -p product=default assembleHsp` |
| 公共库 HSP | `hvigorw --mode module -p module=lib_common@default -p product=default assembleHsp` |
| 整包（含全部 HSP） | `hvigorw --mode project -p product=online -p buildMode=release assembleApp` |
| 清理构建 | 在命令后追加 `clean`，或先执行 `hvigorw clean` |
| 代码检查 | `hvigorw --mode module -p module=entry@default -p product=default codeLinter` |

- `shared` 模块的任务名是 `assembleHsp`，**没有 `assembleHar`**。
- 改完某个 HSP（如 `lib_common`、`module_home`）后，建议单独跑一次该模块的 `assembleHsp` 验证，不要只看 `entry` 的 `assembleHap`。
- 改完资源或公共包、行为却跟旧的一样，先 `clean` 再编，避免增量缓存漏更新。
- 也可直接使用 DevEco Studio 的 Build 菜单或 Run 按钮。

### 10.5 编译产物与签名

编译完成后，HAP 产物输出在 `entry/build/default/outputs/default/` 目录：

```
entry/build/default/outputs/default/
├── entry-default-signed.hap       # 已签名 HAP（可直接安装）
├── entry-default-unsigned.hap     # 未签名 HAP
├── pack.info                      # 包信息
└── mapping/sourceMaps.map         # SourceMap
```

应用信息（见 `AppScope/app.json5`）：

| 字段 | 值 |
|------|----|
| bundleName | `com.victor.settle` |
| versionName | `1.0.0` |
| versionCode | `1000000` |
| 应用名称 | 暮屿 |

签名配置：

- 工程签名材料位于 `.sign/sign-config.json5`，在 `build-profile.json5` 中以 `signingConfig: default` 引用
- 真机安装需要保证签名证书与设备匹配，推荐在 DevEco Studio 的 **File → Project Structure → Signing Configs** 中勾选自动签名
- `local.properties` 仅保存本机 SDK 路径，不应提交到版本库

### 10.6 常见构建错误

| 报错 / 现象 | 原因与处理 |
| --- | --- |
| `00303040 Unable to find or load the default product` | `products` 里删了或改名了 `default`，恢复它并保留其余渠道 |
| `00303312 Cannot find the corresponding SDK version` | `DEVECO_SDK_HOME` 指向了外部 SDK，必须指 DevEco 内置 `sdk` |
| 找不到 `assembleHar` / `00306054` | shared 模块只有 `assembleHsp` |
| `Cannot find module 'lib_xxx/...'` | 新增 `file:` 依赖后没跑 `ohpm install --all` |
| 切了 product 但接口还打到旧域名 | `WebConfig` 里的域名常量被手改过；域名只认 `BuildProfile.BUILD_MODEL_CODE`，把常量恢复成四套固定值再按渠道编译 |
| 改了公共包行为没变化 | 增量缓存，先 `clean` 再编；HSP 改动单独跑该模块的 `assembleHsp` 验证 |
| 构建产物没变化 | 增量缓存，先 `clean` 再编 |

### 10.7 分发脚本与辅助文件

| 文件 | 说明 |
|------|------|
| `docs/upToFir.py` | 上传安装包到 **fir.im** 测试分发平台，接收地址、应用名、包名、版本号、API Token、图标路径、安装包路径、构建号、更新日志等参数 |
| `docs/upToPgyer.py` | 上传安装包到 **蒲公英** 测试分发平台，接收安装包路径、API Key、更新描述，支持自动轮询构建状态 |
| `docs/app_icon_1024.png` / `docs/app_icon_512.png` | 应用图标源图 |
| `docs/foreground.png` / `docs/startIcon.png` | 分层图标前景图与启动页图标 |
| `docs/images/` | README 展示的应用截图 |

> 分发脚本中的 Token 请自行替换，切勿提交真实凭据。

---

## 十一、构建性能与代码质量

hvigor 构建参数可在 `hvigor/hvigor-config.json5` 的 `execution`、`logging`、`nodeOptions` 中配置：

| 配置项 | 说明 |
|--------|------|
| `daemon` | 复用编译守护进程，减少初始化开销 |
| `incremental` | 开启增量编译，只编译变更部分 |
| `parallel` | 多模块并行编译 |
| `typeCheck` | 按需开启 ArkTS 类型检查 |
| `optimizationStrategy` | 构建策略：`memory` / `performance` |
| `maxOldSpaceSize` | 守护进程 Node 内存上限，默认 8192 MB |
| `analyze` | 构建耗时分析：`normal` / `advanced` / `ultrafine` |

代码质量：

- 根目录 `code-linter.json5` 配置 ArkTS 静态检查，启用性能推荐规则与 TypeScript ESLint 推荐规则，并对不安全的加密 / 哈希 / 签名算法单独设为 error / warn
- `build-profile.json5` 开启严格模式：`caseSensitiveCheck`（大小写校验）与 `useNormalizedOHMUrl`（规范化模块路径）
- 各模块保留 `ohosTest` 与 `test` 测试目录，可基于 Hypium 编写单元测试与 UI 测试

---

## 十二、常见任务指引

### 12.1 常见任务速查

| 要做的事 | 改哪里（顺序即依赖顺序） |
| --- | --- |
| **新增页面** | ① 所属模块 `resources/base/profile/router_map.json` 加 `name / pageSourceFile / buildFunction / data.description` → ② `lib_core_model/router/RouterPath.ets` 加常量 → ③ `RouteContracts.ets` 加契约（无参 `Route<void>`，有参绑参数类，参数类放 `RouteParams.ets`）→ ④ 页面按 4.4 模板实现 → ⑤ 需要外部跳转时在 `lib_common/utils/NavigationUtils.ets` 补 `goXxx()`。四处名称 / 入口必须完全一致，漏改只在运行时白屏 |
| **新增接口** | `api/XxxApi.ets` 加路径常量（全大写、无前导 `/`）→ `model/request/XxxReq.ets` / `model/bean/XxxInfo.ets` 加请求 / 响应模型（字段全部可选 `?:`，数组用原生 `T[]?`）→ `service/XxxService.ets` 加方法（调 `HttpClient.get` / `post` / `oldForm` 等）→ `service/ApiClient.ets` 加私有字段与同名 getter → `datasource/XxxDS.ets` 继承 `AbsDS`，方法体一行 `return this.dispatch(ApiClient.xxx().yyy(...))` → `vm/XxxVM.ets` 暴露 `Promise<T>` → `lib_core_model/Index.ets` 补导出 → 页面从 `'lib_core_model'` 引入 VM 与 `ApiError` |
| **新增 / 调整底部 Tab** | 内容模块提供 `@Builder export function XxxTabView()`（配套 `XxxTabContent`），在 `entry/src/main/ets/model/HomeTabs.ets` 的 `NEW_TABS` 加一项 `TabSpec`（`id` 取 `TabIds`，`title`、图标文案、`content: wrapBuilder(XxxTabView)`，按需 `hideToolBar` / `loginGuide` / `pageColor` / `pageGradient` / `paddingHorizontal`）。内容未实现也先建空 `XxxTabContent`，不复用别的业务模块组件。改 `BottomTabHost` 公共行为要回归全部 4 个 Tab |
| **新增弹窗** | 业务模块 `dialog/` 建文件：参数类 + 内容组件 + `new DialogHolder<XxxParams>(wrapBuilder(XxxBuilder))` 单例（参考 `module_home/dialog/EpisodesSelectDialog`、`module_me/dialog/CancelAccountTipDialog`）；公共弹窗放 `lib_common/dialog` 并在 `Index.ets` 补导出 |
| **新增颜色** | 只在 `AppScope/resources/base/element/color.json` 追加，复用已有色值；业务侧 `$r('app.color.xxx')` |
| **新增图标 / 文案** | 单模块用的放该模块 `media` / `string.json`；两个以上模块用才放 `AppScope` |
| **新增工具类** | 核心链路要用 → `lib_core_model/utils`；只 UI 侧用 → `lib_common/utils`；只服务单个业务页 → 该模块 `utils/`。都要在对应 `Index.ets` 补一行导出 |
| **切环境 / 打某渠道包** | 不改代码：IDE 里把 product 切到 `dev` / `test` / `beta` / `online`，或命令行 `-p product=xxx`；域名由 `BuildProfile.BUILD_MODEL_CODE` 自动切（10.3）。真要新增渠道：① 根 `build-profile.json5` 的 `products` 加一项（带 `buildProfileFields`）→ ② 8 个模块的 `applyToProducts` 补上新渠道名 → ③ `WebConfig` 补 `MODEL_*` 常量与 `switch` 分支 → ④ 按需补分发脚本调用参数 |
| **新增模块** | 建 HSP + `module.json5`（`type: shared`，页面需配 `routerMap`）→ `Index.ets` 收口 → 在 `entry/oh-package.json5` 加 `file:` 依赖 → `ohpm install --all` → 根 `build-profile.json5` 的 `modules` 注册并把 5 个 product 写进 `applyToProducts` |

### 12.2 新建业务模块模板

1. 新建 `module_xxx` 目录，包含 `src/main/module.json5`、`src/main/ets`、`src/main/resources`、`oh-package.json5`、`build-profile.json5`、`hvigorfile.ts`、`Index.ets` 等
2. 在根目录 `build-profile.json5` 的 `modules` 中注册模块及其 `targets` / `applyToProducts`（5 个 product 必须列全）
3. 在 `entry/oh-package.json5` 的 `dependencies` 中添加 `"module_xxx": "file:../module_xxx"`，执行 `ohpm install --all`
4. 模块 `module.json5` 必须声明 `"routerMap": "$profile:router_map"`，`resources/base/profile/router_map.json` 初始为 `{ "routerMap": [] }`
5. 推荐目录结构：

```
module_xxx/
└── src/main/
    ├── ets/
    │   ├── pages/        # 路由页（@Builder XxxPageBuilder + @Component struct XxxPage）
    │   ├── widget/       # 页面内复用组件（含 XxxTabContent / XxxTabView）
    │   ├── dialog/       # 业务弹窗
    │   ├── model/        # 模块内状态与数据模型
    │   └── utils/        # 模块内工具
    ├── resources/
    │   └── base/
    │       ├── element/  # 模块字符串等资源
    │       ├── media/    # 模块切图
    │       └── profile/  # router_map.json
    └── module.json5
```

### 12.3 常见故障对照

| 现象 | 原因 |
| --- | --- |
| 跳转后页面空白 | HSP 的 `module.json5` 漏配 `routerMap`，或路由表多处名称不一致，或调用了尚未落地的历史路由契约（如 `LoginPage`、`SmsVerifyPage`） |
| 控件颜色透明 / 没生效 | `$r()` 资源名写错（不参与编译校验），或用了跨包 `[包名]` 写法 |
| 键盘弹出但输不进字 | 输入法绑定挂在子组件的 `onVisibleAreaChange` 上，改由页面 `onShown` 驱动 |
| 编译报 `Cannot find module 'lib_xxx/...'` | 未执行 `ohpm install --all` |
| 位置权限不弹窗 | `LOCATION` 没和 `APPROXIMATELY_LOCATION` 一起申请 |
| 改完资源 / 公共包无变化 | 增量缓存，先 `clean` 再编；HSP 单独 `assembleHsp` |

---

## 十三、目录速查

```
entry/src/main/ets/                      # 7 个文件
├── entryability/                        # EntryAbility（只做转调）
├── entrybackupability/                  # EntryBackupAbility（备份恢复）
├── model/                               # HomeTabs（NEW_TABS）、SplashInfo
└── pages/                               # NavigationHost(@Entry)、SplashPage、MainPage

lib_http/src/main/ets/                   # 19 个文件，零业务依赖
├── HttpClient.ets / HttpConfig.ets      # 请求入口 / 全局配置 + HttpProvider 契约
├── SessionManager.ets                   # 401 / 409 会话失效入口
├── core/                                # Request、HttpCore、HttpResponseParser、ContentType、Upload*
├── interceptor/                         # BasicParamsInterceptor、LogInterceptor
├── datasource/                          # AbsDS（dispatch 分流基类）
├── model/                               # BaseRes、ApiError
└── utils/                               # JsonUtils、HttpLogger、Calc

lib_core_model/src/main/ets/             # 115 个文件
├── router/    (5)                       # RouterModule、RouterPath、RouteContracts、Route、RouteParams
├── api/       (12)                      # Account / Auth / Captcha / Drama / DramaHtml / Home / Html / OldSys / Order / Splash / Theater / User
├── model/                               # bean/（47 个实体与枚举）、request/（9 个请求体，含 BaseReq）
├── module/    (2)                       # HttpProviderImpl、AppModule（登录态 + 启动环境单一数据源）
├── datasource/(9)                       # Account / Auth / Captcha / DramaHome / OldSys / Order / Splash / Theater / User DS
├── service/   (10)                      # ApiClient + 9 个 XxxService
├── utils/     (7)                       # Constants / Logger / WebConfig / PreferenceUtil / DeviceUtil / Md5Util / AESCipherUtil
└── vm/        (14)                      # Account / Auth / Captcha / DramaHome / DramaLocal / Home / OldHome / OldProduct / OldSys / Order / SearchKeyword / Splash / Theater / User VM

lib_common/src/main/ets/                 # 50 个文件
├── dialog/    (6)                       # 通用动态弹窗单例
├── module/    (2)                       # AppInitModule、TimeModule
├── pages/     (2)                       # WebPage、PosterPage
├── utils/    (22)                       # 上下文 / 跳转 / 尺寸 / 吐司 / 权限 / 定位 / 图片 / 日期 / 电话 等（含 PictureSelectUtil.ts）
└── widget/    (18)                      # ToolBar、tab/（BottomTabHost、TabSpec）、refresh/（15 个）

module_home/src/main/ets/  (14)          # pages/（PlayPage、SearchPage）、widget/（6）、dialog/（3）、model/（2）、utils/（1）
module_theater/src/main/ets/ (8)         # widget/（6：热榜 / 找剧 / Tab 内容）、utils/（2：TheaterFoundState、TheaterUiUtil）
module_welfare/src/main/ets/ (7)         # widget/（7：新人 / 每日看剧 / 日常任务 / 红包 / 分区标题 / Tab 内容 / 任务行）
module_me/src/main/ets/    (12)          # pages/（5）、widget/（3）、dialog/（3）、utils/（1：MeUiUtil）
```

---

## 十四、关键决策速查

| 决策 | 原因 | 曾经的替代方案 |
| --- | --- | --- |
| 单 `@Entry` + Navigation 路由表 | 统一栈管理、页面可跨模块注册、参数类型可编译期校验 | 废弃的 `@ohos.router`（已全面禁用） |
| 业务模块互不依赖，公共能力下沉 | 避免循环依赖与包体积重复 | 模块间直接 import 页面实现 |
| 颜色进 AppScope | 所有模块都能 `$r('app.color.xxx')`，无跨包语法 | 集中到 `lib_common` + `$r('[lib_common].color.x')`（无编译校验、易静默失效）；模块各自持色表（改一次要全局搜） |
| 错误载体单一 `ApiError` | Promise 失败只一种形态，页面处理统一 | 各层自定义错误类型 |
| Service 由 `ApiClient` 字段持有 | ArkTS 无反射 / 构造签名，无法按类取实例 | `getService(Class)`（编译直接报 `arkts-no-ctor-signatures-funcs`） |
| 页面副作用走 `onShown` / `onHidden` | 转场期间子组件 `onVisibleAreaChange` 抓不到 `ratio=1` | 子组件自行监听可见性（键盘绑定整段漏掉） |
| Tab 判定用 `TabIds` 而非下标 | Tab 数量或顺序调整时下标含义会错位 | `bottomTabIndex === 2`（历史上误判过） |
| 环境由 product 注入，不手改常量 | 切环境零改码，四个渠道并存，域名三组随 code 同切 | 手改 `WebConfig.BUILD_MODEL`（易漏改、易把错环境提交上去）；用渠道名替掉默认构建类型（hvigor 必须保留 `default`，否则 00303040） |
| 弹窗用 `DialogHolder` 动态弹窗单例 | 挂载、层级、释放统一，支持按 `ownerNavId` 嵌入页面层级 | 页面各自声明 `CustomDialogController` 字段 |

---

## 十五、AICoder 技能说明

AI 编码助手（AICoder）的技能（Skill）是一份**可执行的工程规范**：写清了某个高频任务「按什么顺序改哪些文件、命名怎么取、怎么验证」。用它比口头约束更稳——同一件事每次落地都长一个样，也不容易漏掉 `ApiClient` 注册、`Index.ets` 导出这类只在运行时才暴露的漏改。

### 15.1 存放与加载

```
docs/AICoder/
├── agents/
│   └── code-reviewer.md            # 只读代码审查 Subagent
├── commands/
│   └── harmony-feature.md          # 功能交付流水线斜杠命令
└── skill/
    ├── harmony-api-ds/             # 接口对接：接口文档 → 网络请求链路
    │   ├── SKILL.md                # 主文件：触发条件 + 工作流程 + 检查清单
    │   ├── README.md               # 人读版：能力范围与用法
    │   └── references/
    │       └── code-templates.md   # 按需加载的代码模板
    └── figma-harmony-ui/           # 设计稿落地：Figma → ArkTS 页面
        ├── SKILL.md
        ├── README.md
        └── references/
            ├── design-to-arkui-mapping.md
            ├── figma-fetch.md
            ├── lpx-color-font.md
            ├── page-templates.md
            └── resource-naming.md
```

目录名 = `SKILL.md` 里的 `name`，一个技能一个目录，互不引用。

- 仓库里这份是**规范来源**，纳入版本管理，改规范就改这里，走正常评审。
- 在 IDE 里生效：把技能目录复制到本机技能目录（`%USERPROFILE%\.qoder-cn\skills\`），重启后技能列表里即可看到。
- 技能正文只写「怎么做」，不写项目历史背景；过时的规则直接改，不留新旧两套。
- **注意**：`docs/AICoder/` 下的技能、命令与审查 Agent 源文件沿用了工程模板文案，其中的「适用范围」、示例路径与模块数量仍指向模板工程（原为 9 个 HSP、375 宽设计稿等）。在本项目落地时，模块划分（8 个模块）、路由表、目录与构建配置**以本 README 为准**；后续同步修订这些源文件。

### 15.2 harmony-api-ds（接口对接）

**解决什么**：拿到 Knife4j / Swagger 文档，把 `Page → VM → DS → Service → ApiClient → HttpClient` 整条链路按本工程规范一次性生成，而不是每次凭记忆写。

触发方式（不敲斜杠命令，直接说需求即可命中）：

```
接口文档地址 https://<host>/doc.html#/<分组>/<接口>
根据接口文档生成网络请求代码
```

它做的事，按顺序：

| 步骤 | 动作 | 关键点 |
| --- | --- | --- |
| 1 | 取契约 | `doc.html` 是 SPA 抓不到字段，改用 OpenAPI JSON：`GET /v3/api-docs/swagger-config` 找分组 → `GET /{服务}/{front\|admin}/v3/api-docs?group=default` 取 JSON → 在 `paths` 找接口、`components.schemas` 递归展开 `$ref` |
| 2 | 定命名 | 模块名取文档 tag，动作取 `operationId` / `summary`；已有业务域就**追加方法**，不新建四件套 |
| 3 | 生成代码 | `{模块}Api` → `{动作}Req` → `{模块}Data` / `{名}Info` → `{模块}Service` → `ApiClient` 注册 → `{模块}DS` → `{模块}VM` → `Index.ets` 导出 |
| 4 | 编译校验 | `lib_core_model` 跑一次 `assembleHsp`（命令见 10.4） |

生成时强制遵守本工程的既有约定，不需要再交代：

- 路径常量去前导 `/`，保留 `user/front/...` 全路径；`ydj-token-front` 等请求头**不写进代码**，由 `BasicParamsInterceptor` 注入。
- 统一返回壳 `ResultXxx` / `ResultVoid` **不建类**，直接用 `BaseRes<T>`，无 data 时泛型写 `void`（禁止 `Object` / `any`）。
- 字段一律可选 `?:` + 中文行尾注释；数组用原生 `T[]`，不用 `@kit.ArkTS` 的 `List`；嵌套对象、数组子项各建一个类。
- Service 只 import `lib_http` 与模型；DS 每个方法只有一行 `dispatch`；VM 不出现 `HttpClient` / `Request` / `Service`，请求体组装与成功后的落地（如 `AppModule.resetLoginData()`）收在 VM。
- 文件头保留 `Copyright (C) 2026-2035, by Victor` 模板，import 顺序「三方 SDK → 工程内包 → 模块内相对路径」。

一个已落地的完整例子（注销账号，`POST /user/front/user/cancelAccount`）：

| 角色 | 文件 |
| --- | --- |
| 路径常量 | `lib_core_model/api/AccountApi.ets` |
| 请求实体 | `lib_core_model/model/request/CancelAccountReq.ets`（`mobile` / `smsCode`） |
| 接口声明 | `lib_core_model/service/AccountService.ets` |
| 数据源 | `lib_core_model/datasource/AccountDS.ets` |
| 业务编排 | `lib_core_model/vm/AccountVM.ets`（`cancelAccountAndResetLogin`） |
| 注册与出口 | `service/ApiClient.ets` 的 `account()`、`lib_core_model/Index.ets` 五条导出 |

两个实测踩过的坑：

- **PowerShell 5.1 取文档会乱码**：`Invoke-RestMethod` 按 ISO-8859-1 解码响应体，中文全变乱码。用 `System.Net.Http.HttpClient.GetByteArrayAsync` 拿字节后按 UTF-8 解码再 `ConvertFrom-Json`。
- **别对着 `doc.html` 猜字段**：拿不到 OpenAPI JSON 时向对方要截图或 JSON，猜出来的字段名编译不报错、联调才炸。

### 15.3 figma-harmony-ui（设计稿落地）

**解决什么**：拿到 Figma / MasterGo / 即时设计 / 蓝湖的设计稿或截图，把页面落成本工程能直接编译的 ArkTS 代码——尺寸走 lpx、颜色走 `app.color`、能用 `lib_common` 的不自己写、新页面补齐路由注册。

触发方式（同样不敲命令，说需求 + 贴链接即可）：

```
https://www.figma.com/design/<fileKey>/...?node-id=<node> 按这个设计稿出设置页
把这份设计稿换算成 lpx 生成 ArkTS 页面，挂到 module_me
```

它做的事，按顺序：

| 步骤 | 动作 | 关键点 |
| --- | --- | --- |
| 1 | 取设计数据 | URL 拆 `fileKey` 与 `nodeId`（`node-id=5-1045` → `5:1045`）；节点上的 `layout=layout_bcce4a00`、`template=EL-xxx` 是**引用**，必须回 `GLOBAL_VARS` / `ELEMENTS` 查，否则内边距整段丢失 |
| 2 | 判定基准宽 | 看根 Frame 宽：750 → ×1；375 → ×2；390 / 393 → ×`750 / 宽`。本工程 lpx 标尺按 750 基准，设计稿若为 375 宽则所有值 ×2 取整 |
| 3 | 定落点 | 有路由的页面进业务模块 `pages/`；页面内可复用块进模块 `widget/`；≥2 个模块才用 → `lib_common/widget/` 并补导出；颜色只进 `AppScope`；图片由使用模块自己从设计稿导 3 倍图到各模块 `media/`，返回键不落地（`ToolBar` 内置） |
| 4 | 生成代码 | 页面照 `lib_common/pages/WebPage.ets` 写：同文件 `@Builder XxxPageBuilder(name, param)` + `export struct XxxPage` + `NavDestination` + `.hideTitleBar(true)`；尺寸 `$r('app.string.lpx_N')`、字号 `lpx2fp(N)`、颜色 `$r('app.color.color_XXXXXX')`；标题栏用 `ToolBar`，分页列表用 `LMList` + `RefreshConfig`，弹窗用 `DialogHolder` |
| 5 | 注册路由（六步） | 页面内建 `XxxPageBuilder` → 模块 `router_map.json` 加条目（`name` / `pageSourceFile` / `buildFunction` / `data.description`）→ `RouterPath` 加常量 → `RouteContracts` 加 `new Route<T>(...)` → `RouteParams` 加参数类（有参）→ `NavigationUtils` 加 `goXxx()` 入口；多处 name 与 Builder 必须一致，漏改只在运行时白屏 |
| 6 | 编译校验 | 单模块 `assembleHsp`（命令见 10.4）；改的是 `entry` 用 `assembleHap` |

生成时强制遵守的约定：

- 设计稿里的**状态栏、Home Indicator 不落地**（系统绘制），标题栏一律用 `ToolBar`（已含 118lpx 高与 80lpx 顶部避让），不按设计稿 48px 重画。
- **同一行内容不拆容器**：多段文本用 `Text` + `Span`（逐 Span 给字号颜色），小图标 + 一行文字用 `Text` + `ImageSpan`（`.verticalAlign(ImageSpanAlignment.CENTER)`，间距用前导空格），不要 `Row` 拼 `Text` / `Image`；只包一个子节点的容器直接删。上下两行、左右两端分布、需 `layoutWeight` 或独立热区、图标 + 多行文字列这几类才保留容器。
- **一层容器能完成的不要嵌套多层**：同方向嵌套、「间距 Frame」、只为背景 / 圆角 / padding 的包裹层一律合成一层（`space` + `padding` + 背景圆角挂同一节点）；每层要能说出承担的职责，页面骨架 4 层、单 widget ≤ 3 层。
- 禁止硬编码尺寸 / 字号 / 颜色；同色值已在 `AppScope/color.json` 里就复用，命名写 `color_F9F9FB` 而不是 `color_page_bg`。
- 禁用 `$r('[lib_common].color.x')` 这类跨包写法——资源名不参与编译校验，写错静默失效。
- 底部 Tab 用 `BottomTabHost` + `TabSpec`，Tab 判定用 `TabIds` 不用下标；`@ohos.router` 已废弃，跳转走 `RouterModule` + `RouteContracts`。
- 页面跳转一律 `NavigationUtils.goXxx()`（内部组装参数并走 `jump`），页面里不出现 `RouterModule.get().push`。
- **图片处理**：返回按钮用 `lib_common` 公共的（`ToolBar` 已内置 `ic_back_black` + `NavigationUtils.back()`，页面不画、不导、不复制）；其他图标 / 插图由**各自模块自行从设计稿导出**到该模块 `media/`，**一律 3 倍图**；**禁止旋转 / 翻转 / 调色复用**一张图充当另一图标；`AppScope/media` 只放应用级图标与启动素材。
- 子组件不自己监听 `onVisibleAreaChange` 做键盘 / 生命周期副作用，由页面 `onShown` 驱动 `@Prop` + `@Watch`。
- **文本不写 `lineHeight`**：`Text` / `TextInput` / `TextArea` 一律用上下 `padding` 表达行高，换算 `(设计行高 - 字号) / 2`（375 稿先 ×2 再取整，如 14/22 → `lpx_8`）；写死行盒在换字体 / 大字号下会裁切。

换算示例（以 375 宽设计稿为例）：

| 设计值（375 稿） | 落地写法 |
| --- | --- |
| 页面左右留白 12px | `$r('app.string.lpx_24')` |
| 分组间距 8px | `$r('app.string.lpx_16')` |
| Cell 圆角 9px | `$r('app.string.lpx_18')` |
| 卡片内边距 16px | `$r('app.string.lpx_32')` |
| 正文 14px | `lpx2fp(28)` |
| 标题行高 22px、副标题 20px | 上下 `padding` 各 `lpx_8`（不写 `lineHeight`） |
| 背景 `#F9F9FB` | `$r('app.color.color_F9F9FB')` |

三个实测踩过的坑：

- **切图落不到工程里**：设计工具导出的图片只能落到工具缓存目录，必须手动复制进模块 `media/` 并改成 `ic_` / `img_` 命名后再引用；工程统一 PNG，一律 3 倍图，文件名不写 `@3x`。
- **示例文案不能写死**：设计稿里 `componentProperties` 填的「12.5M」这类是占位，要做成 `@Prop` 由调用方传，写死等于埋 bug。
- **拿不到数据不许猜**：链接失效、无权限、只给截图时，把「图里量不出来的值」列清单向用户确认，猜出来的间距编译不报错、真机才看出来。

### 15.4 两个技能的分工

两个技能各管一半，边界是 VM 的方法签名：

| 维度 | harmony-api-ds | figma-harmony-ui |
| --- | --- | --- |
| 输入 | 接口文档（Knife4j / Swagger） | 设计稿（Figma 链接 / 截图） |
| 落点 | `lib_core_model`（api / model / service / datasource / vm） | 业务模块（`pages` / `widget` / `dialog`）+ 模块资源 + 路由注册 |
| 产出 | 请求与响应实体、Service、DS、VM | 页面、子组件、样式换算、路由注册 |
| 交接点 | VM 方法签名（如 `cancelAccountAndResetLogin`） | 页面 `@State` 绑 VM 返回的数据、调 VM 方法 |
| 各自不做 | 不碰 UI | 不写 `HttpClient` / `Request` / `Service` |

一句话：**先出数据（15.2），再出界面（15.3），页面只认 VM**。同一个需求两件事都要做时按这个顺序；设计稿阶段不要顺手编请求代码，反过来写接口时也不要去改页面布局。

### 15.5 Subagent（code-reviewer）

与 Skill 互补：Skill 是当前对话里的可复用规范，Subagent 是带独立上下文与受限工具权限的子智能体，适合「独立审查 / 检索 / 验证并只返回结论」的任务。

- 仓库源文件在 `docs/AICoder/agents/<name>.md`（纳入版本管理，不预置生效目录副本）；安装时复制到项目级 `.qoder/agents/`（同名优先，可随仓库共享）或用户级 `~/.qoder-cn/agents/`；文件为 YAML frontmatter + 系统提示词正文。
- 本工程已提供 `code-reviewer`（`docs/AICoder/agents/code-reviewer.md`）：只读权限 `Read, Grep, Glob, Bash`，按本 README 与两个 Skill 的检查清单审查本次改动，输出「概览 → 问题表 → 最小修复方案 → 待确认项」，不改文件。安装后触发：`/code-reviewer`、`用 code-reviewer 审查本次改动`。
- 配置字段（frontmatter 之后正文即系统提示词）：

  | 字段 | 必填 | 含义 |
  | --- | --- | --- |
  | `name` | 是 | 唯一标识，小写字母与连字符，与文件名一致，也是 `/name` 触发名 |
  | `description` | 是 | 能力与触发场景简述，模型据此决定何时委派 |
  | `tools` | 否 | 允许的工具列表，逗号分隔；**不写不是只读**，会继承全部工具池，需限制必须显式列 |
  | `disallowedTools` | 否 | 在继承工具池的基础上排除个别工具 |
  | `model` | 否 | 指定模型，不写则跟随当前对话 |
  | `skills` | 否 | 挂载的技能名列表 |
  | `mcpServers` | 否 | 挂载的 MCP 服务名列表 |

  可用工具：`Read` / `Write` / `SearchReplace`（部分版本作 `Edit`） / `Grep` / `Glob` / `Bash` / `WebFetch` / `WebSearch`；按最小权限授予，只读审查类只给 `Read, Grep, Glob, Bash`。
- 新增 Subagent 按同样方式放 `docs/AICoder/agents/<name>.md`，在本节补一行说明定位、权限与触发方式即可，不再另建说明文档。

### 15.6 Commands（harmony-feature）

Command 是把 Skill 串成固定顺序流水线的斜杠指令。与 Skill 的区别：Skill 靠自然语言命中，适合「只做一件事」；Command 由 `/名字` 显式触发，适合「UI → 接口 → 上屏 → 审查」这种有先后依赖、不可乱序的完整功能交付。

- 仓库源文件在 `docs/AICoder/commands/<name>.md`（纳入版本管理，不预置生效目录副本）：YAML frontmatter 只有 `description`，正文即流水线说明。
- 在 IDE 里生效：复制到项目级 `.qoder/commands/`（同名优先，可随仓库共享）或用户级 `~/.qoder-cn/commands/`，文件名去掉 `.md` 即触发名（`harmony-feature.md` → `/harmony-feature`）。改命令先改仓库源，再同步到生效目录。
- 本工程已提供 `harmony-feature`（`docs/AICoder/commands/harmony-feature.md`）：按「UI 先行 → 接口链路 → 数据上屏 → 代码审查」四阶段交付一个完整功能。

触发方式（参数顺序任意，按内容识别；缺的会一次问齐）：

```text
/harmony-feature 登录页 https://www.figma.com/design/xxx https://api.xx.com/doc.html#/login -y
/harmony-feature https://www.figma.com/design/xxx 登录页
/harmony-feature          # 什么都不带，问齐后直接跑
```

- 设计稿链接（`figma.com` / `mastergo.com` / `js.design` / `lanhuapp.com`）→ 阶段一走 `figma-harmony-ui`；接口文档链接（含 `swagger` / `doc.html` / `knife4j`）→ 阶段二走 `harmony-api-ds`；其余第一段文本为功能名。
- `-y`：一次性跑完不设中途确认点，但每阶段仍输出门禁摘要。

| 阶段 | 依据 | 做什么 | 交付与确认 |
| --- | --- | --- | --- |
| 一、UI | figma-harmony-ui | 设计稿 → `pages/XxxPage.ets` + `widget/` + 颜色/文案 + 路由注册；此阶段不写网络代码 | 文件清单 + 自检结果 + 已知偏差；未带 `-y` 停下确认 |
| 二、接口链路 | harmony-api-ds | 接口文档 → api / model / service / datasource / vm，并在 `ApiClient` 注册、`Index.ets` 导出；此阶段不做 UI 绑定 | 文件清单 + 字段映射表 + 假设；未带 `-y` 停下确认 |
| 三、数据上屏 | 两个 Skill 的约定 | DS → VM → 页面；实现加载中 / 有数据 / 空 / 失败四态；分页列表用 `LMList` + `RefreshConfig`，非分页用 `SwipeRefreshLayout` 或原生 `List` + `ForEach`（必须给 key） | 数据流说明 + 改动文件清单 |
| 四、审查 | 两个 Skill 的检查清单 | 按一、二阶段规范审查本次全部改动，另加正确性 / 性能 / 兼容性 | 概览 → 问题表 → 最小修复方案；只审不改，确认后再按 P0 / P1 / P2 修 |

前置准备会读两个 Skill 及 references、扫描现有实现形成「本项目约定」，与 Skill 默认值冲突时以项目现有约定为准；硬性约束（UI 未定稿不写绑定、不硬编码、不跨包引颜色、HSP 配 `routerMap`、路由 name 多处一致等）写在命令正文，改命令时一并维护。

两点注意：

- 只做单件事时别走流水线——纯设计稿落地直接贴 Figma 链接（命中 `figma-harmony-ui`），纯接口对接直接贴文档链接（命中 `harmony-api-ds`），两者都要才用 `/harmony-feature`。
- 新增 Command 按同样方式放 `docs/AICoder/commands/<name>.md`，在本节补一行说明定位与触发方式即可，不再另建说明文档。

### 15.7 后续新增技能与注意事项

按 15.1 的目录结构在 `docs/AICoder/skill/` 下新建目录，然后在本章按 15.2 / 15.3 的写法补一小节（适用场景 → 触发示例 → 它按什么顺序改 → 强制约定 → 落地示例 → 踩过的坑 → 与其他技能的分工）。不要另开一份「技能清单」文档，入口统一在 README。

另需注意：本章引用的技能、命令、Agent 源文件目前文案仍沿用工程模板（见 15.1 末尾提示）。新增或修订技能时，同步把「适用范围」、示例路径、模块划分等描述更新为 Settle 工程的实际情况（8 个模块、11 条已注册路由、5 个 product）。

---

## 十六、相关文档索引

| 文档 / 文件 | 路径 | 说明 |
|------|------|------|
| 项目 README | `README.md` | 项目根目录说明文档 |
| 产品与模块配置 | `build-profile.json5` | 产品、SDK 版本、模块与签名引用配置 |
| 工程依赖 | `oh-package.json5` / 各模块 `oh-package.json5` | 模块间依赖声明 |
| 构建配置 | `hvigor/hvigor-config.json5` | hvigor 模型版本与构建执行参数 |
| 应用配置 | `AppScope/app.json5` | 包名、版本、应用名与图标配置 |
| 应用资源 | `AppScope/resources/base/element/color.json`、`design_750_750_lpx.json` | 全局颜色表与 lpx 标尺 |
| 签名配置 | `.sign/sign-config.json5` | 调试 / 发布签名材料 |
| 入口能力 | `entry/src/main/ets/entryability/EntryAbility.ets` | 应用生命周期与窗口初始化入口 |
| 启动初始化 | `lib_common/src/main/ets/module/AppInitModule.ets` | 上下文注入、应用装配、窗口配置统一入口 |
| 根容器页 | `entry/src/main/ets/pages/NavigationHost.ets` | 唯一 `@Entry`，托管全局 `NavPathStack` |
| 底部 Tab 配置 | `entry/src/main/ets/model/HomeTabs.ets` | 四个底部 Tab 的 `TabSpec` 配置 |
| 路由常量表 | `lib_core_model/src/main/ets/router/RouterPath.ets` | 全部具名路由常量 |
| 路由契约 | `lib_core_model/src/main/ets/router/RouteContracts.ets` | 各页面路由契约对象 |
| 路由参数 | `lib_core_model/src/main/ets/router/RouteParams.ets` | 各路由参数模型 |
| 页面跳转 | `lib_common/src/main/ets/utils/NavigationUtils.ets` | 统一页面跳转入口 |
| 域名配置 | `lib_core_model/src/main/ets/utils/WebConfig.ets` | 四套环境的域名与构建渠道映射 |
| 公共组件出口 | `lib_common/Index.ets` | 基础库对外导出清单 |
| 数据层出口 | `lib_core_model/Index.ets` | 网络、路由、模型、VM 对外导出清单 |
| 网络层出口 | `lib_http/Index.ets` | 传输层对外导出清单 |
| AI 技能 | `docs/AICoder/skill/` | `harmony-api-ds`、`figma-harmony-ui` |
| AI 流水线命令 | `docs/AICoder/commands/harmony-feature.md` | 功能交付斜杠命令 |
| AI 审查 Agent | `docs/AICoder/agents/code-reviewer.md` | 只读代码审查 Subagent |
| 应用截图 | `docs/images/` | README 展示截图 `st_1.png` ~ `st_9.png` |
| 应用图标源图 | `docs/app_icon_1024.png`、`docs/app_icon_512.png`、`docs/foreground.png`、`docs/startIcon.png` | 图标与启动页素材 |
| 分发脚本 | `docs/upToFir.py` | 上传安装包到 fir.im 测试分发平台 |
| 分发脚本 | `docs/upToPgyer.py` | 上传安装包到蒲公英测试分发平台 |
