---
name: harmony-api-ds
description: 根据接口文档生成符合 HarmonyOS/ArkTS 项目规范的网络请求代码。使用场景：当用户提供 Swagger/Knife4j 接口文档链接或截图，需要生成请求实体类、响应实体类、API接口常量、Service、DataSource、ViewModel 等完整网络请求链路代码时触发。适用于采用 Page → VM → DS → Service → HttpClient 六层架构的鸿蒙工程。
version: 1.0.0
---

# HarmonyOS API 数据连接生成器

根据接口文档生成符合项目规范的网络请求代码。

**适用范围**：采用 `Page → VM → DS → Service → ApiClient → HttpClient → HttpCore` 六层架构的 HarmonyOS / ArkTS 工程（本项目为 `lib_core_model` + `lib_http`）

## 触发关键词

当用户输入包含以下关键词时，本 skill 会自动触发：

### 文档来源
- `接口文档`、`API文档`、`Swagger`、`Knife4j`、`OpenAPI`
- `doc.html`、`接口地址`、`API地址`

### 动作意图
- `生成请求代码`、`创建接口连接`、`新增网络请求`
- `对接接口`、`接入API`、`请求数据`
- `生成实体类`、`生成Req`、`生成Bean`、`完成数据接口`

### 技术术语
- `Service`、`DataSource`、`DS`、`ViewModel`、`VM`
- `BaseReq`、`BaseRes`、`ApiClient`、`HttpClient`、`AbsDS`
- `请求参数`、`响应数据`、`网络请求`

### 示例触发语句
```
✓ 请根据接口文档生成网络请求代码
✓ 帮我对接这个 API，生成实体类和 VM
✓ 接口文档地址 https://xxx/doc.html#/... ，根据接口文档创建实例类完成数据接口
✓ 新增一个注销账号的接口调用
✓ 生成这个接口的 Req 和 Data 类
```

## 前置准备

### 1. 获取接口信息

从用户提供的接口文档中提取以下信息：

| 信息项 | 说明 | 示例 |
|--------|------|------|
| 模块名称 | 业务模块中英文 | 账号管理 (Account) |
| 接口动作 | 操作类型 | 注销、校验、添加、列表、详情 |
| 接口路径 | API URL（去掉前导 `/`） | user/front/user/cancelAccount |
| 请求方法 | HTTP 方法 | POST / GET |
| 请求参数 | 字段列表（含必填） | mobile: String, smsCode: String |
| 响应数据 | `data` 字段结构（无返回用 `void`） | resultFlag: Boolean, checkItems: Array |

### 1.1 如何从 Knife4j 文档地址取契约（本工程实测）

`doc.html#/...` 是 SPA，直接抓页面拿不到字段。按下面三步取 OpenAPI JSON：

```powershell
# ① 列出所有服务分组的文档地址
#    GET https://{gateway}/v3/api-docs/swagger-config  →  urls[].url
# ② 取目标服务的完整 JSON（如 user-biz 的前台接口）
#    GET https://{gateway}/user/front/v3/api-docs?group=default
# ③ 用 PowerShell 解析出目标接口与模型
$j = Get-Content api-docs.json -Raw -Encoding UTF8 | ConvertFrom-Json
$j.paths.'/user/front/user/cancelAccount' | ConvertTo-Json -Depth 12
$j.components.schemas.InternalUserCancelAccountReq | ConvertTo-Json -Depth 12
```

要点：
- 分组地址规律是 `/{服务}/{front|admin}/v3/api-docs?group=default`（`front` = 前台接口，`admin` = 管理后台）。
- 接口契约在 `paths`（`summary` / `requestBody.$ref` / `responses`），模型在 `components.schemas`，`$ref` 要递归展开到最内层字段。
- 顺序：先读 `requestBody` 的 `$ref` → 再查该 schema → `items` 里的 `$ref` 继续展开。
- 拿不到文档时不要猜字段，向用户要截图或 JSON。

### 2. 确认项目配置

本项目为固定结构，首次使用确认网络模块位置即可：

```
lib_core_model/src/main/ets/          # 业务网络层所在模块（HSP）
├── api/                              # API 路径常量
├── service/                          # 接口声明（XxxService）+ ApiClient
├── datasource/                       # DataSource（继承 AbsDS）
├── vm/                               # ViewModel
├── module/                           # HttpProviderImpl（向 lib_http 注入域名/token）
└── model/
    ├── request/                      # 请求实体（XxxReq）
    └── bean/                         # 响应实体（XxxInfo / XxxData）

lib_http/src/main/ets/                # 网络传输层（零业务依赖）
├── HttpClient.ets                    # 唯一 new Request 的地方
├── HttpConfig.ets / SessionManager.ets
├── core/                             # Request / HttpCore / HttpResponseParser
└── datasource/AbsDS.ets              # dispatch 分流基类
```

对外出口只有 `lib_core_model/Index.ets`，业务模块一律 `import { Xxx } from 'lib_core_model'`。

### 3. 检测项目现有规范

生成前先对照工程内同类链路，确认：
- 业务域是否已存在（`api/`、`service/`、`datasource/`、`vm/` 下是否有同类文件）→ 存在就**追加方法**，不存在才新建四件套
- 基类命名：请求 `BaseReq`、响应壳 `BaseRes<T>`、DS 基类 `AbsDS`、错误载体 `ApiError`
- 文件头模板：`Copyright (C) 2026-2035, by Victor` + `File / Author / Date / Description`
- 响应实体命名：`XxxInfo`（实体）/ `XxxData`（接口 data）

## 工作流程

### Step 1: 解析接口文档

提取接口关键信息：
- 请求路径（去掉前导 `/`，保留 `服务/front|admin/...` 全路径）、HTTP 方法
- 请求参数（字段名、类型、必填、说明）
- 响应结构（`data` 字段内容，`ResultVoid` 视为无数据）
- 是否需要传 header（`ydj-token-front` 等由拦截器统一注入，**不要写进代码**）

### Step 2: 确定命名

模块名优先取文档 `tags` 的业务域（如「前台接口-账号管理」→ `Account`），其次看路径前缀；动作取 `operationId` / `summary`。命名规则以工程内同类接口链路为准，跨工程统一可参考 `android-naming` 的 `references/network-naming.md`（Android 侧，仅作命名语义参考）：

| 层 | 文件 | 命名 |
| --- | --- | --- |
| API 常量 | `api/{模块}Api.ets` | `static readonly CANCEL_ACCOUNT = 'user/front/user/cancelAccount'` |
| 请求实体 | `model/request/{动作}{模块}Req.ets` | `CancelAccountReq` |
| 响应实体 | `model/bean/{模块}Data.ets` / `{名}Info.ets` | `CancelAccountCheckData`、`CancelAccountCheckItem` |
| 接口声明 | `service/{模块}Service.ets` | `cancelAccount()` / `checkCancelAccount()` |
| 数据源 | `datasource/{模块}DS.ets` | 方法名与 Service 一致 |
| ViewModel | `vm/{模块}VM.ets` | `sendXxxRequest` / `queryXxxAndSave` |

### Step 3: 生成代码文件

按以下顺序生成（模板见 `references/code-templates.md`）：

1. **API 路径常量** - 追加或新建 `{模块}Api.ets`
2. **请求实体类** - `{动作}{模块}Req.ets`（GET 一般不需要）
3. **响应实体类** - `{模块}Data.ets` / `{名}Info.ets`（嵌套对象、数组子项各建一个类）
4. **Service** - 追加或新建 `{模块}Service.ets`
5. **ApiClient 注册** - 在 `service/ApiClient.ets` 追加私有字段 + 同名 getter（新域必做）
6. **DataSource** - 追加或新建 `{模块}DS.ets`
7. **ViewModel** - 追加或新建 `{模块}VM.ets`
8. **Index 导出** - 在 `lib_core_model/Index.ets` 对应分组追加导出

### Step 4: 输出结果

- 列出所有生成/修改的文件路径
- 显示完整代码
- 提示需要手动合并的内容（如文件已存在）
- 编译校验（见检查清单）

## 参考文档

**重要**：生成代码前，请先阅读以下规范文档：

| 文件 | 内容 |
|------|------|
| `references/code-templates.md` | 代码模板（各层级的完整模板 + ApiClient 注册 + Index 导出 + 页面调用） |

## 类型映射表

| OpenAPI 类型 | ArkTS 类型 | 说明 |
|---------|-----------|------|
| string | `string?` | 字符串 |
| integer (int32) | `number?` | 整数 |
| integer (int64) | `number?` | 长整数（ArkTS 无 Long，注意精度） |
| number / float / double | `number?` | 浮点数 |
| boolean | `boolean?` | 布尔值 |
| array\<T\> | `T[]?` | **原生数组**，禁止用 `@kit.ArkTS` 的 `List` |
| object | 对应实体类`?` | 嵌套对象单独建类 |
| 枚举值字符串 | `string?` 或 `enum` | 只有固定取值集合时建 enum |
| `ResultVoid` | `void` | 无数据返回 |

## 文档 → 项目的转换规则

| 文档里的东西 | 项目里怎么写 |
| --- | --- |
| `Result{业务名}` / `ResultVoid` 统一返回壳 | **不要建类**，直接用 `BaseRes<T>`；无 data 用 `BaseRes<void>` |
| `required: ["mobile"]` | 模型字段仍写 `mobile?: string`，由 VM 组装时保证必填 |
| 嵌套对象（`$ref`） | 单独建 `XxxInfo.ets`，字段类型写该类 |
| 数组 `items.$ref` | 单独建子项类，字段类型写 `XxxItem[]` |
| 路径 `/user/front/user/cancelAccount` | 常量写 `'user/front/user/cancelAccount'`（去前导 `/`） |
| `header: ydj-token-front` | 不写进代码，`BasicParamsInterceptor` 已统一注入 |
| 文档类名 `InternalUserCancelAccountReq` | 项目里去掉内部前缀：`CancelAccountReq` |

## 特殊处理

### GET 请求
查询参数用 `HashMap<string, string>`，由 `HttpClient.get` 拼到 URL：

```ts
const params = new HashMap<string, string>()
params.set('id', id)
return HttpClient.get<NoticeInfo>(NoticeApi.DETAIL, params)
```

### POST 请求
请求体传 `Req` 实体（JSON 提交），无 body 时省略第二个参数：

```ts
return HttpClient.post<void>(AccountApi.CANCEL_ACCOUNT, body)
return HttpClient.post<CancelAccountCheckData>(AccountApi.CHECK_CANCEL_ACCOUNT)
```

### 列表接口
返回类型为 `BaseRes<T[]>`：

```ts
list(body: NoticeListReq): Promise<BaseRes<NoticeInfo[]>> {
  return HttpClient.post<NoticeInfo[]>(NoticeApi.LIST, body)
}
```

### 无数据返回
`data` 为空 / `ResultVoid` 时泛型用 `void`（**不要用 `Object` 或 `any`**）：

```ts
return HttpClient.post<void>(AccountApi.CANCEL_ACCOUNT, body)
```

### 老系统接口
只走 `oldForm`，参数固定 `HashMap<string, string>`；响应 `err` / `msg` 已由解析层归一化为 `code` / `message`：

```ts
return HttpClient.oldForm<void>(OldSysApi.SEND_SMS, params)
```

### 会话失效
`401`（重新登录）与 `409`（被踢下线）由 `AbsDS` + `SessionManager` 处理，VM / 页面**不要再判 code**。

## 检查清单

生成文件后，验证以下项目：

### 文件结构检查
- [ ] 所有文件创建在 `lib_core_model/src/main/ets/` 对应目录
- [ ] import 顺序：三方 SDK → 工程内包 → 模块内相对路径（组间不留空行）
- [ ] 新 Service 已在 `ApiClient` 注册（字段 + getter）
- [ ] `Index.ets` 已补 Service / DS / VM / Api / 对外模型导出

### 命名规范检查
- [ ] 路径常量全大写、无前导 `/`
- [ ] 请求类 `XxxReq`、响应类 `XxxInfo` / `XxxData`、Service/DS/VM 同名同域

### 代码风格检查
- [ ] 字段全部可选 `?:`，数组用原生 `T[]`
- [ ] 每个字段有中文注释说明
- [ ] 文件头包含 2026-2035 版权与中文 `Description`

### 架构一致性检查
- [ ] Service 只 `import { BaseRes, HttpClient } from 'lib_http'`，不 import `ApiClient`
- [ ] DS 每个方法只有一行 `return this.dispatch(ApiClient.xxx().yyy(...))`，无 `then/catch`
- [ ] VM 只 import DS 与模型，不出现 `HttpClient` / `Request` / `Service`
- [ ] 页面从 `'lib_core_model'` 取 VM 与 `ApiError`
- [ ] 无数据返回的接口使用 `void` 泛型，禁止 `Object` / `any`

### 编译校验
- [ ] `lib_core_model` 单模块 `assembleHsp` 编译通过（改动业务模块时再编该模块）

## 适配不同项目的关键点

### 基类适配
不同项目可能有不同的基类命名，生成前先检索确认：
- 请求基类：`BaseReq` / `BaseRequest` / `ApiRequest`
- 响应壳：`BaseRes<T>` / `BaseResponse<T>` / `ApiResult<T>`
- DS 基类：`AbsDS` / `BaseDataSource` / `BaseRepository`

### 请求入口适配
- 本项目：`HttpClient.get / post / oldForm / upload`（`lib_http`）
- 其他项目可能是 `ApiClient.request(...)`、`HttpUtil.post(...)`，以工程内既有调用为准

### 错误处理适配
- 本项目：`ApiError`（`code` + `message`），由 `AbsDS` 统一 reject
- 其他项目可能是 `HttpError` / `Result.Error` / `Resource.Error`

### 注入方式适配
本项目无依赖注入框架：Service 由 `ApiClient` 字段持有（ArkTS 不支持反射 / 构造签名），DS 通过 `ApiClient.xxx()` 取实例。

## 更新日志

### v1.0.0
- 按 `android-api-ds` 结构对齐：SKILL.md + README.md + references/code-templates.md
- 新增「Knife4j 取契约」实操步骤（swagger-config → 分组 api-docs → paths/schemas）
- 新增「文档 → 项目」映射表（`ResultXxx` → `BaseRes<T>`、required → 可选字段、header 不落代码）
- 覆盖六层链路全模板：Api / Req / Data / Service / ApiClient / DS / VM / Index / 页面
