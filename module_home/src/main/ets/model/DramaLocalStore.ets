/*
 * -----------------------------------------------------------------
 * Copyright (C) 2026-2035, by Victor, All rights reserved.
 * -----------------------------------------------------------------
 * File: DramaLocalStore
 * Author: Victor
 * Date: 2026/12/17 10:00
 * Description: 短剧本地记录共享实例：同一模块内多处读写复用同一份内存缓存，
 *              避免多实例各自持有缓存导致的状态不同步
 * -----------------------------------------------------------------
 */
import { DramaLocalVM } from 'lib_core_model'

const dramaLocalStore: DramaLocalVM = new DramaLocalVM()
export default dramaLocalStore
