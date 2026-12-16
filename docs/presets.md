<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# JSON预设

JSON文件是排版参数的唯一默认数据源；模板中不再维护另一份Typst预设字典。
预设分为两类：`presets/dissertation/` 下的 bachelor、life-sciences、master、master-2024，
以及 `presets/journal/` 下的 journal、journal-lite。共享 Schema 位于 `presets/schema.json`。
其中[2024硕士样本预设](dissertation/master-2024.md)继承master，作为历史实物版式选项，不代表官方现行格式。

## 格式

| 字段 | 含义 |
| --- | --- |
| name | 必填、非空名称，构建时显示 |
| layout | 必填排版参数对象；继承时可以为空对象 |
| kind | thesis/journal，默认thesis；子预设可继承 |
| degree | 学位论文的bachelor/master；期刊预设不设置degree |
| extends | 可选父预设ID或项目根目录起算的JSON路径 |
| schema-version | 可选，当前支持1 |
| sources / notes | 可选字符串数组，记录依据与未决项；继承时累积 |
| $schema | 可选编辑器Schema路径，不用于执行代码或联网下载 |

[Schema](../presets/schema.json)既提供编辑器补全，也作为Typst字段和类型校验的数据源。
校验覆盖当前格式所用的必填字段、类型、枚举、单位、范围及有效继承，不是任意JSON Schema的通用执行器。
JSON不允许注释，需要说明时使用notes。

## 选择和继承

推荐使用带分类的 ID，例如 `dissertation/master` 或 `journal/journal-lite`，
分别读取 `/presets/dissertation/master.json` 和 `/presets/journal/journal-lite.json`。
原有六个短 ID（如 `master`）仍作为兼容别名；新增预设使用分类 ID，无需登记代码名单。
以 `.json` 结尾时按项目根目录路径读取，例如 `docs/custom-preset.json`。
`extends` 采用相同规则，**不是相对于子文件的路径**，例如 `"extends": "dissertation/master"`。
文件所在分类也必须匹配文档类别；数据字段 `kind: "thesis"` 继续表示学位论文，以兼容旧 JSON。
分类目录不改变现有 JSON 的 kind、degree 和输出值。嵌套目录中 `$schema` 使用相对于文件的正确路径，
当前内置预设为 `../schema.json`。

父子必须属于同一文档类别；学位论文还必须属于同一学位，循环引用或超过16层的继承会报错。
对象递归合并，标量和数组整体替换；来源和说明额外累积。
论文元数据的默认值与条件必填规则见[配置说明](configuration.md)。
最后应用config.typ中的layout覆盖，原生Typst尺寸和JSON尺寸字符串均可使用。
学院、专业、作者、授予学位类别属于个人信息，不允许写入layout，以免预设悄悄替换身份字段。

将新 JSON 放入 `presets/dissertation/` 或 `presets/journal/`，
`python3 scripts/build.py --list-presets` 递归发现并显示分类 ID 及 name。
无需编辑目录索引或Python名单。也可以不放入presets/，直接按项目内路径选择自定义文件。

## 尺寸与常用参数

字号、固定行距及边距使用带绝对单位的字符串，如12pt、2.8cm、28mm、1in。
缩进、段距和元素间隔还可用em，例如first-line-indent为2em。裸数字和px不作为尺寸接受。
Schema会阻止错误单位，加载器不会将字符串交给eval。

| 类别 | 常用字段 |
| --- | --- |
| 页面 | paper、margin四边；硕士另有summary-paper、summary-margin |
| 字体 | fonts、preview-fonts：角色到实际字体家族；body-font、chapter-font、section-font、caption-font选择角色 |
| 正文 | body-size、body-line-height、body-justify、first-line-indent、paragraph-gap |
| 目录 | outline-title、outline-size、outline-line-height、outline-gap、outline-depth、outline-title-align |
| 标题 | heading-style、chapter/section的font、size、weight、align、above、below |
| 图表 | caption-font/size/weight、figure/table-caption-position、figure-gap/above/below、table-size |
| 公式和文献 | equation-above/below、object-numbering、bibliography-style、bibliography-size |
| 页码 | footer-size、footer-align、front-numbering、body-numbering |
| 章页眉 | show-chapter-header、header-size、header-top、header-gap、header-rule-thickness |
| 封面 | document-label、cover-school/degree/title-size；硕士另有cover-title-en-size |
| 页面开关 | include-forms仅本科；include-symbols两种学位；chapter-new-page、show-statement-placeholder仅硕士 |

硕士还支持 `cover-layout`（standard/sample-2024）、`chapter-start-space`、`footer-descent`，
以及 `include-abbreviations`、`abbreviations-outlined`、`show-signature-page`、
`include-acknowledgements`、`include-object-lists`。这些可选字段不改变原预设默认行为。
`heading-style: "chapter-chinese"` 表示“第一章/1.1/1.1.1”，不同于“一、/（一）/1.”的chinese模式；
`outline-indent` 控制目录层级缩进；硕士 `object-separator` 可选点或连字符，并同步题注、引用和清单。
硕士 `synthesized-superscripts` 统一合成上标的尺寸与基线（包括引用及正文显式上标），`bibliography-title`、`bibliography-title-size`、
`bibliography-title-align` 控制书目标题，条目大小仍由 `bibliography-size` 控制。
`bibliography-start-space` 单独控制书目首页的顶部留白。
各预设的外封面共用 `assets/branding/ahnu-wordmark-zh.pdf`。可用 `cover-school-image` 指定项目根目录起算的素材路径
（如 `/assets/branding/ahnu-wordmark-zh.pdf`），通过 `cover-school-image-width` 设置显示宽度，默认7cm、保持原始宽高比。
本科、生科院、硕士正式与匿名版均在外封面顶部居中显示；内封、标题页保留文字校名，评审表和B5摘要不添加校名图片。

学位论文预设从摘要开始默认显示“当前章节名＋下方横线”页眉，这是可配置的模板样式，并非安徽师范大学官方格式要求。
页眉默认10.5pt，距纸张上边缘约1.5cm，文字与横线间隔4pt，线宽0.75pt；横线与正文等宽。
`header-top` 表示页眉顶部位置，而不是正文顶部位置；正文边距仍由margin控制。
在 `config.typ` 的layout设置 `show-chapter-header: false` 可关闭。细节与验证范围见[章页眉说明](dissertation/chapter-headers.md)。

paragraph-gap是正常行距之外的额外段间距离，默认0pt。
outline-gap是目录条目之间的额外距离，默认0pt；正文与目录行距可独立设置。
硕士table-line-height控制单元格内多行文本基线，单元格padding不包含在15pt内。
部分参数只用于相应学位；字段范围和必需项以Schema中的实际定义为准。

默认一级标题和目录标题居中，二级以下标题左对齐；可分别设置chapter-align、outline-title-align和section-align。
新预设不会自动安装字体，不会改写正文或图像中的身份信息，也不代表其参数已经符合官方要求。

封面结构、页面顺序等仍由Typst渲染器负责，JSON负责已暴露的参数；特殊学院结构需要补充渲染逻辑。
修改内置“标准”参数前，应记录官方来源、年份和适用范围。旧规范、自定义样式和待核实值不可混写为官方确认值。

`journal` 为独立文档类别，默认输出article，采用自定义纸型、双栏和文末英文摘要；新增参数见[期刊说明](journal/README.md)。
统一配置的 `output: auto` 按预设选择thesis/article；summary只适用于硕士。
