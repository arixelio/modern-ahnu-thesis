<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 2024硕士论文样本预设

`master-2024` 继承 `master`，参考2024年硕士论文样本的主要版式。
这是历史样本选项，不是学校官方模板，也不证明符合现行提交要求。对应的完整样本测量记录尚未纳入仓库。

## 使用

在根目录 `config.typ` 设置：

```typst
preset: "dissertation/master-2024",
degree: auto,
heading-style: auto,
```

保留其余个人信息和正文配置，仍编译 `main.typ`。只临时切换输出时：

```sh
python3 scripts/build.py --preset dissertation/master-2024
python3 scripts/build.py --preset dissertation/master-2024 --edition review
python3 scripts/build.py --preset dissertation/master-2024 --output summary
```

默认PDF写入 `build/dissertation-master-2024-<edition>-<output>.pdf`，目录自动创建；缓存写入脚本打印的 `/tmp/codex-modern-ahnu-thesis-*` 目录。可用 `--out build/thesis.pdf` 指定其他文件名。
不自动安装工具或字体。预览模式使用现有开源字体；有合法的宋体、黑体和Times New Roman后可选严格模式。

## 已实现的样本特征

- 外封面：直接嵌入 `assets/branding/ahnu-wordmark-zh.pdf` 矢量校名，与其他预设共用，默认宽7cm；疏排学位论文名称，中英文题目分栏，专业、方向、作者、导师、日期使用带横线的信息栏。长题目自动换行。
- 内封：细边框、上部中文题目和作者、底部学校学位论文名称及完成日期。
- 编号：“第一章/1.1/1.1.1”；章首页增加顶部和标题后留白；两级目录及较小层级缩进。
- 图表和公式按章使用 `4-1` 分隔方式，交叉引用与可选清单同步；附录继续独立使用A1/B1。
- 常规数字引用沿用内置GB/T样式的上标；通过统一合成上标使数字和括号对齐。此设置也作用于正文显式 `super`；prose等其他引用形式仍由引文样式控制。
- 参考文献标题统一使用其他章的标题样式：18pt加粗居中、另起页，标题为“参考文献”，不带冒号；条目12pt。正文仍为12pt、固定20pt行距。
- 目录后、正文前输出三列缩略词对照表，内容位于 `content/abbreviations.typ`。它是普通表格，不计入图表清单；默认不进入目录。
- 页码底部居中，9pt；正文重新从1开始。
- 从摘要开始显示居中章节名与下方横线；摘要、目录、缩略词表显示各自名称，正文及参考文献、附录自动切换。详见[章页眉说明](chapter-headers.md)。

预设不预填样本的作者、导师、专业或题目，也不改变现有六章内容骨架。专业和研究方向取自本人配置；
外封面合并栏显示 `major`，请按本人要求填写该栏内容。该历史版式不单列学院、学号和独立学科栏。

## 材料开关

为接近此数据库版本的可见结构，新预设默认关闭签名页、声明占位、致谢、符号表和图表清单。
这不表示正式提交无需这些材料。可以在 `config.typ` 的 `layout` 中按要求恢复：

```typst
layout: (
  show-signature-page: true,
  show-statement-placeholder: true,
  include-acknowledgements: true,
  include-symbols: true,
  include-object-lists: true,
  abbreviations-outlined: true,
),
```

正式版若在 `dissertation(...)` 显式传入 `declaration`，即使关闭声明占位也会输出该内容。
匿名版仍强制不输出签名、声明、致谢及配置身份；自由正文、缩略词表和图像中的身份信息仍需作者检查。
原有 `master` 的这些材料与默认版式保持原行为。

## 保留的差异

书法校名使用独立提供的PDF素材，没有从论文样本截取校名、知网水印或个人信息。
该素材已单独排除在Git的PDF忽略规则之外，复制项目时须一并保留。可通过 `cover-school-image` 和
`cover-school-image-width` 更改素材路径与显示宽度；原始PDF未作修改。内封日期按 `completion-date` 原样显示，
如需样本中文日期可设置为 `"二〇二四年五月"`，不从任意日期字符串自动猜测和转换。

前置页码从中文摘要I开始连续编号，不复刻样本I、III、V等跳号；封面、内封不显示页码。
页眉采用统一的可配置章标题样式，不复现样本中仅部分页面出现的横线。
没有复刻样本参考文献中的著录瑕疵。
章节垂直位置以相同字号和样本测量为依据作近似校准，字体替代、长标题和正文内容仍会改变分页。

B5详细摘要复用原master输出流程；它不是从94页样本自动生成的摘要。切换预设也不会自动补足正文、摘要字数或真实参考文献。

## 验证

`python3 scripts/verify.py` 覆盖原有预设回归，以及新预设正式、匿名和摘要输出。
长内容夹具验证题目换行、摘要和缩略词表跨页、三级编号、跨章引用与清单、附录、可选材料恢复和匿名身份过滤；
通过PDF字框核对书目标题的大小与居中位置，以及引用的上标位置。字体与官方规范适用性需另行核验。
