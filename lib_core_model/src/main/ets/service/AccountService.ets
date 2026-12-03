/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AccountService
 * Author: Victor
 * Date: 2026/11/30 10:00
 * Description: 账号管理接口，只描述“调哪个接口、传什么参数”，
 *              成功/失败分流与业务处理由 vm/AccountVM 负责
 * -----------------------------------------------------------------
 */
import { HashMap } from '@kit.ArkTS'
import { BaseRes, HttpClient } from 'lib_http'
import { CancelAccountReq } from '../model/request/CancelAccountReq'
import { BuyerAccountData } from '../model/bean/BuyerAccountData'
import { AccountApi } from '../api/AccountApi'

export default class AccountService {

  /** 注销账号（无数据返回） */
  cancelAccount(body: CancelAccountReq): Promise<BaseRes<void>> {
    return HttpClient.post<void>(AccountApi.CANCEL_ACCOUNT, body)
  }

  /** 查询采购商储值账户基础信息（storeId 是查询参数，拼到 URL） */
  getAccountInfo(storeId: string): Promise<BaseRes<BuyerAccountData>> {
    const params = new HashMap<string, string>()
    params.set('storeId', storeId)
    return HttpClient.get<BuyerAccountData>(AccountApi.ACCOUNT_INFO, params)
  }
}
