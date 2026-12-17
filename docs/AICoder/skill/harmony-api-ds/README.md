# HarmonyOS API 数据连接生成器

根据接口文档自动生成符合项目规范的网络请求代码。

**适用范围**：采用 `Page → VM → DS → Service → ApiClient → HttpClient` 六层架构的 HarmonyOS / ArkTS 项目

## 功能特性

- 解析 Swagger / Knife4j 接口文档（含 SPA 文档站的 OpenAPI JSON 取法）
- 生成完整的网络请求链路代码（8 类文件）
- 严格遵循项目命名规范和代码风格
- 支持增量更新（已存在的文件追加方法而非覆盖）

## 生成的文件类型

| 文件类型 | 命名规则 | 用途 |
|---------|---------|------|
| API 路径常量 | `{模块}Api.ets` | 定义接口 URL |
| 请求实体类 | `{动作}{模块}Req.ets` | 封装请求参数 |
| 响应实体类 | `{模块}Data.ets` / `{名}Info.ets` | 封装响应数据（嵌套对象各建一类） |
| Service | `{模块}Service.ets` | 接口声明，返回 `BaseRes<T>` |
| ApiClient | `ApiClient.ets`（追加） | 持有并分发各 Service 实例 |
| DataSource | `{模块}DS.ets` | 调 Service，`dispatch` 分流 |
| ViewModel | `{模块}VM.ets` | 业务编排与结果落地 |
| Index 导出 | `Index.ets`（追加） | 对外统一出口 |

## 使用方法

1. 提供接口文档链接或截图
2. 说明模块名称和业务动作（不清楚时按文档 tag 归类）
3. Skill 自动生成所有代码文件并编译校验

### 示例

```
请根据以下接口生成代码：
- 模块：账号管理 (Account)
- 接口：注销账号
- 路径：user/front/user/cancelAccount
- 方法：POST
- 请求参数：
  - mobile: String, 必填, 手机号
  - smsCode: String, 必填, 验证码
- 响应：无 data
```

## 项目结构

```
docs/AICoder/skill/harmony-api-ds/
├── SKILL.md                      # Skill 主文件
├── README.md                     # 本文件
└── references/
    └── code-templates.md         # 代码模板
```

## 依赖的项目结构

```
lib_core_model/src/main/ets/      # 业务网络层
├── api/                          # API 路径常量
├── service/                      # Service + ApiClient
├── datasource/                   # DataSource（继承 AbsDS）
├── vm/                           # ViewModel
├── module/                       # HttpProviderImpl（注入域名 / token）
└── model/
    ├── request/                  # 请求实体
    └── bean/                     # 响应实体

lib_http/src/main/ets/            # 传输层（零业务依赖）
├── HttpClient.ets                # get / post / oldForm / upload
├── HttpConfig.ets / SessionManager.ets
├── core/                         # Request / HttpCore / HttpResponseParser
└── datasource/AbsDS.ets          # dispatch 分流基类
```

## 技术栈

- **语言**：ArkTS（Stage 模型）
- **网络**：`@ohos.net.http`（封装在 `lib_http`）
- **架构**：六层单向依赖 + 单例 VM / DS + Promise
- **响应壳**：`BaseRes<T>`，失败载体 `ApiError`

## 版本

v1.0.0
