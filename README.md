# 暮屿（Settle）项目文档

> [!WARNING]
> **本项目仅供学习与技术交流使用，严禁任何形式的商业用途。**
>
> - 项目中涉及的网络接口均来自 **开眼视频（Eyepetizer）** 的公开测试接口（`baobab.kaiyanapp.com`），接口地址、音视频内容及相关数据版权均归开眼视频及其权利人所有。
> - 本项目不存储、不生产、不分发任何音视频内容，所有内容均通过上述接口实时获取，仅用于验证 HarmonyOS 客户端技术方案的学习演示。
> - 请勿将本项目用于商业运营、内容分发、应用市场上架等盈利或违规场景，由此产生的一切法律与经济责任由使用者自行承担。

## 目录

- [免责声明](#免责声明)
- [一、项目概述](#一项目概述)
  - [应用截图](#应用截图)
  - [技术栈](#技术栈)
- [二、项目架构](#二项目架构)
  - [架构图](#架构图)
  - [架构分层说明](#架构分层说明)
- [三、编译环境准备](#三编译环境准备)
  - [3.1 基础环境](#31-基础环境)
  - [3.2 编译并运行](#32-编译并运行)
- [四、模块说明](#四模块说明)
  - [4.1 应用壳](#41-应用壳)
  - [4.2 基础库](#42-基础库)
  - [4.3 业务模块](#43-业务模块)
- [五、构建与分发](#五构建与分发)
  - [5.1 产品与构建配置](#51-产品与构建配置)
  - [5.2 命令行构建](#52-命令行构建)
  - [5.3 编译产物目录](#53-编译产物目录)
  - [5.4 签名配置](#54-签名配置)
  - [5.5 分发脚本与辅助文件](#55-分发脚本与辅助文件)
- [六、开发指南](#六开发指南)
  - [6.1 模块化组织](#61-模块化组织)
  - [6.2 新建业务模块模板](#62-新建业务模块模板)
  - [6.3 UI 开发规范](#63-ui-开发规范)
  - [6.4 网络请求使用流程](#64-网络请求使用流程)
  - [6.5 路由使用](#65-路由使用)
  - [6.6 状态管理与页面壳](#66-状态管理与页面壳)
- [七、构建性能与代码质量](#七构建性能与代码质量)
- [八、相关文档索引](#八相关文档索引)

---

## 免责声明

- **使用范围**：本项目为个人学习 HarmonyOS 组件化架构、ArkTS / ArkUI 与视频播放方案的练手 Demo，仅限学习、研究与技术交流，**禁止任何形式的商业使用**。
- **接口归属**：项目中的网络接口源于 **开眼视频（Eyepetizer）** 公开测试接口，接口及内容版权归原平台所有，本项目仅作为接口调用示例，无任何商业合作或官方关联。
- **数据责任**：项目不存储、不缓存、不分发接口返回的音视频与数据，若接口失效、变更或被关闭，项目不再保证功能可用。
- **使用风险**：使用者应自行确认使用行为符合当地法律法规与接口提供方的服务条款，因使用本项目（尤其是商业使用）引发的一切后果由使用者自行承担，作者不承担任何连带责任。

> 若上述内容与您的权益存在冲突，请联系作者，本项目将立即删除相关代码或内容。

---

## 一、项目概述

> **暮屿 Settle** · 每一幕都是心屿

**暮屿** 是一款 HarmonyOS 短剧应用，**每一幕都是心屿**。产品围绕剧集浏览、视频播放与个人中心等核心场景展开，以「幕」为内容单元、「屿」为情感落点，为观众提供沉浸式的追剧体验。

项目采用 **单 HAP + 多 HSP 模块化 + Navigation 路由表** 的架构，使用 **ArkTS** 作为主要开发语言，通过 **ArkUI 声明式 UI** 构建页面，依赖版本由 **oh-package.json5** 统一管理，构建逻辑由 **hvigor** 与根目录 `build-profile.json5` 统一配置，兼顾多模块协作效率与独立编译能力。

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

---

## 二、项目架构

### 架构图

```
┌──────────────────────────────────────────────┐
│             应用层 (entry · HAP)              │
│         EntryAbility + NavigationHost         │
│       SplashPage → MainPage（底部 Tab）        │
├──────────────────────┬───────────────────────┤
│      业务层 (HSP)     │                       │
│  module_home (首页)   │                       │
│  module_theater(剧场) │                       │
│  module_welfare(福利) │                       │
│  module_me   (我的)   │                       │
├──────────────────────┴───────────────────────┤
│              基础层 (HSP)                     │
│  lib_common                                   │
│  (ToolBar / LMList / BottomTabHost / Dialog   │
│   / NavigationUtils / WindowUtil ...)         │
├──────────────────────────────────────────────┤
│              数据层 (HSP)                     │
│  lib_core_model                               │
│  (api / service / datasource / vm / model /  │
│   router / module / utils)                    │
├──────────────────────────────────────────────┤
│            网络层 (HSP)                        │
│  lib_http                                     │
│  (HttpClient / HttpCore / AbsDS / Session /  │
│   HttpResponseParser / interceptor)          │
├──────────────────────────────────────────────┤
│            共享配置层                          │
│  build-profile.json5 / oh-package.json5      │
│  hvigor / AppScope / .sign                   │
└──────────────────────────────────────────────┘
```

### 架构分层说明

项目采用组件化分层架构，从下至上分为以下层次：

| 层次 | 模块 | 说明 |
|------|------|------|
| **共享配置层** | `build-profile.json5`、`oh-package.json5`、`hvigor/` | 产品配置、模块注册、签名配置、依赖版本与构建参数统一管理 |
| **网络层** | `lib_http` | 零业务依赖的传输层，唯一创建 Request 的地方，负责请求发送、响应解析、会话失效处理 |
| **数据层** | `lib_core_model` | 核心数据层，包含 API 路径、Service、DataSource、ViewModel、请求 / 响应实体、路由表、本地记录与用户态管理 |
| **基础层** | `lib_common` | 公共能力库，包含通用组件（ToolBar、LMList、SwipeRefreshLayout、BottomTabHost）、弹窗体系（DialogHolder）、工具类（NavigationUtils、WindowUtil、DialogHolder、DesignShow）等 |
| **业务层** | `module_home` / `module_theater` / `module_welfare` / `module_me` | 各业务功能模块（HSP），各自独立导出 `Index.ets` |
| **应用层** | `entry` | 应用壳工程（HAP），包含 `EntryAbility`、唯一 `@Entry` 容器 `NavigationHost`、启动页、主框架页与 Tab 配置 |

---

## 三、编译环境准备

### 3.1 基础环境

1. 确保已安装 **DevEco Studio 26.0.1.290**（或兼容版本）及 **HarmonyOS SDK**
2. 配置根目录 `local.properties` 中的 SDK 路径
3. 确保网络可访问华为镜像仓库及接口域名 `baobab.kaiyanapp.com`
4. 在 DevEco Studio 中配置自动签名，或使用工程内 `.sign/sign-config.json5` 的签名配置

### 3.2 编译并运行

1. 使用 DevEco Studio 打开项目根目录
2. 等待 hvigor 同步完成
3. 选择目标设备（模拟器或真机）
4. 选择产品（`default` / `dev` / `test` / `beta` / `online`）
5. 点击 Run 运行

或通过命令行编译：

```powershell
# 设置 SDK 路径（按本机实际安装目录调整）
$env:DEVECO_SDK_HOME = "D:\soft\DevEcoStudio\sdk"

# 编译应用壳 HAP
& "D:\soft\DevEcoStudio\tools\node\node.exe" "D:\soft\DevEcoStudio\tools\hvigor\bin\hvigorw.js" `
  --mode module -p module=entry@default -p product=default assembleHap

# 单模块编译 HSP（以 module_home 为例）
& "D:\soft\DevEcoStudio\tools\node\node.exe" "D:\soft\DevEcoStudio\tools\hvigor\bin\hvigorw.js" `
  --mode module -p module=module_home@default -p product=default assembleHsp
```

---

## 四、模块说明

### 4.1 应用壳

| 模块 | 说明 |
|------|------|
| **entry** | 应用壳工程（HAP），`EntryAbility` 负责初始化（AppInitModule）与窗口加载；`pages/NavigationHost` 为全应用唯一 `@Entry`，只托管全局 `NavPathStack`；`SplashPage` 启动页、`MainPage` 主框架页；`model/HomeTabs.ets` 配置底部 TabSpec |

### 4.2 基础库

| 模块 | 说明 |
|------|------|
| **lib_http** | 网络传输层：`HttpClient`（get / post / oldForm / upload）、`HttpCore`、`HttpResponseParser`、`AbsDS`、`SessionManager`、基础参数与日志拦截器、`BaseRes`、`ApiError`、`JsonUtils` |
| **lib_core_model** | 核心数据层：API 路径常量（DramaApi / TheaterApi / HomeApi / SplashApi / UserApi / AccountApi 等）、Service 与 `ApiClient`、DataSource、ViewModel（含 `DramaLocalVM`）、本地短剧记录、路由表（`RouterPath` / `RouteContracts` / `RouteParams` / `RouterModule`）、`AppModule`、`HttpProviderImpl` |
| **lib_common** | 公共基础库：通用组件（`ToolBar`、`LMList`、`SwipeRefreshLayout`、`BottomTabHost`）、弹窗体系（`DialogHolder`、LoadingDialog、CommonTipDialog 等）、工具类（`NavigationUtils`、`WindowUtil`、`ToastUtils`、`AppContext`、`DesignShow` 等）、根容器页（WebPage / PosterPage）、应用初始化模块（`AppInitModule`、`TimeModule`） |

### 4.3 业务模块

| 模块 | 说明 |
|------|------|
| **module_home** | 首页模块：顶部「剧单 / 推荐」Tabs；剧单分类列表；推荐流沉浸式视频卡片（自动播放、互动状态、观看历史与进度续播）；搜索页 `SearchPage`；播放详情页 `PlayPage`（选集、倍速、播放设置、品牌标语条）；本地追剧 / 收藏数据存储 |
| **module_theater** | 剧场模块：「热榜 / 找剧」子页左右滑动切换；热榜含推荐榜、热播榜、新剧榜、热搜榜四个子榜；找剧含 17 个题材分类页签与分页榜单 |
| **module_welfare** | 福利模块：可折叠头图与资产区、折叠后标题栏固定显示；金币 / 现金去提现入口、新人福利、每日看剧、日常任务卡片 |
| **module_me** | 个人中心模块：可折叠头图与标题栏、个人资料、提现 / 消息 / 偏好 / 客服四宫格、历史 / 在追 / 点赞 / 已购短剧列表；设置、账号设置、隐私设置、关于我们、提现等页面 |

> 所有业务模块均为 HSP（HarmonyOS Shared Package），统一通过 `Index.ets` 对外导出。模块内部按 `pages`（路由页）、`widget`（页面内组件）、`dialog`（业务弹窗）、`utils` / `model`（工具与状态）组织；路由页在各自 `resources/base/profile/router_map.json` 中注册。

---

## 五、构建与分发

### 5.1 产品与构建配置

根目录 `build-profile.json5` 定义 5 个产品，共用同一套模块与 SDK 配置，通过 `buildProfileFields` 区分构建环境：

| 产品 | BUILD_MODEL | BUILD_MODEL_CODE | 说明 |
|------|-------------|------------------|------|
| `default` | DEV | 0 | 默认开发构建 |
| `dev` | DEV | 0 | 开发环境 |
| `test` | TEST | 1 | 测试环境 |
| `beta` | BETA | 2 | 体验 / 预发环境 |
| `online` | ONLINE | 3 | 线上环境 |

公共构建配置：

- `targetSdkVersion`：`26.0.1`
- `compatibleSdkVersion`：`6.1.1(24)`
- `runtimeOS`：`HarmonyOS`
- `strictMode`：`caseSensitiveCheck: true`、`useNormalizedOHMUrl: true`
- 构建类型：`debug` / `release`

### 5.2 命令行构建

| 目标 | 命令 |
|------|------|
| 应用壳 HAP | `hvigorw --mode module -p module=entry@default -p product=default assembleHap` |
| 指定产品 | 将 `-p product=default` 替换为 `dev` / `test` / `beta` / `online` |
| 业务模块 HSP | `hvigorw --mode module -p module=module_home@default -p product=default assembleHsp` |
| 公共库 HSP | `hvigorw --mode module -p module=lib_common@default -p product=default assembleHsp` |
| 清理构建 | 在命令后追加 `clean`，或先执行 `hvigorw clean` |
| 代码检查 | `hvigorw --mode module -p module=entry@default -p product=default codeLinter` |

> 在 PowerShell 中按「3.2 编译并运行」的完整写法调用 `hvigorw.js` 即可；也可直接使用 DevEco Studio 的 Build 菜单。

### 5.3 编译产物目录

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

### 5.4 签名配置

- 工程签名材料位于 `.sign/sign-config.json5`，在 `build-profile.json5` 中以 `signingConfig: default` 引用
- 真机安装需要保证签名证书与设备匹配，推荐在 DevEco Studio 的 **File → Project Structure → Signing Configs** 中勾选自动签名
- `local.properties` 仅保存本机 SDK 路径，不应提交到版本库

### 5.5 分发脚本与辅助文件

| 文件 | 说明 |
|------|------|
| `docs/upToFir.py` | 上传安装包到 **fir.im** 测试分发平台，接收地址、应用名、包名、版本号、API Token、图标路径、安装包路径、构建号、更新日志等参数 |
| `docs/upToPgyer.py` | 上传安装包到 **蒲公英** 测试分发平台，接收安装包路径、API Key、更新描述，支持自动轮询构建状态 |
| `docs/app_icon_1024.png` / `docs/app_icon_512.png` | 应用图标源图 |
| `docs/foreground.png` / `docs/startIcon.png` | 分层图标前景图与启动页图标 |
| `docs/images/` | README 展示的应用截图 |

> 分发脚本中的 Token 请自行替换，切勿提交真实凭据。

---

## 六、开发指南

### 6.1 模块化组织

- 单 HAP（`entry`）+ 多 HSP（基础库与业务模块），每个 HSP 通过 `oh-package.json5` 的 `main: Index.ets` 对外暴露能力
- 依赖方向严格单向：`entry → 业务模块 → lib_common → lib_core_model → lib_http`，业务模块之间不互相依赖
- 对外出口统一收口在各模块 `Index.ets`，跨模块只 `import { Xxx } from '模块名'`
- 资源命名：颜色统一放 `AppScope/resources/base/element/color.json`；尺寸使用 `AppScope/resources/base/element/design_750_750_lpx.json` 中的 `lpx_N`；通用图标放 `lib_common/media`，业务图片放所属业务模块 `media`；`AppScope/media` 只放应用图标、启动图等应用级资源

### 6.2 新建业务模块模板

1. 新建 `module_xxx` 目录，包含 `src/main/module.json5`、`src/main/ets`、`src/main/resources`、`oh-package.json5`、`build-profile.json5`、`hvigorfile.ts`、`Index.ets` 等
2. 在根目录 `build-profile.json5` 的 `modules` 中注册模块及其 `targets` / `applyToProducts`
3. 在 `entry/oh-package.json5` 的 `dependencies` 中添加 `"module_xxx": "file:../module_xxx"`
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

### 6.3 UI 开发规范

1. **尺寸适配**：设计稿基准宽 750，尺寸一律使用 `$r('app.string.lpx_N')`（N 为 750 基准整数），字号使用 `lpx2fp(N)`，颜色使用 `$r('app.color.color_XXXXXX')`
2. **页面形态**：路由页固定为 `export function XxxPageBuilder(name: string, param: Object)` + `export struct XxxPage` + `NavDestination`，`.hideTitleBar(true)`，业务副作用挂 `.onShown()` / `.onHidden()`
3. **文本排版**：同一视觉行的多段文本合并为一个 `Text` + `Span`，小图标 + 一行文字使用 `ImageSpan`（`verticalAlign(ImageSpanAlignment.CENTER)`）；文本不写 `lineHeight`，行高换算为上下 padding；同一方向不层层嵌套容器
4. **图片资源**：设计切图统一 3 倍图，文件名不带 `@3x`，命名规范为 `ic_xxx`（小图标）、`img_xxx`（大图），引用时使用 `Image($r('app.media.xxx')).objectFit(...)` 并显式给出 lpx 宽高；返回键由 `ToolBar` 内置，不在业务模块重复放图
5. **公共组件**：标题栏用 `ToolBar`；下拉刷新一次性返回数据用 `SwipeRefreshLayout`，分页 / 上拉加载更多用 `LMList`（配合 `RefreshConfig` 的加载 / 成功 / 失败 / 空态）；底部导航用 `BottomTabHost` + `TabSpec`
6. **弹窗与提示**：弹窗统一走 `DialogHolder`（参数类 + 内容组件 + `new DialogHolder<T>(wrapBuilder(Builder))`），轻提示用 `ToastUtils`，加载态用 `LoadingDialog`
7. **代码约束**：类内不使用 `static` 方法，统一实例方法 + `readonly` 成员；不使用 `@ohos.router`；不使用 `getContext(this)`，非 UI 类从 `AppContext` 取上下文；业务数据使用 `?? ''` / `?? []` 兜底
8. **文件头**：源文件统一保留 `Copyright (C) 2026-2035, by Victor` 与 `File / Author / Date / Description` 注释

### 6.4 网络请求使用流程

项目网络链路为 **Page → VM → DS → Service → ApiClient → HttpClient → HttpCore** 六层：

1. **API 路径**：在 `lib_core_model/src/main/ets/api/XxxApi.ets` 中添加常量（全大写、无前导 `/`）
2. **请求 / 响应实体**：请求类放 `model/request/XxxReq.ets`，响应类放 `model/bean/XxxInfo.ets` / `XxxData.ets`，字段全部可选 `?:`，数组使用原生 `T[]?`
3. **Service**：在 `service/XxxService.ets` 中声明接口，只依赖 `BaseRes`、`HttpClient`：

   ```ts
   return HttpClient.get<NoticeInfo>(NoticeApi.DETAIL, params)
   return HttpClient.post<void>(AccountApi.CANCEL_ACCOUNT, body)
   return HttpClient.oldForm<void>(OldSysApi.SEND_SMS, params)
   ```

4. **ApiClient 注册**：新业务域在 `service/ApiClient.ets` 追加私有字段与同名 getter
5. **DataSource**：在 `datasource/XxxDS.ets` 中继承 `AbsDS`，方法体只有一行 `return this.dispatch(ApiClient.xxx().yyy(...))`
6. **ViewModel**：在 `vm/XxxVM.ets` 中调用 DS，只依赖 DS 与模型；401 / 409 会话失效已由 `AbsDS` + `SessionManager` 统一处理
7. **导出与调用**：在 `lib_core_model/Index.ets` 补导出；页面从 `'lib_core_model'` 引入 VM 与 `ApiError`

> `lib_http` 的修改必须保持通用：`HttpResponseParser` 兼容统一响应壳（`code` / `err` + `data`）、老系统 `err` / `msg` 以及无响应壳的裸报文接口，不为单一接口增加专用字段。

### 6.5 路由使用

项目使用 **Navigation + 路由表**，不使用已废弃的 `@ohos.router`。新页面固定六步，缺一白屏：

| 步 | 改哪 | 改什么 |
|----|------|--------|
| 1 | 模块 `pages/XxxPage.ets` | 导出 `XxxPageBuilder(name, param)`（写在 struct 之前）与 `XxxPage` 组件 |
| 2 | 模块 `resources/base/profile/router_map.json` | 注册 `name` / `pageSourceFile` / `buildFunction` / `data.description` |
| 3 | `lib_core_model/router/RouterPath.ets` | 新增 `static readonly XXX_PAGE = 'XxxPage'` |
| 4 | `lib_core_model/router/RouteContracts.ets` | 新增 `new Route<void>(RouterPath.XXX_PAGE)` 或 `new Route<XxxParams>(...)` |
| 5 | `lib_core_model/router/RouteParams.ets` | 有参页面新增参数类 |
| 6 | `lib_common/utils/NavigationUtils.ets` | 新增 `goXxx(options?: NavOptions)`，内部调用 `this.jump(route, params, LaunchMode.STANDARD, options)` |

页面跳转一律走 `NavigationUtils.goXxx()`，页面内不直接调用 `RouterModule.get().push`。当前已注册路由包括：`SplashPage`、`MainPage`、`SearchPage`、`PlayPage`、`SettingPage`、`AccountSettingPage`、`PrivacySettingPage`、`AboutUsPage`、`WithdrawPage` 等。

### 6.6 状态管理与页面壳

- **应用初始化**：`EntryAbility` 将上下文注入、HttpClient 宿主注入、登录态载入、窗口配置统一交给 `lib_common` 的 `AppInitModule`
- **底部导航**：`BottomTabHost` 按 `TabSpec[]` 渲染 Tabs 与 TabBar（首页 / 剧场 / 福利 / 我的），各业务模块提供 `XxxTabView`（`wrapBuilder` 注入）与 `XxxTabContent`
- **全局状态**：通过 `AppStorage` 发布，组件使用 `@StorageLink` + `@Watch` 订阅，例如：
  - `TAB_ACTIVE_STORAGE_KEY`：当前激活底部 Tab（`tabId:时间戳`），切回 Tab 时刷新数据
  - `HOST_VISIBLE_STORAGE_KEY`：主页面是否可见，业务页覆盖时暂停首页视频播放
  - `LOGIN_DATA_STORAGE_KEY`：登录态变化，触发资料与记录刷新
  - 模块内状态：`HomeRecommendState`（推荐流当前页与前后台可播放状态）、`TheaterFoundState`（找剧当前分类）
- **状态栏**：通过 `WindowUtil.setSystemBarContentColor(...)` 随头图折叠与 Tab 切换调整状态栏图标深浅色

---

## 七、构建性能与代码质量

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

## 八、相关文档索引

| 文档 / 文件 | 路径 | 说明 |
|------|------|------|
| 项目 README | `README.md` | 项目根目录说明文档 |
| 产品与模块配置 | `build-profile.json5` | 产品、SDK 版本、模块与签名引用配置 |
| 工程依赖 | `oh-package.json5` / 各模块 `oh-package.json5` | 模块间依赖声明 |
| 构建配置 | `hvigor/hvigor-config.json5` | hvigor 模型版本与构建执行参数 |
| 应用配置 | `AppScope/app.json5` | 包名、版本、应用名与图标配置 |
| 签名配置 | `.sign/sign-config.json5` | 调试 / 发布签名材料 |
| 入口能力 | `entry/src/main/ets/entryability/EntryAbility.ets` | 应用生命周期与窗口初始化入口 |
| 根容器页 | `entry/src/main/ets/pages/NavigationHost.ets` | 唯一 `@Entry`，托管全局 `NavPathStack` |
| 底部 Tab 配置 | `entry/src/main/ets/model/HomeTabs.ets` | 四个底部 Tab 的 `TabSpec` 配置 |
| 路由常量表 | `lib_core_model/src/main/ets/router/RouterPath.ets` | 全部具名路由常量 |
| 路由契约 | `lib_core_model/src/main/ets/router/RouteContracts.ets` | 各页面路由契约对象 |
| 页面跳转 | `lib_common/src/main/ets/utils/NavigationUtils.ets` | 统一页面跳转入口 |
| 公共组件出口 | `lib_common/Index.ets` | 基础库对外导出清单 |
| 数据层出口 | `lib_core_model/Index.ets` | 网络、路由、模型、VM 对外导出清单 |
| 网络层出口 | `lib_http/Index.ets` | 传输层对外导出清单 |
| 应用截图 | `docs/images/` | README 展示截图 `st_1.png` ~ `st_9.png` |
| 应用图标源图 | `docs/app_icon_1024.png`、`docs/app_icon_512.png`、`docs/foreground.png`、`docs/startIcon.png` | 图标与启动页素材 |
| 分发脚本 | `docs/upToFir.py` | 上传安装包到 fir.im 测试分发平台 |
| 分发脚本 | `docs/upToPgyer.py` | 上传安装包到蒲公英测试分发平台 |
