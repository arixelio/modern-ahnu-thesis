// SPDX-License-Identifier: CC-BY-NC-SA-4.0
#import "../template/common.typ": three-line-table
// Do not wrap this in a figure, so the symbol table stays out of the list of tables.
#three-line-table(columns: (1fr, 2fr, 1fr), header: ([符号], [意义], [单位]),
  [$X$], [扣除空白后的模拟光密度], [无量纲],
  [$t$], [观测时刻], [h],
  [$mu$], [区间表观比生长速率], [$h^(-1)$],
  [$s$], [样本标准差], [无量纲],
  [$n$], [模拟重复数], [无量纲],
)
