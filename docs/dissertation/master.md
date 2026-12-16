<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 学术硕士论文

目标：安徽师范大学**全校学术硕士通用基础**。版本0.6.0。
学院、专业、授予学位类别和研究方向均按本人培养方案填写，不从示例主题推断。
专业硕士的双导师、成果类型等额外要求及博士格式尚未完整适配。
另有独立的[2024历史样本预设](master-2024.md)，支持样本式封面、内封及混合编号，不替代此通用基础。

## 配置与入口

- [config.typ](../../config.typ)：选择 `preset: "dissertation/master"`、`degree: auto`；先参考 [配置示例](config.typ) 填写本学位论文需要的信息。
- [main.typ](../../main.typ)：统一编译入口，直接组织共用摘要、正文及后置材料。
- 在统一配置设置 `output: "summary"` 输出B5详细摘要；仍编译同一个主文件。
- 本地构建PDF统一输出到 `build/`，被Git忽略，不随模板仓库复制。

统一接口位于 `template/dissertation.typ`；硕士排版由 `template/components/dissertation/` 的职责组件实现，公共样式和编号分别在 `template/common.typ`、`template/components/dissertation/objects.typ`，预设加载与配置解析分别在 `template/presets.typ`、`template/config.typ`。
学士与硕士共用根目录的 `main.typ` 和 `config.typ`；正文、数据及书目分别位于根目录的 `content/`、`data/` 和 `references.bib`。

```sh
# Build the master preset; --edition overrides the saved edition.
python3 scripts/build.py --preset dissertation/master
python3 scripts/build.py --preset dissertation/master --edition final
python3 scripts/build.py --preset dissertation/master --edition review
python3 scripts/build.py --preset dissertation/master --output summary

# Use strict mode after providing the required licensed fonts.
python3 scripts/build.py --preset dissertation/master --font-mode strict
```

默认PDF位于 `build/<category>-<preset>-<edition>-<output>.pdf`，目录自动创建。
缓存及临时文件位于新建的 `/tmp/codex-modern-ahnu-thesis-*`，脚本打印实际位置。
用 `--out` 指定输出路径，例如：

```sh
python3 scripts/build.py --preset dissertation/master --edition review --out build/review.pdf
```

不使用Python也可直接编译：

```sh
mkdir -p build
typst compile --root . --font-path fonts --input preset=dissertation/master main.typ build/master-final-thesis.pdf
typst compile --root . --font-path fonts --input preset=dissertation/master --input edition=review main.typ build/master-review-thesis.pdf
typst compile --root . --font-path fonts --input preset=dissertation/master --input output=summary main.typ build/master-final-summary.pdf
```

严格模式直接调用Typst时，需在核验字体后传入 `--input font-mode=strict --input fonts-confirmed=true`。
该确认本身不能检测字体；本地构建脚本会先检查家族是否存在。
硕士默认严格字体为SimSun、SimHei、Times New Roman；自定义字体角色后，构建检查随实际需要变化。
预览模式使用Noto衬线/无衬线与Libertinus，数学使用Typst内置字体。

## 网页版

上传项目并保持目录结构。所有输出均选择 `main.typ`；
在 `config.typ` 设置 `preset: "dissertation/master"`、`degree: auto`，并选择 `edition: "final"` 或 `"review"`。
详细摘要将 `output` 改为 `"summary"`，主文件保持不变。不需要外部Typst包或Python。
上传有权使用的字体并核验诊断后，才可设置严格模式及 `fonts-confirmed: true`。
网页版的编译器版本与字体可用性需在目标项目中核对。

## 正式版结构

封面、标题页、答辩签名页、声明授权内容入口、中英文摘要、目录、正文、致谢、
符号表、插图表、表格清单、参考文献、附录。

声明授权页是尚待官方附件确认的附加入口，**不是学校声明原文**，位置也未核准。
示例默认显示“待补入官方文本”页，确保未决项可见。
取得官方原文后，在 `main.typ` 的 `dissertation(...)` 调用中以 `declaration: [...]` 传入；
若不需要占位页，在统一配置的 `layout` 中设置 `show-statement-placeholder: false`。
签名页的空白委员行只是重排示例，可在 `committee` 配置真实委员；匿名版不读取这些字段。

目录之前的摘要使用罗马页码，正文重新从1开始，是当前模板选择。
章节默认换页，章标题小二18pt宋体加粗，节标题四号14pt黑体；
正文小四12pt宋体，图表题五号10.5pt加粗。
普通正文20pt、表内多行文本15pt基线间距已实际测量验证。
从摘要开始显示当前章节名加0.75pt横线页眉，章首页和续页相同；这是可配置的模板样式，见[章页眉说明](chapter-headers.md)。
三级标题、页码分段、章换页和引用标准等尚待官方2025样式确认。
排版数据位于presets/dissertation/master.json，可继承为学院或个人JSON预设，见 [预设说明](../presets.md)。

图、表及公式按章编号，附录A/B独立编号。插图表与表格清单自动收录，包括附录图表；
符号表是普通表格，不自行进入表格清单。交叉引用和清单页码取自目标位置。

PDF按阅读顺序生成，不添加印刷拼版或奇偶空白页。规范要求正文双面、前置材料单面时，
应按最终PDF实际页码分段打印；B5摘要单面另印。字体和内容变化后分页会改变，勿固定套用示例页段。

## 匿名送审版

依2026年下半年通知实现，保留专业名称及论文内容，去掉配置中的作者、学号、导师、
英文作者、授予学位日期，以及签名、声明授权、致谢页面；PDF作者元数据留空。
自定义 `declaration` 和 `acknowledgements` 内容在review模式不输出。
示例不含科研成果页；若自行新增此类材料，应同时设置匿名条件。

正文、参考文献、符号表、图表清单及必要附录继续保留。
学校通知列出的送审内容是本批次依据，不据此断言所有年份都沿用相同规则。
模板**不会自动改写正文或图像**：仍须检查自引、项目编号、机构、联系方式、图中标签、
扫描件签名等身份线索。自行修改PDF元数据或添加新内容后也需重新检查。
默认示例中对“致谢”等结构名称的说明不是实际致谢页，review模式已删除该页和目录项。

## 独立详细摘要

`content/summary.typ` 为独立正文，复用同一个硕士题目和身份配置。
该文件提供目的、方法、结果、结论的填写提示；请按学院要求撰写，当前占位内容不满足正式摘要字数要求。
输出采用ISO B5（176×250mm）、单栏、同样的正文与页边距参数，页数随实际内容变化。
学校只标明B5，ISO与JIS纸型的具体选择仍需确认；如有另行指定，须调整纸型。
主论文与独立摘要的身份信息自动共用，详细摘要正文仍需作者随研究结果手动维护。

## 证据与限制

硕士规范逐项核对表尚未纳入仓库；提交前需核对适用通知与正式格式附件。
章节骨架、图表和公式仅为语法示例，不能作为满足硕士工作量、学术水平或字数的证明。
书目为明确标注的虚构占位条目，必须替换为真实引用；数量不代表学校要求。写作位置见[写作指南](../writing.md)。
代码沿用GPL-3.0-or-later，原创示例与文档沿用CC BY-NC-SA 4.0。
