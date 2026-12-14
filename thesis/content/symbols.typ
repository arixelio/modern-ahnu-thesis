// SPDX-License-Identifier: CC-BY-NC-SA-4.0
#import "../../template/thesis.typ": three-line-table
// Keep this as a plain table so it does not enter the list of tables.
// Remove unused symbols and add those actually used in the manuscript.
#three-line-table(columns: (1fr, 2fr, 1fr), header: ([符号], [含义], [单位]),
  [$x_i$], [第 i 个观测值（语法示例）], [按实际填写],
  [$overline(x)$], [样本均值（语法示例）], [按实际填写],
  [$n$], [观测值个数（语法示例）], [无量纲],
)
