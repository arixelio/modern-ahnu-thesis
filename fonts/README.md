<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 字体

本目录不附带字体，不执行下载或安装。可将自己有权使用的字体放在这里；
字体文件已被 `.gitignore` 排除，发布前也请人工核对。

- 默认学士严格模式：SimSun、FangSong、SimHei、Times New Roman；默认硕士不要求FangSong；字体角色覆盖后按实际用途检查。
- 预览模式默认：Noto Serif CJK SC、Noto Sans CJK SC、Libertinus Serif。
- 数学使用 Typst 自带的 New Computer Modern Math。
- journal预览与严格模式均采用方正书宋、黑体、仿宋、楷体GBK完整字体；预览西文用Nimbus Roman，严格模式用Times New Roman。字体文件需自行放入本目录，见[期刊预设说明](../docs/journal.md)。

期刊中文字体的文件名与已核对的内部家族名：

| 文件 | 家族名 |
| --- | --- |
| 方正书宋_GBK.TTF | FZShuSong-Z01 |
| 方正黑体_GBK.TTF | FZHei-B01 |
| 方正仿宋_GBK.TTF | FZFangSong-Z02 |
| 方正楷体_GBK.TTF | FZKai-Z03 |

字体名称在所选预设JSON的 `fonts` / `preview-fonts` 中调整，也可通过config.typ的layout局部覆盖。可运行 `typst fonts --font-path fonts` 查询字体内部家族名称，
文件名不能代替内部名称。Noto 的字形不能视为仿宋或宋体的精确替代。

VS Code / Code OSS 的 Tinymist 预览和导出通过项目的 `.vscode/settings.json`
读取 `${workspaceFolder}/fonts`。首次添加字体或修改搜索路径后，执行
`Developer: Reload Window`（开发人员：重新加载窗口），再重新预览或导出。
直接调用 Typst CLI 时仍须传入 `--font-path fonts`；只把文件放进目录不会自动加载。

本地 `python3 scripts/build.py --font-mode strict` 会先检查配置中的家族是否可用。
网页版请上传字体，检查编译器字体诊断并目视核验，然后在 `config.typ` 设置
`font-mode: "strict"`、`fonts-confirmed: true`。
Typst 源码无法自行枚举全部字体，所以网页版的确认是人工声明，不是自动检测结果。
