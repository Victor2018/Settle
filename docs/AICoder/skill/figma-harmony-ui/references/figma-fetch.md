# 从设计工具取数

## 1. 工具清单

| 工具 | 用途 | 前置条件 |
| --- | --- | --- |
| `mcp__figma_mcp__get_figma_data` | 取节点树：布局、尺寸、填充、文字样式、组件属性 | 无（本工程已配 `figma_mcp`） |
| `mcp__figma_mcp__download_figma_images` | 导出切图（png / svg / gif） | 同上 |
| `mx_figma`（`figma` skill） | 读设计变量 / 样式 / 组件库、评论、版本 | 需 `MORPHIXAI_API_KEY` + 已链接 Figma 账号 |

只用 `figma_mcp` 就能完成页面还原；`mx_figma` 用于「设计稿有没有定义 Design Token」这类问题。

## 2. URL 解析

```
https://www.figma.com/design/meEH07D58aTVSVeNlbnsAF/优大集APP?node-id=5-1045&m=dev
                            └─ fileKey ─────────────┘         └─ nodeId ─┘
```

- `fileKey` = `figma.com/design/` 与下一个 `/` 之间那段（也兼容 `/file/`）。
- `nodeId` = `node-id` 参数，`-` 换成 `:`（`5-1045` → `5:1045`）。深层实例可能是 `I5666:180910;1:10515` 这种分号链，原样传。

## 3. 取节点数据

```jsonc
// mcp__figma_mcp__get_figma_data
{ "fileKey": "meEH07D58aTVSVeNlbnsAF", "nodeId": "5:1045" }
```

- **先不要传 `depth`**：默认会给到足够层级。输出仍然过大时，再取子节点或加 `depth: 3` 收窄。
- 一次只取**一个页面级 Frame**。整页文件树会非常慢，且大部分是与本页无关的页面。

## 4. 输出怎么读（实测）

输出分四段，要交叉查引用：

| 段 | 内容 | 注意 |
| --- | --- | --- |
| `GLOBAL_VARS` | 颜色变量（如 `Gray 中性色/Gray1: '#F9F9FB'`）、文字样式、以及 **`layout_xxx` / `EL-xxx` 模板** | 节点上的 `layout=layout_bcce4a00` 是**引用**，必须回这张表查才拿到 `padding / gap / mode` |
| `ELEMENTS` | 元素模板（`template=EL-e70f398b` 同理要回查） | 复用行的内边距常在这里定义一次、多处引用 |
| `COMPONENTS` / `COMPONENT_SETS` | 组件与变体，`componentProperties` 给出实例的具体文案 | 实例的 `componentId` 指向变体，**别按变体名猜布局**，要看实例上展开的子节点 |
| `NODES` | 真正的节点树：`layout` / `fills` / `borderRadius` / `textStyle` / `text` / `dimensions` | 还原主要看这段 |

实测样例（优大集 `设置` 页 `#5:1045`）：

```
[FRAME] "设置" #5:1045 fills="Gray 中性色/Gray1"            → 根容器 375 宽，底色 #F9F9FB
  [INSTANCE] "状态栏" #5:1046                               → iOS 系统状态栏，不落地
  [IMAGE-SVG] "Home Indicator" #5:1047                      → 系统指示条，不落地
  [INSTANCE] "NavBar 导航栏 - H5" #5:1048 高 48              → 换成工程 ToolBar（含状态栏避让）
  [FRAME] #5:1049 layout={column, gap 8px, x:12, width:351} → 内容区：左右 12→24lpx、组间距 8→16lpx
    [INSTANCE] "Cell 单元格" #761:1398 borderRadius=9px      → 行组件，圆角 9→18lpx
```

要点：

- `layout_bcce4a00` = `{ mode: column, padding: 0px 16px }`，即卡片内部左右 16→32lpx；不查表就会漏掉内边距。
- 颜色写的是**变量名**，要回到 `GLOBAL_VARS` 拿十六进制；变量名本身不进代码。
- `borderRadius` 可能是 `"0px 0px 0px 0px"` 四角形式，也可能是单值，按顺序取。
- 文本样式里的 `fontWeight: 500` 是数字，映射见 `lpx-color-font.md`。

## 5. 取 Design Token（可选）

```jsonc
// mx_figma
{ "action": "get_local_variables", "file_key": "meEH07D58aTVSVeNlbnsAF" }
{ "action": "get_file_styles",     "file_key": "meEH07D58aTVSVeNlbnsAF" }
{ "action": "get_file_components", "file_key": "meEH07D58aTVSVeNlbnsAF" }
```

- 拿到的颜色**不要**直接生成色表类：工程颜色唯一来源是 `AppScope/.../color.json`（见 `resource-naming.md`）。
- Token 的价值是判断「设计侧是否有语义化体系」，帮助在工程里找到同色值复用，而不是新建一套并行命名。
- 变量 API 可能要求 Figma 企业版，失败就退回 `get_figma_data` 里的 `GLOBAL_VARS`。

## 6. 导出切图

```jsonc
// mcp__figma_mcp__download_figma_images
{
  "fileKey": "meEH07D58aTVSVeNlbnsAF",
  "localPath": "ydj_icons/setting",
  "nodes": [
    { "nodeId": "I5:1058;1668;579", "fileName": "ic_arrow_right.png" },
    { "nodeId": "I5:1051;1671:444", "fileName": "ic_pwd_eye_on.png" }
  ],
  "pngScale": 3
}
```

示例里只列**业务图标**：导航返回键不进 `nodes`（`ToolBar` 已内置 `lib_common/media/ic_back_black`），`pngScale` 恒为 3。

实测限制（写死在本机 MCP 服务里）：

- 图片只会落到 `C:\Users\81544\.qoder-cn\shared_client\{localPath}`，**不能直接写进工程目录**。导出后要再复制到目标模块 `src/main/resources/base/media/`。
- `localPath` 用相对路径，正斜杠或反斜杠都行；目录不存在会自动创建。
- `fileName` 必须带 `png / svg / gif` 后缀，且只允许字母数字下划线点横线。
- 节点含位图填充时带 `imageRef`；GIF 带 `gifRef`；纯矢量图标留空即可，按 `nodeId` 渲染。
- 本工程现有切图**全部是 PNG**，保持一致；**一律用 `pngScale: 3` 导**（所有图标与插图，不只小图标）：18 设计稿得 54×54，3 倍屏不发虚；文件名不写 `@3x`，显示尺寸仍用 lpx。
- 一次性导出前先把 `NODES` 里所有 `IMAGE-SVG` / 带 `imageRef` 的节点列出来，避免漏图后二次打扰用户。
- **导航返回键不要导**：`ToolBar` 已内置 `lib_common/media/ic_back_black`；只有设计稿里的业务图标（行右箭头、Tab、功能图标、插图）才导出。
- 导出后不要旋转 / 翻转 / 调色充当另一个图标，也不要把公共库的图复制进业务模块。

## 7. 只有截图 / 链接打不开

1. 以截图为准还原布局，颜色用取色器取十六进制，字号按「截图高度 ÷ 设计高度 × 基准宽」推算。
2. 明确输出一份**待确认清单**：量不出来的间距、图标尺寸、未展示的按压 / 禁用态、缺失的切图。
3. 不猜文案：设计稿里是占位文案（`This is a long text description`、`文本`）时，代码里写成动态字段 `?? ''`，不把占位文案写死。

## 8. 常见坑

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| 尺寸算出来全部偏大一倍 / 偏小一半 | 设计稿是 375（或 393）而不是 750 | 先看根 Frame 的 `dimensions.width`，按 `750 / 宽` 缩放 |
| 漏掉内边距 | 只看了节点上的 `layout` 字段 | `layout_xxx` / `EL-xxx` 是引用，回 `GLOBAL_VARS` / `ELEMENTS` 查 |
| 图标导出后是空白 / 返回 `Downloaded 0 images` | 节点本身是容器，或实例链太长（如 `I5:1049;761:1398;1668:699`）、组件节点（如 `6:1129`）不支持直接导出 | 导出内层 `IMAGE-SVG` 的 nodeId；链太长就找**同屏其它实例**里的短链 id 先探路（如 `I5:1058;1668;579`），成功后再批量 |
| 颜色取出来带小数（`rgba(0,0,0,0.9)`） | Figma 半透明色 | 转成 `#E6000000` 形式（ARGB），工程已有同类命名 |
| 组件属性里的文案被写死 | 把 `componentProperties` 的示例值当成了固定文案 | 文案一律走数据或 `string.json` |
