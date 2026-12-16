<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 配置当前论文

根目录 `config.typ` 只保存当前论文的信息。选择预设后，按启用的页面填写所需字段；
无关字段可以直接省略，不需要保留其他预设的配置，也不必列出所有 `auto`。
模板不会自动补入示例作者、示例导师、卷期或 DOI。

| 层次 | 职责 |
| --- | --- |
| `config.typ` | 当前预设、论文信息、编译选项及少量个人排版覆盖 |
| `presets/dissertation/`、`presets/journal/` | 排版默认值与继承，不保存个人身份或出版信息 |
| `template/config.typ`、`template/metadata.typ` | 合并、可选字段默认值、自动推导及按功能校验 |

## 选择类别

- [Dissertation](dissertation/README.md)：本科、学院扩展、硕士及历史样本。
- [Journal](journal/README.md)：完整期刊版与精简文章版。

当前默认是 `journal/journal-lite`。切换到学位论文或完整 journal 时，
先按对应文档填写所需信息。只修改预设名称不会产生新类别所需的身份或出版信息；
缺失时会报出 `Missing required field for the active preset/output: ...` 以及字段名。
命令行 `--preset` 也遵循相同规则。

完整填写示例分别是 [学位论文配置](dissertation/config.typ) 和 [journal 配置](journal/config.typ)。
可复制其中需要的字段到根配置。也可以将示例作为根配置的起点；其绝对项目路径导入
`/template/config.typ` 在项目根目录编译时有效。请替换示例值，并删除当前论文不需要的项目。
这些文件只用于说明填写方式，不会自动导入根配置或参与类别切换。

## 最小 journal-lite 配置

```typst
#import "template/config.typ": configure
#let settings = (
  preset: "journal/journal-lite",
  title: "论文中文题目",
  title-en: "Article Title",
  author: "作者",
  author-en: "Author",
  journal: (
    affiliation: [作者单位],
    affiliation-en: [Affiliation],
  ),
)
#let config = configure(settings)
```

无需填写学号、导师、卷期、DOI 或收稿日期。默认起始页码是 1，字体模式是 preview。
关闭英文信息（`layout: (english-placement: "none")`）后，也不要求英文标题、英文作者和英文单位。

## 学位论文必填信息

| 输出 | 必填字段 |
| --- | --- |
| 本科（含学院扩展） | `title`、`title-en`、`author`、`author-en`、`student-id`、`college`、`college-en`、`major`、`supervisor`、`supervisor-title`、`word-count`、`date` |
| 硕士通用正式版 | `title`、`title-en`、`author`、`author-en`、`student-id`、`college`、`discipline`、`major`、`direction`、`classification`、`supervisor`、`supervisor-title`、`submission-date`、`completion-date`、`award-date` |
| 硕士历史样本正式版 | `title`、`title-en`、`author`、`major`、`direction`、`classification`、`supervisor`、`supervisor-title`、`submission-date`、`completion-date`、`award-date` |
| 硕士匿名版 | 对应硕士版式的非身份必填项；不要求作者、英文作者、学号、导师及学位授予日期 |
| B5详细摘要正式版 | `title`、`author`、`college` |
| B5详细摘要匿名版 | `title` |

`submission-date` 和 `completion-date` 省略时继承 `date`，因此也可只填写 `date`。
`degree-name` 默认按预设学位显示学士或硕士，可覆盖为准确的授予学位名称。
`committee` 默认为空数组，签名表保留空白供填写；正文、摘要、致谢等仍在 `content/` 编辑。

## 完整 journal 的条件字段

- 刊物页眉启用时：`journal.name`、`name-en`、`volume`、`issue`、`year`、`month`、`date-en`。
- 出版信息启用时：`journal.doi`、`article-id`、`classification`；`document-code` 默认 A。
- 自动生成中英文引用时：对应刊名、标题、作者，以及 `year`、`volume`、`issue`。
- 首页注启用时：`journal.received-date`、`author-note`；基金内容可省略。
- 英文信息启用时：`title-en`、英文作者、`journal.affiliation-en`；设置 `journal.authors-en` 时不要求 `author-en`。
- `journal.editor`、`funding`、`funding-en`、`qr-image` 可省略；编辑字段为空时不显示编辑署名。

字段以 `journal: (...)` 字典形式填写。禁用某个功能后，不再要求仅用于该功能的信息。
`first-page` 必须为正整数，`last-page` 默认自动推导，也可指定不小于起始页码的整数。

## 可选控制项

`edition` 默认 final；`output` 默认 auto，按预设选择 thesis/article；
`font-mode` 默认 preview；`heading-style` 默认跟随预设；`layout` 默认为空覆盖。
硕士可设置 `edition: "review"` 或 `output: "summary"`。
字体校验仍由构建脚本执行，模板不会安装字体或软件。
