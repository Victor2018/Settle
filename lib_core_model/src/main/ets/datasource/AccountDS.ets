/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: AccountDS
 * Author: Victor
 * Date: 2026/11/30 10:00
 * Description: 账号管理数据源：调 AccountService，分流由 AbsDS 统一完成
 * -----------------------------------------------------------------
 */
import { AbsDS } from 'lib_http'
import { CancelAccountReq } from '../model/request/CancelAccountReq'
import { BuyerAccountData } from '../model/bean/BuyerAccountData'
import ApiClient from '../service/ApiClient'

class AccountDS extends AbsDS {

  /** 注销账号 */
  cancelAccount(body: CancelAccountReq): Promise<void> {
    return this.dispatch(ApiClient.account().cancelAccount(body))
  }

  /** 查询采购商储值账户基础信息 */
  getAccountInfo(storeId: string): Promise<BuyerAccountData> {
    return this.dispatch(ApiClient.account().getAccountInfo(storeId))
  }
}

export default new AccountDS()
