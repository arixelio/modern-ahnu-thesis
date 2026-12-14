<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 字体

本目录不附带字体，不执行下载或安装。可将自己有权使用的字体放在这里；
字体文件已被 `.gitignore` 排除，发布前也请人工核对。

- 默认学士严格模式：SimSun、FangSong、SimHei、Times New Roman；默认硕士不要求FangSong；字体角色覆盖后按实际用途检查。
- 预览模式默认：Noto Serif CJK SC、Noto Sans CJK SC、Libertinus Serif。
- 数学使用 Typst 自带的 New Computer Modern Math。
- journal预览采用Noto与Nimbus Roman；严格模式有song/hei/fang/kai/latin五个角色，方正候选家族名须按实际完整字体核对，见[期刊预设说明](../docs/journal.md)。

字体名称在所选预设JSON的 `fonts` / `preview-fonts` 中调整，也可通过config.typ的layout局部覆盖。可运行 `typst fonts --font-path fonts` 查询字体内部家族名称，
文件名不能代替内部名称。Noto 的字形不能视为仿宋或宋体的精确替代。

本地 `python3 scripts/build.py --font-mode strict` 会先检查配置中的家族是否可用。
网页版请上传字体，检查编译器字体诊断并目视核验，然后在 `config.typ` 设置
`font-mode: "strict"`、`fonts-confirmed: true`。
Typst 源码无法自行枚举全部字体，所以网页版的确认是人工声明，不是自动检测结果。
