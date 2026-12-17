# 尺寸 / 字号 / 颜色换算

## 1. lpx 是什么

工程用 `lpx` 做长度单位：设计稿基准宽 **750**，设计稿 1px = `1lpx`，系统按屏幕宽度等比缩放。

- 标尺表：`AppScope/resources/base/element/design_750_750_lpx.json`，`lpx_1 ~ lpx_750` 连续，值形如 `"24.00lpx"`。
- 引用方式：`$r('app.string.lpx_24')`。表里没有小数，**N 必须是整数**；换算结果四舍五入。
- 不要新增标尺条目（表是连续的，缺值说明换算算错了），也不要在组件里写 `'24lpx'` 字符串硬编码。

## 2. 换算公式

```
lpx = 设计稿 px × (750 / 设计稿基准宽)
```

| 设计稿基准宽 | 系数 | 设计稿 12px | 设计稿 16px | 设计稿 24px |
| --- | --- | --- | --- | --- |
| 750 | ×1 | `lpx_12` | `lpx_16` | `lpx_24` |
| **375（本工程当前设计稿）** | **×2** | `lpx_24` | `lpx_32` | `lpx_48` |
| 390 | ×1.923 | `lpx_23` | `lpx_31` | `lpx_46` |
| 393 | ×1.908 | `lpx_23` | `lpx_31` | `lpx_46` |

换算步骤：

1. 取根 Frame 的 `dimensions.width`（`get_figma_data` 输出里 `dimensions: { width: 375 }`）。
2. 系数 = 750 / 宽，逐项乘，四舍五入到整数。
3. 直接用 `$r('app.string.lpx_<整数>')`。

> 特例：分割线 / 描边。按公式 375 稿的 `1px` 应换算成 `lpx_2`，但工程既有的 `Divider` 统一用 `$r('app.string.lpx_1')`（更细腻，且与 `CommonConfirmDialog` 等现有实现一致）。**线条类沿用 `lpx_1`**，其余尺寸按公式换算。

## 3. 字号

字号统一走 `lpx2fp(N)`（`import { lpx2fp } from 'lib_common'`），N 同样是 **750 基准**：

| 设计稿 375 稿 | N（750 基准） | 写法 | 工程用途 |
| --- | --- | --- | --- |
| 12 | 24 | `lpx2fp(24)` | 辅助说明、角标、Tab 文案 |
| 13 | 26 | `lpx2fp(26)` | 次级信息 |
| 14 | 28 | `lpx2fp(28)` | **正文默认** |
| 15 | 30 | `lpx2fp(30)` | 行标题 |
| 16 | 32 | `lpx2fp(32)` | 卡片标题、弹窗正文 |
| 18 | 36 | `lpx2fp(36)` | 页面标题、ToolBar 标题、弹窗标题 |
| 24 | 48 | `lpx2fp(48)` | 大标题（登录页「请输入验证码」） |

字重映射（Figma `fontWeight` → ArkUI）：

| Figma | 写法 |
| --- | --- |
| 400 / Regular / Normal | `FontWeight.Regular`（或不写，默认） |
| 500 / Medium | `FontWeight.Medium` |
| 600 / Semibold、700 / Bold | `FontWeight.Bold` |

- **不写 `fontFamily`**：设计稿的 `PingFang SC` / `SF UI Text` 是 iOS 字体，鸿蒙用系统默认中文字体；写死反而在部分机型缺字。
- **文本一律不写 `lineHeight`**（`Text` / `TextInput` / `TextArea` 同样适用）：ArkUI 的中文行盒由字体度量计算，写死 `lineHeight` 后换字体 / 大字号 / 深色模式下会裁切或行距失真。设计稿的 `lineHeight` 只用来**换算 padding**：上下各 `(lineHeight - fontSize) / 2`（375 稿先 ×2 再取整，如 14/22 → `lpx_8`，12/20 → `lpx_8`）；多行正文的段间距用 `.lineSpacing(LengthMetrics.lpx(N))`（参考 `CommonConfirmDialog`）。
- 字间距：Figma 的 `letterSpacing`（如 `-0.02em`）一般不还原；仅标题明显收紧时用 `.letterSpacing(N)`。
- 对齐：`.textAlign(TextAlign.Center / Start / End)`；多行超 1 行要 `.maxLines()` + `.textOverflow({ overflow: TextOverflow.Ellipsis })`。

## 4. 圆角 / 边框 / 分割线

| 设计稿 | 写法 |
| --- | --- |
| `borderRadius: 9`（375 稿） | `.borderRadius($r('app.string.lpx_18'))` |
| `borderRadius: 12` | `.borderRadius($r('app.string.lpx_24'))` |
| 四角不等 `"8px 8px 0 0"` | `.borderRadius({ topLeft: ..., topRight: ..., bottomLeft: ..., bottomRight: ... })` |
| 1px 描边 `#F0F0F3` | `.border({ width: $r('app.string.lpx_1'), color: $r('app.color.color_F0F0F3') })` |
| 分割线 | `Divider().strokeWidth($r('app.string.lpx_1')).color($r('app.color.color_EFEFEF'))` |
| 卡片阴影 | `.shadow({ radius: 5, color: $r('app.color.color_1400001E'), offsetX: 0, offsetY: 2 })` |

- 新颜色若工程没有（例如 `#F0F0F3`），按 `resource-naming.md` 加进 `AppScope/color.json` 再引用。

## 5. 颜色

**唯一来源**：`AppScope/resources/base/element/color.json`（现有 39 条），业务侧一律 `$r('app.color.xxx')`。

常用色（先查这张表，能复用就不新增）：

| 用途 | 资源名 | 色值 |
| --- | --- | --- |
| 品牌主色 / 强调 | `color_FF3C00`、`color_accent` | `#FF3C00` |
| 主文字 | `color_1A1A1A` | `#1A1A1A` |
| 正文灰 | `color_333333`、`color_4B4B4B` | `#333333` / `#4B4B4B` |
| 次要文字 | `color_666666`、`color_60646C` | `#666666` / `#60646C` |
| 弱化 / 占位 | `color_999999`、`color_8B8D98`、`color_BDBDBD` | — |
| 分割线 / 描边 | `color_EFEFEF`、`color_E8E8EC` | — |
| 页面底色 | `color_F9F9F9`、`color_F9F9FB`、`color_F7F8FA` | — |
| 卡片白 | `white` | `#FFFFFF` |
| 错误 / 警示 | `color_FF3141`、`color_ED1B24` | — |
| 橙色按钮 | `color_FF5B15`、`color_FF7002` | — |
| 金色提示（未开通） | `color_B46715` + 底 `color_FEF6DF` / `color_FFF3DD` | — |
| 浅橙底（选中行） | `color_FFF9F7`、`color_FFEFEF`、`color_FFE8DE` | — |
| 遮罩（弹窗 / 蒙层） | `color_33000000`、`color_B3000000`、`color_E6000000` | — |
| 阴影 / 半透明白 | `color_1400001E`、`color_80FFFFFF` | — |

新增规则：

1. 名称 = `color_` + 大写十六进制，**不透明用 6 位**（`#F0F0F3` → `color_F0F0F3`），**带透明度用 ARGB 8 位**（`rgba(0,0,0,0.1)` → `#1A000000` → `color_1A000000`）。
2. **禁止语义化命名**（`color_title`、`color_primary`）：与工程现状和 Android 侧保持一致，语义由调用点决定。
3. 同色值不新建：`#FFFFFF` 用 `white`，`#FF3C00` 用 `color_FF3C00`。
4. 只往 `AppScope` 加，**不要**在模块里建 `color.json`（8.1 节约定）。
5. 引用统一 `$r('app.color.xxx')`；禁止 `$r('[lib_common].color.xxx')` 跨包写法（无编译校验，写错静默失效）。

渐变（Figma linear-gradient）：

```ts
.linearGradient({
  direction: GradientDirection.Right,   // 对应 Figma 角度：0=下→上，按视觉方向选
  colors: [[$r('app.color.color_FEF6DF'), 0.8], [$r('app.color.color_FFF3DD'), 1.0]]
})
```

渐变里的每个色标都要能在 `color.json` 里找到对应资源。

## 6. 图片尺寸

- 图标尺寸按设计稿 × 系数，用 `lpx` 资源：24 → `lpx_48`、20 → `lpx_40`、16 → `lpx_32`。
- 图标位固定写 `.width(...)` + `.height(...)` + `.objectFit(ImageFit.Contain)`，避免不同分辨率下裁切。
- 头图 / 插图用 `$r('app.media.img_xxx')`，高度按设计稿给，宽度 `Constants.FULL_PARENT` + `ImageFit.Cover`（仅横幅类）。
- 多倍图：工程切图统一 PNG（现有资源均为 PNG），由 lpx 缩放，不需要 @2x/@3x 目录；但**从 Figma 导出时一律 `pngScale: 3`**（设计 18 → 54×54），文件名不体现倍率，显示尺寸仍按上一条用 lpx。

## 7. 常见错误

| 错误 | 后果 | 正确 |
| --- | --- | --- |
| 直接把 375 稿的 `16` 写成 `$r('app.string.lpx_16')` | 整体缩小一半，视觉上「字小了、行挤了」 | 先 ×2 再取整 |
| 用 `vp` / `px` / `sp` 写尺寸 | 不同屏幕宽度下比例失真 | 只用 `lpx` 资源 + `lpx2fp` |
| 字号直接写 `16` 或 `16fp` | 同样失真 | `lpx2fp(32)` |
| 把 `$r('app.string.lpx_24')` 传给需要 `number` 的参数 | 部分 API 不认 Resource，编译或运行异常 | 需要 number 时用 `lpx2vp(24)` / `lpx2fp(24)` |
| 小数尺寸（`lpx_13.5`） | 表里不存在，引用失败 | 四舍五入到整数 |
| 给 `Text` 写 `.lineHeight($r('app.string.lpx_44'))` | 行盒被写死，换字号 / 字体后文字裁切、行距与设计不符 | 行高换算成上下 padding：(设计行高 - 字号) / 2 |
| 半透明色写成 6 位 | 变成实色，蒙层过重 | 用 ARGB 8 位 |
