// SPDX-License-Identifier: CC-BY-NC-SA-4.0
#import "../../template/thesis.typ": appendix, three-line-table
// Each appendix(...) call creates the next letter and resets object numbering.
#appendix[补充材料][
  待填写：放置不适合在正文展开的推导、问卷、数据字典或实现细节。

  #figure(
    three-line-table(columns: (1fr, 2fr), header: ([字段], [说明]),
      [item], [示例项目名称], [value], [仅演示 CSV 读取的占位数值],
      [unit], [数值的单位]),
    caption: [附录表格语法示例],
  ) <tab-appendix>

  附录编号示例见@tab-appendix；公式也独立编号：
  $ s^2 = frac(1, n - 1) sum_(i=1)^n (x_i - overline(x))^2 $ <eq-appendix>
  用@eq-appendix 引用附录中的公式。
]
