# 资源命名与落点

设计稿落地会产生三类资源：颜色、图片、文案。**落点错了比写错更麻烦**（跨模块引用无编译校验，只在运行时静默失效）。

## 1. 落点总表

| 资源 | 落点 | 说明 |
| --- | --- | --- |
| 颜色 | `AppScope/resources/base/element/color.json` | 全工程唯一一份，业务侧 `$r('app.color.xxx')` 直接取 |
| 图片 / 图标（通用） | `lib_common/src/main/resources/base/media/` | 公共组件自带的图标（返回键、空态、网误、占位图）；已存在就不要再导 |
| 图片 / 图标（单模块） | 该模块 `src/main/resources/base/media/` | 页面与业务图标一律从这里从 Figma 下载（行右箭头、登录页图标、老系统 Tab 图标） |
| 切图（启动 / Tab） | `entry/src/main/resources/base/media/` | 闪屏、底部 Tab 图标 |
| 文案（通用） | `lib_common/.../element/string.json` | 刷新、空态、隐私协议等共享文案 |
| 文案（单模块） | 该模块 `element/string.json` | 只有本模块用 |
| 文案（≥2 模块） | `AppScope/.../element/string.json` | 目前只有 `app_name` |
| 尺寸标尺 | `AppScope/.../element/design_750_750_lpx.json` | 只读，不新增条目 |

图片的额外约束：**导航返回键不落任何模块**（`ToolBar` 已内置 `lib_common/media/ic_back_black`）；`AppScope/media` 只放 `app_icon`，不放 UI 图标；其他图标均由使用模块从 Figma 直接下载 3 倍图。

判断标准：**≥2 个模块用 → 公共层（`lib_common` / `AppScope`）；只有 1 个模块用 → 该模块**。

## 2. 颜色命名

- 格式：`color_` + 大写十六进制。不透明 6 位（`#FF3C00` → `color_FF3C00`），带透明度 ARGB 8 位（`rgba(0,0,0,0.1)` → `color_1A000000`）。
- 特例：纯白固定叫 `white`，透明叫 `transparent`。
- **禁止语义化命名**：`color_title` / `color_primary` / `color_bg` 一律不允许，语义由调用点表达（与 Android 侧 `color_XXXXXX` 保持一致）。
- 同色值必须复用：新增前先全文搜色值，已存在就直接用。
- 模块内**不要**建 `color.json`，也不要引用别包的颜色（`$r('[lib_common].color.x')` 无编译校验）。

```json
{ "name": "color_F0F0F3", "value": "#F0F0F3" }
```

## 3. 图片命名

| 前缀 | 用途 | 示例 |
| --- | --- | --- |
| `ic_` | 图标（单色 / 线性为主） | `ic_back_black`、`ic_setting_arrow`、`ic_pwd_eye_on` |
| `img_` | 插图、占位图、横幅 | `img_network_error`、`img_splash`、`img_placeholder_horizontal` |
| `chk_` | 勾选 / 单选多态 | `chk_login_user_agreement_checked`、`chk_login_user_agreement_normal` |
| `tab_` | Tab 文字类资源（如有） | `tab_old_home` |
| `bg_` | 背景底图（少用，优先用颜色 + 圆角） | `bg_xxx` |

规则：

- 全小写 + 下划线，**不允许中文、大写字母、横线、空格**。
- 结构：`前缀_业务_语义[_状态]`。状态成对出现时用 `_normal` / `_checked` / `_disabled`，如 `ic_home_normal` / `ic_home_checked`。
- 老系统专用图标加 `old_`：`ic_old_home_normal`、`ic_old_home_checked`。
- 扩展名统一 `png`（工程现有资源全部是 PNG）；鸿蒙虽支持 SVG，但混用会导致同一套图标风格不一致。
- **一律从 Figma 直接导 3 倍图**（`pngScale: 3`，设计 18×18 → 54×54），文件名不体现倍率（不做 `@3x`），显示尺寸仍用 lpx。
- **一颗图标一张图，禁止旋转 / 翻转 / 调色复用**（右箭头导 `ic_arrow_right`，不要拿 `ic_back_black` 加 `.rotate()`）。

Tab 图标示例（两态成对，放在 `entry` 或 `module_old` 的 media）：

```
ic_home_normal.png     ic_home_checked.png
ic_old_home_normal.png ic_old_home_checked.png
```

## 4. 文案命名

- 格式：小写下划线，语义清晰。现有共享文案是纯语义（`agree` / `disagree` / `privacy_policy`），业务文案建议带前缀防冲突（`setting_clear_cache`）。
- 禁止把设计稿里的示例文案写死进组件：动态内容走数据模型；固定文案走 `string.json`；确实只为展示写死时也不要建资源（一句 `Text('设置')` 即可）。
- 引用：`$r('app.string.setting_clear_cache')`。

```json
{ "name": "setting_clear_cache", "value": "清除缓存" }
```

## 5. 共享组件资源的归属

- 公共组件的图标与文案必须和组件一起放 `lib_common`，不能放在使用方模块（否则别的模块引用不到）。
- 例如：`LMList` 的刷新图标 `ic_pull_down_refresh`、刷新文案 `pull_down_refresh_text` 都在 `lib_common`。

## 6. 命名反例

| 反例 | 问题 | 正确 |
| --- | --- | --- |
| `设置箭头.png` | 中文文件名，打包与 `$r` 均易出错 | `ic_setting_arrow.png` |
| `IconBack.png` | 大写开头 | `ic_back.png` |
| `ic-back.png` | 横线分隔，与工程不一致 | `ic_back.png` |
| `color_title` | 语义化颜色名 | `color_1A1A1A` |
| `btn_bg.png` | 缺业务语义，易重名 | `ic_login_btn_bg.png` |
| `ic_setting_arrow_2.png` | 用数字后缀做版本 | 覆盖同名文件，让 git 记录变更 |
| `ic_arrow_right.png` 是从 `ic_back_black` 旋转来的 | 旋转复用，笔画/圆角/颜色与设计稿不一致 | 直接从 Figma 导右箭头 3 倍图 |
| 在 `module_me` 建 `color.json` | 颜色分散，跨包引用无校验 | 统一进 `AppScope` |

## 7. 落地检查

- [ ] 新增颜色已进 `AppScope/color.json`，且没有同色值重复条目
- [ ] 图片在正确的模块 `media`，命名符合前缀约定，全小写
- [ ] 图片是从 Figma 直导的 3 倍图，无 `.rotate()` / `.flip()` 复用，无跨模块复制
- [ ] `AppScope/media` 没新增 UI 图标，返回键仍只用 `ToolBar` 内置的那张
- [ ] 两态图标成对命名（`_normal` / `_checked`）
- [ ] 文案落点正确（单模块 → 模块，共享 → `lib_common` / `AppScope`）
- [ ] 没有 `[包名].资源名` 形式的跨包引用
- [ ] 没有改动 `design_750_750_lpx.json`
