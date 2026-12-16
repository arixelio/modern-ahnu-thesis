<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# journal 期刊文章预设

根配置仅填写当前文章所需信息，见[配置规则](../configuration.md)与[完整 journal 填写示例](config.typ)。

## journal-lite 精简预设

`journal-lite` 继承 `journal` 的纸型、双栏、字体及文章内容，所有页面的页眉默认居中显示
“安徽师范大学”，右侧显示连续页码，下方使用单横线，不显示刊名、卷期或出版日期。
页码从 `journal.first-page`（默认1）开始；`show-header-page-number: false` 可隐藏页码。
隐藏DOI、文章编号、中英文引用格式、二维码、中图分类号、文献标志码及责任编辑。
首页收稿日期、基金与作者简介注释块也默认隐藏，保留题目、作者单位、中英文摘要、关键词、正文及参考文献。
英文摘要在正文和参考文献之后跨双栏顺排，保留适当间距，不固定在物理页底；空间不足时转至后页。
默认 `english-placement: "after-body"` 根据人工分栏点和文末位置避开两栏正文；
末页没有人工分栏点时保留底部放置，避免与自然流入右栏的正文重叠。

在 `config.typ` 中设置 `preset: "journal/journal-lite"`，或运行：

```sh
python3 scripts/build.py --preset journal/journal-lite
```

默认输出为 `build/journal-journal-lite-final-article.pdf`。可在 `config.typ` 中设置
`layout: (journal-header-text: "自定义页眉")` 修改文字。如需所有页眉横线上方都留白，
可在 `config.typ` 中设置 `layout: (journal-header-mode: "blank", show-header-page-number: false)`。
`journal-header-mode: "chapter"` 使用章节页眉，`"journal"` 使用原有刊物页眉；
`show-editor: true` 可重新显示责任编辑，`show-journal-metadata: true` 可恢复刊物元数据区，
`show-first-notes: true` 可恢复首页收稿日期、基金与作者简介注释块。

Typst原生双栏按先左后右的顺序排版，不自动均衡末页两栏。可在 `config.typ` 中设置
`layout: (journal-column-break-before: (6,))`，让第6个一级章节从下一栏开始，改善末页留白。
支持多个章节编号，如 `(4, 6)`；空数组 `()` 取消人工分栏点。只对双栏生效，
应按实际稿件调整，内容变化后不保证两栏自动等高。英文摘要排在两栏内容下方。

`journal` 提供双栏期刊文章版式，默认刊名为《安徽师范大学学报》，英文为Journal of Anhui Normal University。
它是独立的期刊文档类别，不生成学位论文封面、目录或答辩材料；不是期刊官方模板。
项目包含排版模板和写作示例；参考文章的正文、图件、作者信息及二维码不随项目分发。

## 使用

在根目录 `config.typ` 设置：

```typst
preset: "journal/journal",
```

仍以 `main.typ` 为入口。也可临时选择：

```sh
python3 scripts/build.py --preset journal/journal
python3 scripts/build.py --preset journal/journal --out build/journal.pdf
```

`output: auto` 对期刊预设选择article，对学位论文预设选择thesis；summary仅适用于硕士。
期刊预设不接受 `degree: "master"` 等学位覆盖，也未提供匿名送审版本。
本地构建与网页版均不需要外部Typst包；需使用支持PDF图像和跨栏浮动的Typst 0.15.1或兼容版本。

| 写作位置 | 内容 |
| --- | --- |
| `config.typ` 通用字段 | 中文题目、英文题目、作者与英文作者、字体模式 |
| `config.typ` 的journal字典 | 刊名、卷期、日期、DOI、文章编号、单位、基金、收稿日期、作者简介、责任编辑等 |
| `content/abstracts.typ` | 所有预设共用的中英文摘要及关键词 |
| `content/body.typ` 及其章节文件 | 所有预设共用的正文及图表 |
| 根目录 `references.bib` | 所有预设共用的参考文献，当前仅为虚构语法示例 |
| `presets/journal/journal.json` | 版式、纸型、字体角色、字号、行距和间距默认值 |

默认构建输出位于 `build/journal-journal-final-article.pdf`。切换为完整 journal 前，请先参照本目录的配置示例补齐启用的出版信息。示例页数随内容变化，不固定为样本的14页。
切换预设不切换稿件；期刊渲染器将共用的中文摘要放在首页、英文摘要放在文末，并将正文与书目排为双栏。
普通 `figure(...)` 可直接用于所有预设；需要中英文图题或跨栏图时，可在同一份正文中使用下方辅助函数。

## 版面依据

对照样本的物理页面、字体信息及文本坐标测量：

| 项目 | 样本与实现 |
| --- | --- |
| 纸型 | 501.601×724.508pt，约176.95×255.59mm；保留实际裁切尺寸，不套用A4或标准B5 |
| 栏宽 | 两栏，左右边距10pt，栏间距21pt，每栏约230.3005pt；第二栏从x≈261.3005pt开始 |
| 正文 | 10.5pt，普通文本固定15.7pt行距，首行缩进2字，两端对齐 |
| 篇名与作者 | 中文篇名20pt黑体角色；作者14pt仿宋角色；单位10.5pt楷体角色 |
| 摘要 | 首页中文摘要全宽、左右内缩21pt；文末英文题目15pt加粗，摘要与关键词全宽 |
| 标题 | 一级14pt黑体角色，二级10.5pt黑体角色；数字分级编号，不强制另起页 |
| 首页刊头 | 双语刊名、卷期日期、页码；下方双横线 |
| 续页页眉 | 9pt；奇数页为卷期、作者与短篇名、右侧页码；偶数页为左侧页码、刊名、年月；下方单横线 |
| 首页底部 | 收稿日期、基金中英文、第一作者简介，8pt，短横线；正文自动为其留空 |
| 图题 | 中文与英文连续置于图下，9pt、约12pt行距；全文连续编号；支持单栏和跨栏 |
| 书目 | 接正文连续排版，不另起页；小号“参考文献：”标题；条目9pt、约14.4pt行距及悬挂缩进 |
| 文末英文信息 | 参考文献之后为全宽英文篇名、作者单位、摘要、关键词及责任编辑；按剩余空间浮动安排 |

原PDF的文字映射含异常空格、标点和希腊字母，不把提取文本原样纳入示例。
样本未出现正文表格或独立公式，所以示例三线表与原生公式属于可调整的通用功能，不能标为已从样本核实。

## 出版元数据

在 `config.typ` 的journal字典中逐项填写：中文刊名name、英文刊名name-en、卷号volume、期号issue、
出版年份year、月份month和英文日期date-en。字段用途见本目录 [完整配置示例](config.typ) 的英文注释。
期刊日期独立于学位论文的通用date字段；修改出版年月时，应同步更新英文日期。

`journal.first-page` 控制刊物起始页码，必须是正整数；奇偶页眉按实际刊物页码切换。
`last-page: auto` 在首页引用格式中使用最终页码，也可手填已确定的刊物末页。
`citation-zh` 与 `citation-en` 默认根据作者、题目、刊名和页码生成；需要期刊指定著录格式时可直接传入内容覆盖。

`authors`、`authors-en` 默认auto，沿用通用作者字段；可改为带上下标、分隔符或多位作者的Typst内容。
单位也可使用多行内容。较长篇名可填写 `running-title`，多位作者的页眉可填写 `running-author`。

```typst
journal: (
  // Optional overrides for this manuscript.
  first-page: 17,
  last-page: auto,
  authors: [示例作者#super[1]，另一作者#super[2]],
  authors-en: [EXAMPLE Author#super[1], ANOTHER Author#super[2]],
  running-author: "示例作者等",
  running-title: "用于页眉的短篇名",
),
```

上面展示局部字段，编辑时应修改现有journal字典中的对应项，完整填写示例见 [config.typ](config.typ)，字段规则见 [配置说明](../configuration.md)。
`qr-image` 默认为none，不绘制二维码；提供项目根目录起算的文件路径后，按原比例放入首页二维码区域。
模板不生成指向虚构DOI的二维码。发行信息、作者和资助内容均由作者填写，不从学科或预设推断。

## 图表与浮动

```typst
#import "../template/journal.typ": journal-figure

#journal-figure(
  image("../data/my-figure.svg", width: 100%),
  caption-zh: [中文图题],
  caption-en: [English caption],
  wide: true,
) <fig-example>

正文中使用 @fig-example 自动引用。
```

`wide: true` 使用页面父级浮动跨两栏；默认在合适页面顶部出现。单栏图默认随正文排版。
`kind: table` 可用于表格，表题置于表上，英文前缀改为Table；编号仍由Typst自动维护。
用 `placement: top` 或bottom覆盖浮动方向。不要在外部再包固定宽度block，否则会限制跨栏宽度。

文末英文摘要通过页面父级浮动跨栏，默认 `english-placement: "auto"`，适合在参考文献之后使用剩余空间，空间不足时转至后页。
也可选择top/bottom固定位置，或设置 `english-placement: "none"` 关闭英文信息。Typst目前不自动平衡最后一页两栏，因此不能保证英文信息与样本落在同一页、同一纵向坐标。
首页全宽信息和文末英文信息均是完整浮动块，内容应控制在可用的一页范围内；跨栏图也需能容纳于单页。

## 字体与可调整参数

默认预览使用方正书宋、黑体、仿宋、楷体GBK完整字体，西文使用Nimbus Roman。
请将有权使用的四款完整字体放入 `fonts/`；字体文件不随仓库分发。
已核对内部家族名分别为FZShuSong-Z01、FZHei-B01、FZFangSong-Z02、FZKai-Z03。
西文仍为替代字体，字体版本和正文内容也会影响换行与分页，不能宣称与样本逐字一致。

严格模式提供song/hei/fang/kai/latin五个独立角色，中文使用同一组方正字体，西文要求Times New Roman。
使用其他字体版本时，应使用 `typst fonts --font-path fonts` 核对内部家族名，再覆盖fonts并选择strict。
不会从PDF中抽取嵌入子集充当完整字体，也不自动安装字体或其他依赖。

常用参数：

- 纸型和栏位：page-width、page-height、margin、column-gutter。
- 刊头：header-size、header-ascent、header-gap、header-rule-thickness、header-rule-gap、masthead-line-height、masthead-gap、masthead-left-width、masthead-right-width。
- 首页：metadata-size/line-height、qr-size、citation-indent、front-title-above/below、author-size/below、affiliation-size/below、abstract-inset/line-height/below、front-clearance。
- 首页底部：show-first-notes、notes-size/line-height/inset/clearance。
- 书目和图题：bibliography-size/line-height、caption-size/line-height、figure-gap/above/below。
- 文末：english-title-above/below、english-author-below、english-affiliation-below、english-clearance、english-placement、editor-gap。

参数在config.typ的layout中可局部覆盖，Schema负责类型和单位校验。正文与图表内容仍直接使用Typst编写。
书目使用内置GB/T 7714—2015数字样式；样本中部分文献附有英文译文，这些译文不会自动生成，须作者自行维护。

## 验证

```sh
python3 scripts/verify.py
```

`scripts/verify.py` 检查两类预设与条件必填规则。填写对应配置信息后，期刊预设也可分别运行
`python3 scripts/build.py --preset journal/journal` 和 `python3 scripts/build.py --preset journal/journal-lite`，
检查编译诊断，并核对双栏、页眉、跨栏图及文末英文摘要的位置。
验证所用实验工程、测试PDF与缓存写入打印的 `/tmp/codex-modern-ahnu-thesis-*` 任务目录；日常构建PDF统一写入项目的 `build/`。
