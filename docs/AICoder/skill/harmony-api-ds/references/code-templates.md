# 代码模板 (Code Templates)

> 本文档提供各层级代码的完整模板。
> 适用于采用 `Page → VM → DS → Service → ApiClient → HttpClient` 六层架构的 HarmonyOS / ArkTS 项目。
>
> **注意**：模板中的模块路径固定为 `lib_core_model/src/main/ets/`，基类名（`BaseReq`、`BaseRes`、`AbsDS`、`ApiError`）以本项目为准；
> 不同项目请按「适配不同项目的关键点」替换。

## 目录

- [1. 请求实体类模板](#1-请求实体类模板)
- [2. 响应实体类模板](#2-响应实体类模板)
- [3. API路径常量模板](#3-api路径常量模板)
- [4. Service模板](#4-service模板)
- [5. DataSource模板](#5-datasource模板)
- [6. ViewModel模板](#6-viewmodel模板)
- [7. ApiClient注册模板](#7-apiclient注册模板)
- [8. Index.ets导出模板](#8-indexets导出模板)
- [9. 页面调用示例](#9-页面调用示例)
- [10. 追加到已有业务域](#10-追加到已有业务域)
- [11. 完整示例：注销账号](#11-完整示例注销账号)

---

## 1. 请求实体类模板

**路径**：`lib_core_model/src/main/ets/model/request/{动作}{模块}Req.ets`

```ts
/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: {动作}{模块}Req
 * Author: Victor
 * Date: {yyyy/MM/dd HH:mm}
 * Description: {接口说明}请求参数
 * -----------------------------------------------------------------
 */
import { BaseReq } from "./BaseReq"

export class {动作}{模块}Req extends BaseReq {
  {字段名}?: {类型}
}
```

### 示例：注销账号

```ts
import { BaseReq } from "./BaseReq"

export class CancelAccountReq extends BaseReq {
  mobile?: string//手机号
  smsCode?: string//验证码
}
```

规则：必须 `extends BaseReq`；字段全可选；不加方法、不加构造函数、不给默认值。

---

## 2. 响应实体类模板

**路径**：`lib_core_model/src/main/ets/model/bean/{模块}Data.ets`、`{名}Info.ets`

```ts
/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: {模块}Data
 * Author: Victor
 * Date: {yyyy/MM/dd HH:mm}
 * Description: {数据说明}
 * -----------------------------------------------------------------
 */
export class {模块}Data {
  {字段名}?: {类型}
}
```

### 示例：注销前置校验结果

```ts
export class CancelAccountCheckData {
  resultFlag?: boolean//校验结果：true-通过，false-不通过
  checkItems?: CancelAccountCheckItem[]//检测项目列表
}
```

```ts
export class CancelAccountCheckItem {
  description?: string//描述
  resultFlag?: boolean//结果：true-√，false-x
}
```

规则：
- 只建 `data` 对应的类，**不要为 `ResultXxx` / `ResultVoid` 建类**（统一壳就是 `BaseRes<T>`）。
- 嵌套对象、数组子项各建一个类，数组字段写 `子类[]`。
- 不用 `@kit.ArkTS` 的 `List`，不用 `interface`（项目统一 `class`）。
- 字段含义写中文行尾注释。

---

## 3. API路径常量模板

**路径**：`lib_core_model/src/main/ets/api/{模块}Api.ets`

```ts
/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: {模块}Api
 * Author: Victor
 * Date: {yyyy/MM/dd HH:mm}
 * Description: {模块名称}接口路径
 * -----------------------------------------------------------------
 */
export class {模块}Api {
  static readonly {动作大写} = '{接口路径}'
}
```

### 示例

```ts
export class AccountApi {
  static readonly CANCEL_ACCOUNT = 'user/front/user/cancelAccount'
  static readonly CHECK_CANCEL_ACCOUNT = 'user/front/user/checkCancelAccount'
}
```

规则：
- 路径**不带前导 `/`**，保留 `服务/front|admin/...` 全路径（网关按此路由）。
- 常量名用业务词汇（`ADD` / `LIST` / `DETAIL` / `CANCEL_ACCOUNT`），不要 `API_1`。
- 路径变更只改这一处。

---

## 4. Service模板

**路径**：`lib_core_model/src/main/ets/service/{模块}Service.ets`

```ts
/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: {模块}Service
 * Author: Victor
 * Date: {yyyy/MM/dd HH:mm}
 * Description: {模块名称}接口
 * -----------------------------------------------------------------
 */
import { HashMap } from '@kit.ArkTS'
import { BaseRes, HttpClient } from 'lib_http'
import { {动作}{模块}Req } from '../model/request/{动作}{模块}Req'
import { {模块}Data } from '../model/bean/{模块}Data'
import { {模块}Api } from '../api/{模块}Api'

export default class {模块}Service {

  /** {接口说明} */
  {动作}(body: {动作}{模块}Req): Promise<BaseRes<{返回类型}>> {
    return HttpClient.post<{返回类型}>({模块}Api.{动作大写}, body)
  }
}
```

### POST 带 Body

```ts
/** 注销账号 */
cancelAccount(body: CancelAccountReq): Promise<BaseRes<void>> {
  return HttpClient.post<void>(AccountApi.CANCEL_ACCOUNT, body)
}
```

### POST 无 Body

```ts
/** 校验注销账号（无请求参数） */
checkCancelAccount(): Promise<BaseRes<CancelAccountCheckData>> {
  return HttpClient.post<CancelAccountCheckData>(AccountApi.CHECK_CANCEL_ACCOUNT)
}
```

### GET 带 Query

```ts
/** 查询公告详情 */
detail(id: string): Promise<BaseRes<NoticeInfo>> {
  const params = new HashMap<string, string>()
  params.set('id', id)
  return HttpClient.get<NoticeInfo>(NoticeApi.DETAIL, params)
}
```

### 列表接口

```ts
/** 分页查询公告列表 */
list(body: NoticeListReq): Promise<BaseRes<NoticeInfo[]>> {
  return HttpClient.post<NoticeInfo[]>(NoticeApi.LIST, body)
}
```

### 老系统表单

```ts
/** 发送短信验证码（老系统） */
sendSms(phone: string): Promise<BaseRes<void>> {
  const params = new HashMap<string, string>()
  params.set('telephone', phone)
  params.set('site', '95')
  return HttpClient.oldForm<void>(OldSysApi.SEND_SMS, params)
}
```

### 完整示例

```ts
export default class AccountService {

  /** 校验账号是否满足注销条件（无请求参数） */
  checkCancelAccount(): Promise<BaseRes<CancelAccountCheckData>> {
    return HttpClient.post<CancelAccountCheckData>(AccountApi.CHECK_CANCEL_ACCOUNT)
  }

  /** 提交注销账号 */
  cancelAccount(body: CancelAccountReq): Promise<BaseRes<void>> {
    return HttpClient.post<void>(AccountApi.CANCEL_ACCOUNT, body)
  }
}
```

规则：只 import `lib_http` 与模型，**不能 import `ApiClient`**（会成环）；不写 Toast / 跳转 / 业务判断；固定参数与加密在 Service 内组装。

---

## 5. DataSource模板

**路径**：`lib_core_model/src/main/ets/datasource/{模块}DS.ets`

```ts
/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: {模块}DS
 * Author: Victor
 * Date: {yyyy/MM/dd HH:mm}
 * Description: {模块名称}数据源，分流由 AbsDS 统一完成
 * -----------------------------------------------------------------
 */
import { AbsDS } from 'lib_http'
import { {动作}{模块}Req } from '../model/request/{动作}{模块}Req'
import { {模块}Data } from '../model/bean/{模块}Data'
import ApiClient from '../service/ApiClient'

class {模块}DS extends AbsDS {

  /** {接口说明} */
  {动作}(body: {动作}{模块}Req): Promise<{返回类型}> {
    return this.dispatch(ApiClient.{模块小写}().{动作}(body))
  }
}

export default new {模块}DS()
```

### 完整示例

```ts
import { AbsDS } from 'lib_http'
import { CancelAccountReq } from '../model/request/CancelAccountReq'
import { CancelAccountCheckData } from '../model/bean/CancelAccountCheckData'
import ApiClient from '../service/ApiClient'

class AccountDS extends AbsDS {

  /** 校验账号是否满足注销条件 */
  checkCancelAccount(): Promise<CancelAccountCheckData> {
    return this.dispatch(ApiClient.account().checkCancelAccount())
  }

  /** 提交注销账号 */
  cancelAccount(body: CancelAccountReq): Promise<void> {
    return this.dispatch(ApiClient.account().cancelAccount(body))
  }
}

export default new AccountDS()
```

规则：每个方法只有一行 `dispatch`；**不写 then/catch**、不判 code；`ApiError` 构造与 401/409 会话失效由 `AbsDS` 负责。

---

## 6. ViewModel模板

**路径**：`lib_core_model/src/main/ets/vm/{模块}VM.ets`

```ts
/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: {模块}VM
 * Author: Victor
 * Date: {yyyy/MM/dd HH:mm}
 * Description: {模块名称}业务：{一句话说明}；
 *              响应分流与会话失效由 lib_http/datasource/AbsDS 统一处理
 * -----------------------------------------------------------------
 */
import { {动作}{模块}Req } from '../model/request/{动作}{模块}Req'
import { {模块}Data } from '../model/bean/{模块}Data'
import {模块}DS from '../datasource/{模块}DS'

class {模块}VM {

  /** {接口说明}，只返回数据，不落地 */
  send{动作}Request(body: {动作}{模块}Req): Promise<{模块}Data> {
    return {模块}DS.{动作}(body)
  }
}

export default new {模块}VM()
```

### 完整示例：注销账号

```ts
import { CancelAccountReq } from '../model/request/CancelAccountReq'
import { CancelAccountCheckData } from '../model/bean/CancelAccountCheckData'
import AccountDS from '../datasource/AccountDS'
import AppModule from '../module/AppModule'

class AccountVM {

  /** 校验账号是否满足注销条件（无请求参数） */
  sendCheckCancelAccountRequest(): Promise<CancelAccountCheckData> {
    return AccountDS.checkCancelAccount()
  }

  /** 提交注销账号，只发请求不落地 */
  sendCancelAccountRequest(body: CancelAccountReq): Promise<void> {
    return AccountDS.cancelAccount(body)
  }

  /**
   * 提交注销并清理本地登录态：请求体组装 + 成功后的会话清理都收在这里
   * 页面只传手机号与验证码，注销成功后自行跳转
   */
  async cancelAccountAndResetLogin(mobile: string, smsCode: string): Promise<void> {
    const body = new CancelAccountReq()
    body.mobile = mobile
    body.smsCode = smsCode
    await AccountDS.cancelAccount(body)
    // 账号已注销，本地会话立即失效（与服务端 401 失效同一收口）
    await AppModule.resetLoginData()
  }
}

export default new AccountVM()
```

规则：
- VM 只 import DS 与模型，**不得出现 `HttpClient` / `Request` / `Service`**。
- 发请求的方法叫 `sendXxxRequest`；带落地的编排叫 `queryXxxAndSave` / `xxxAndResetLogin`。
- 请求体组装、多接口编排、写 `AppModule` / `PreferenceUtil` 都在这里，页面不重复。
- VM 之间不横向调用，需要别的业务数据走对方的下游 DS。

---

## 7. ApiClient注册模板

**路径**：`lib_core_model/src/main/ets/service/ApiClient.ets`（追加）

```ts
import {模块}Service from './{模块}Service'

class ApiClient {

  /** 各业务 Service 单例，只在这里创建一次，所有 DS 共用 */
  private {模块小写}Service: {模块}Service = new {模块}Service()

  /** {模块名称}接口 */
  {模块小写}(): {模块}Service {
    return this.{模块小写}Service
  }
}

export default new ApiClient()
```

### 示例

```ts
import AccountService from './AccountService'

class ApiClient {
  private accountService: AccountService = new AccountService()

  /** 账号管理接口 */
  account(): AccountService {
    return this.accountService
  }
}
```

规则：字段 `private`、构造时就 `new`；getter 名即 DS 里的 `ApiClient.xxx()`。ArkTS 不支持反射 / 构造签名，无法按类取实例，**漏这步 DS 编译报 `Property 'xxx' does not exist on type 'ApiClient'`**。

---

## 8. Index.ets导出模板

**路径**：`lib_core_model/Index.ets`（按分组追加）

```ts
// 接口声明层：ApiClient 持有各 Service，公开层按需直接导出 Service 类
export { default as {模块}Service } from './src/main/ets/service/{模块}Service'

// 数据源层：DS 单例，VM 只依赖这一层
export { default as {模块}DS } from './src/main/ets/datasource/{模块}DS'

// ViewModel 层：业务编排单例，页面只依赖这一层
export { default as {模块}VM } from './src/main/ets/vm/{模块}VM'

// 接口路径常量
export { {模块}Api } from './src/main/ets/api/{模块}Api'

// 请求参数
export { {动作}{模块}Req } from './src/main/ets/model/request/{动作}{模块}Req'

// 实体 bean
export { {模块}Data } from './src/main/ets/model/bean/{模块}Data'
```

### 示例

```ts
export { default as AccountService } from './src/main/ets/service/AccountService'
export { default as AccountDS } from './src/main/ets/datasource/AccountDS'
export { default as AccountVM } from './src/main/ets/vm/AccountVM'
export { AccountApi } from './src/main/ets/api/AccountApi'
export { CancelAccountReq } from './src/main/ets/model/request/CancelAccountReq'
export { CancelAccountCheckData } from './src/main/ets/model/bean/CancelAccountCheckData'
export { CancelAccountCheckItem } from './src/main/ets/model/bean/CancelAccountCheckItem'
```

规则：插到对应注释分组内；只被 VM/DS 内部使用的模型可不导出，页面或其他模块要用的必须导出。

---

## 9. 页面调用示例

页面形态固定：`@Builder` 出口 + `NavDestination`，副作用挂在 `.onShown()`。

```ts
/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: NoticeListPage
 * Author: Victor
 * Date: {yyyy/MM/dd HH:mm}
 * Description: 公告列表页
 * -----------------------------------------------------------------
 */
import { ApiError, NoticeInfo, NoticeVM } from 'lib_core_model'
import { ToastUtils, ToolBar } from 'lib_common'

@Builder
export function NoticeListPageBuilder(name: string, param: Object) {
  NoticeListPage()
}

@Component
export struct NoticeListPage {
  @State notices: NoticeInfo[] = []

  /** 查询列表，失败只提示文案 */
  private loadData(pageNo: number): void {
    NoticeVM.sendNoticeListRequest(pageNo).then((list: NoticeInfo[]) => {
      this.notices = list
    }).catch((err: ApiError) => {
      ToastUtils.show(err.message)
    })
  }

  build() {
    NavDestination() {
      Column() {
        ToolBar({ title: '公告' })
        // 列表渲染省略
      }
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
    // 页面副作用统一走 onShown
    .onShown(() => {
      this.loadData(1)
    })
  }
}
```

带确认弹窗的注销调用（业务弹窗 + 成功后跳登录页）：

```ts
/** 注销确认弹窗回调：成功后提示并回登录页 */
private onCancelConfirm(): void {
  AccountVM.cancelAccountAndResetLogin(this.mPhone, this.mCode).then(() => {
    ToastUtils.show('注销成功')
    NavigationUtils.goLogin()
  }).catch((err: ApiError) => {
    ToastUtils.show(err.message)
  })
}
```

规则：`ApiError` 从 `'lib_core_model'` 取（**不要 import `lib_http`**）；页面不判 code、不组装请求体；`401` / `409` 的跳转由 `SessionManager` 完成。

---

## 10. 追加到已有业务域

已有域只改 4 处，以 `User` 为例：

**a) `api/UserApi.ets` 加常量**

```ts
static readonly UPDATE_NICKNAME = 'user/front/user/updateNickname'
```

**b) `service/UserService.ets` 加方法**

```ts
/** 修改昵称 */
updateNickname(nickname: string): Promise<BaseRes<void>> {
  const body = new HashMap<string, string>()
  body.set('nickname', nickname)
  return HttpClient.post<void>(UserApi.UPDATE_NICKNAME, body)
}
```

**c) `datasource/UserDS.ets` 加一行方法**

```ts
/** 修改昵称 */
updateNickname(nickname: string): Promise<void> {
  return this.dispatch(ApiClient.user().updateNickname(nickname))
}
```

**d) `vm/UserVM.ets` 加业务方法**

```ts
/** 修改昵称并刷新本地用户信息 */
async updateNicknameAndRefresh(nickname: string): Promise<void> {
  await UserDS.updateNickname(nickname)
  const userInfo: UserInfo = await UserDS.fetchUserInfo()
  await AppModule.setUserInfo(userInfo)
}
```

Service / DS / VM 已导出过的不用再改 `Index.ets`；新增了模型类才补导出。ApiClient 只在**新增 Service** 时才需要改。

---

## 11. 完整示例：注销账号

文档（Knife4j `user-biz / 前台接口-账号管理`）：

| 接口 | 方法 | 路径 | 请求 | 响应 data |
| --- | --- | --- | --- | --- |
| 注销账号 | POST | `/user/front/user/cancelAccount` | `InternalUserCancelAccountReq{mobile*, smsCode*}` | `ResultVoid` → 无数据 |
| 校验注销账号 | POST | `/user/front/user/checkCancelAccount` | 无 | `ResultBusinessUserCheckCancelAccountResp{resultFlag, checkItems[]}` |

落地文件（`lib_core_model/src/main/ets/`）：

| 文档元素 | 项目文件 |
| --- | --- |
| 两个路径 | `api/AccountApi.ets` |
| `InternalUserCancelAccountReq` | `model/request/CancelAccountReq.ets`（去掉内部前缀） |
| `BusinessUserCheckCancelAccountResp` | `model/bean/CancelAccountCheckData.ets` |
| `CheckItem` | `model/bean/CancelAccountCheckItem.ets` |
| `ResultVoid` / `ResultXxx` | 不建类，用 `BaseRes<void>` / `BaseRes<T>` |
| 接口定义 | `service/AccountService.ets` + `ApiClient` 注册 `account()` |
| 数据源 | `datasource/AccountDS.ets` |
| 业务编排 | `vm/AccountVM.ets`（组装 Req + 成功后 `AppModule.resetLoginData()`） |
| 对外出口 | `Index.ets` 补 7 行导出 |

编译校验：

```powershell
$env:DEVECO_SDK_HOME="<DevEcoStudio>\sdk"
& "<DevEcoStudio>\tools\node\node.exe" "<DevEcoStudio>\tools\hvigor\bin\hvigorw.js" `
  --mode module -p module=lib_core_model@default -p product=default assembleHsp
```
