<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 学位论文

本科与硕士共用 `template/dissertation.typ` 入口，版式差异由预设参数和职责组件共同实现。
不会为每个学院或预设创建独立的整篇模板文件。与 journal 共用正文目录、数据和书目。

| 预设 ID | 用途 |
| --- | --- |
| `dissertation/bachelor` | 本科通用基础 |
| `dissertation/life-sciences` | 继承本科基础，增加学院评审表 |
| `dissertation/master` | 硕士通用基础，支持正式版、匿名版与 B5 详细摘要 |
| `dissertation/master-2024` | 继承硕士基础，选择历史样本的封面及其他排版规则 |

根配置只填写当前论文所需信息，参照 [配置规则](../configuration.md) 和
[完整填写示例](config.typ)。本科使用时删除硕士专属信息，硕士使用时无需保留论文字数、英文学院等本科字段。
示例不自动参与构建；复制后请填写自己的信息。

- [全校与学院扩展](schoolwide.md)
- [硕士使用说明](master.md)
- [2024 历史样本](master-2024.md)
- [章页眉](chapter-headers.md)
- [提交前核对](compliance.md)
- [预设格式与继承](../presets.md)

入口保留本科、硕士各自的页面顺序；封面、表单、摘要、正文样式、页眉、编号与详细摘要
分布在 `template/components/dissertation/`。同一种组件可供多个预设复用。
