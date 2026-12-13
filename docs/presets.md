<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# JSON预设

JSON文件是排版参数的唯一默认数据源；模板中不再维护另一份Typst预设字典。
内置预设为presets/bachelor.json、master.json、life-sciences.json。

## 格式

| 字段 | 含义 |
| --- | --- |
| name | 必填、非空名称，构建时显示 |
| layout | 必填排版参数对象；继承时可以为空对象 |
| degree | bachelor/master；根预设必需，子预设可继承 |
| extends | 可选父预设ID或项目根目录起算的JSON路径 |
| schema-version | 可选，当前支持1 |
| sources / notes | 可选字符串数组，记录依据与未决项；继承时累积 |
| $schema | 可选编辑器Schema路径，不用于执行代码或联网下载 |

[Schema](../presets/schema.json)既提供编辑器补全，也作为Typst字段和类型校验的数据源。
校验覆盖当前格式所用的必填字段、类型、枚举、单位、范围及有效继承，不是任意JSON Schema的通用执行器。
JSON不允许注释，需要说明时使用notes。

## 选择和继承

preset为bachelor等ID时读取 `/presets/ID.json`；以.json结尾时按项目根目录路径读取，
例如 `docs/custom-preset.json` 或 `/presets/my.json`。
extends采用相同规则，**不是相对于子文件的路径**。常用写法是 `"extends": "master"`。

父子必须属于同一学位，循环引用或超过16层的继承会报错。
对象递归合并，标量和数组整体替换；来源和说明额外累积。
最后应用config.typ中的layout覆盖，原生Typst尺寸和JSON尺寸字符串均可使用。
学院、专业、作者、授予学位类别属于个人信息，不允许写入layout，以免预设悄悄替换身份字段。

将新JSON放入presets/，`python3 scripts/build.py --list-presets`自动显示文件名ID及name。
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
| 封面 | document-label、cover-school/degree/title-size；硕士另有cover-title-en-size |
| 页面开关 | include-forms仅本科；include-symbols两种学位；chapter-new-page、show-statement-placeholder仅硕士 |

paragraph-gap是正常行距之外的额外段间距离，默认0pt。
outline-gap是目录条目之间的额外距离，默认0pt；正文与目录行距可独立设置。
硕士table-line-height控制单元格内多行文本基线，单元格padding不包含在15pt内。
部分参数只用于相应学位；字段范围和必需项以Schema中的实际定义为准。

默认一级标题和目录标题居中，二级以下标题左对齐；可分别设置chapter-align、outline-title-align和section-align。
新预设不会自动安装字体，不会改写正文或图像中的身份信息，也不代表其参数已经符合官方要求。

封面结构、页面顺序等仍由Typst渲染器负责，JSON负责已暴露的参数；特殊学院结构需要补充渲染逻辑。
修改内置“标准”参数前，应记录官方来源、年份和适用范围。旧规范、用户偏好和待核实值不可混写为官方确认值。
