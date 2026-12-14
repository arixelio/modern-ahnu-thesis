// SPDX-License-Identifier: CC-BY-NC-SA-4.0
#import "../../template/thesis.typ": three-line-table
= 研究结果 <chap-results>
== 图片与图注
待填写：展示结果，并在正文解释图中的信息。

#figure(
  image("../data/example.svg", width: 85%, alt: "语法示例：输入、分析、输出三个步骤"),
  caption: [流程图语法示例，请替换为研究图件],
) <fig-workflow>

用@fig-workflow 引用图片。外部图片路径相对于当前章节文件。

== 表格与数据
待填写：说明表格所用指标、单位、精度及数据来源。

// csv() returns rows of strings; skip the first row containing column names.
#let rows = csv("../data/example.csv").slice(1)
#figure(
  three-line-table(
    columns: (1fr, 1fr, 1fr),
    header: ([项目], [数值], [单位]),
    ..rows.flatten(),
  ),
  caption: [CSV 与三线表语法示例，数值不代表研究结果],
) <tab-example>

用@tab-example 引用表格。修改 `thesis/data/example.csv` 可更新这里的示例数据。
