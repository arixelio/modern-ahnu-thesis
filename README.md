<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# modern-ahnu-thesis

安徽师范大学全校学士与学术硕士论文通用基础模板，版本 **0.6.0**。
**JSON管理排版预设，Typst负责渲染**；一份配置、一份正文、一个编译入口。
Typst 0.15.1本地实测，无外部Typst包依赖。

| 文件 | 用途 |
| --- | --- |
| [config.typ](config.typ) | 选择预设，填写个人信息与输出类型 |
| [paper.typ](paper.typ) | 组织共用摘要、正文、文献与附录 |
| [main.typ](main.typ) | 本地及网页版唯一主文件 |
| [presets/](presets/) | 带name、来源和备注的JSON排版数据 |

## 选择预设

在config.typ的settings中修改preset，degree保持auto：

```typst
  preset: "master",   // bachelor / master / life-sciences / 自定义JSON路径
  degree: auto,       // 从预设取得学位，避免两个选择互相冲突
  edition: "final",   // review：硕士匿名版
  output: "thesis",   // summary：硕士B5详细摘要
```

也可将preset保留auto，只改degree为bachelor/master；两者均为auto时默认学士。
若显式degree与预设学位不同，会报错，不混用两套格式。
学院、专业、研究方向和授予学位名称单独填写，不从预设名称推断。

| ID | name | 适用范围 |
| --- | --- | --- |
| [bachelor](presets/bachelor.json) | AHNU Bachelor Thesis (General Base) | 本科基础，目录和正文默认20pt |
| [master](presets/master.json) | AHNU Master Thesis (University Base) | 学术硕士，正文20pt、表内15pt |
| [life-sciences](presets/life-sciences.json) | Life Sciences Bachelor Thesis (College Override) | 继承bachelor，开启四页封面套件 |

名称是便于选择的标签，不代表所有参数已获学校核准。来源和未决项保存在JSON的sources、notes中。

## 编译

已有Typst和Python 3时运行：

```sh
python3 scripts/build.py
python3 scripts/build.py --list-presets
python3 scripts/build.py --preset master
python3 scripts/build.py --preset master --edition review
python3 scripts/build.py --preset master --output summary
python3 scripts/build.py --preset docs/custom-preset.json
```

脚本显示所选预设的name，核验实际字体后编译。默认PDF和缓存写入新建的
`/tmp/codex-modern-ahnu-thesis-*`；`--out`指定已有目录中的PDF路径，`--font-mode strict`选择严格字体模式。
脚本不会安装工具、依赖或字体。新增presets/*.json后，列表和选择均自动生效，不需修改Python。

不使用Python：`typst compile --root . --font-path fonts main.typ /tmp/ahnu.pdf`。
也可添加 `--input preset=master`。网页版上传完整项目，选择main.typ并修改同一份配置即可。
本次未实际登录网页版验证。

## 自定义JSON

可编辑内置文件，也可从[自定义示例](docs/custom-preset.json)开始，在项目内保存自己的JSON：

```json
{
  "name": "My Master Layout",
  "extends": "master",
  "layout": {
    "margin": {"left": "3.2cm"},
    "body-line-height": "22pt",
    "outline-line-height": "22pt"
  }
}
```

设置 `preset: "my-preset.json"` 即可读取项目根目录的文件。
继承采用深度合并，只改左边距不会丢失其余边距或字体。合并顺序为父预设、子JSON、config.typ中的layout。
原生Typst覆盖仍可使用，例如 `layout: (margin: (top: 3cm))`。

主要参数涵盖纸型、边距、字体、字号、行距、缩进、段距、目录、标题对齐与间隔、
图表标题位置、公式间隔、页码、封面字号及B5摘要。
JSON Schema提供编辑器补全，Typst同时检查字段、类型、单位、学位及循环继承。
尺寸使用明确单位；不通过eval执行JSON字符串。完整格式见[预设说明](docs/presets.md)。

## 内容与规范状态

正文位于content/，模拟数据及矢量图位于data/，书目为references.bib；微生物主题只是写作示例。
B5摘要为content/summary.typ，须随主论文结果手动维护。示例未达到所有专业的字数要求。

字体家族与预览字体写在JSON中，字体文件自行合法提供到fonts/；详见[字体说明](fonts/README.md)。
预览字体不证明格式合规，网页版严格模式需核验字体后才能设置fonts-confirmed。

这不是学校官方模板，也不表示所有学院特殊体例、博士或专硕格式已经适配。
**2027届本科要求GB/T 7714—2025，当前演示仍使用2015样式，尚待适配。**
[全校范围](docs/schoolwide.md) · [规范核对表](docs/compliance.md) · [硕士核对表](docs/master-compliance.md) · [来源](docs/sources.md)

[学士预览](examples/bachelor.pdf) · [硕士正式版](examples/master.pdf) · [硕士匿名版](examples/review.pdf) · [B5摘要](examples/summary.pdf)
运行 `python3 scripts/verify.py` 验证预设、继承、自定义、匿名、编号与行距，见[验证记录](docs/validation.md)。

代码和预设 **GPL-3.0-or-later**；原创示例与文档 **CC BY-NC-SA 4.0**，见[LICENSE](LICENSE)。
项目不分发私人论文、签名或未获授权字体，不自动安装依赖；语言运行时应使用mise管理。
