// SPDX-License-Identifier: CC-BY-NC-SA-4.0
#import "../template/common.typ": appendix, three-line-table
#appendix[数据字典与复核示例][
  数据文件中的 condition 为模拟条件，time_h 为时间（小时），replicate 为重复编号，od600_corrected 为已扣除空白的模拟光密度。空白扣除仅是变量定义，数据文件不包含真实仪器读数。正式研究应保留校正前后数据及转换规则。

  #figure(
    three-line-table(columns: (1fr, 1fr), header: ([字段], [含义]),
      [condition], [条件A、B、C], [time_h], [0、2、4、6、8、10、12小时],
      [replicate], [模拟重复1、2、3], [od600_corrected], [无量纲模拟响应]),
    caption: [模拟数据文件的字段说明],
  ) <tab-dictionary>
  @tab-dictionary 展示附录中的独立表号。以下公式与正文分别编号：
  $ overline(x) = frac(1, n) sum_(i=1)^n x_i $ <eq-appendix>
  按@eq-appendix 计算条件B末次观测的三个值：1.016、1.020、1.024，得到均值1.020、样本标准差0.004。建议在替换数据后先完成同样的手工抽查。
]
