# 张宇强化36讲（2025）三册 LaTeX 源码

> **最新修正版 [v2025.0.3](https://github.com/ai-npee/zhangyu36-25/releases/tag/v2025.0.3)**：已更正信息页 QQ 群邀请链接及二维码，其他内容保持原样。旧 Release 保留。

高等数学、线性代数、概率论与数理统计三册沿用原刊版式。LaTeX 正文按原印页组织，各册自带前置页、图和卷内样式，公共样式和字体在 `shared/`。原扫描、旧工程与未发布的校样不在此项目内。

## PDF 下载

在 [v2025.0.3 Release](https://github.com/ai-npee/zhangyu36-25/releases/tag/v2025.0.3) 下载六册与 SHA-256 校验清单。[v2025.0.1](https://github.com/ai-npee/zhangyu36-25/releases/tag/v2025.0.1) 与 [v2025.0.0](https://github.com/ai-npee/zhangyu36-25/releases/tag/v2025.0.0) 的历史发布均保留。「开源信息与交流」位于各册真实外封之后（物理第 2 页），在原内封、目录或献词之前。相对上一版只移动这一页，并让编号讲标题（以及使用同类云纹的线代附录标题）共用代前言的蓝色矢量云纹；原文字、纸幅、逻辑页码、目录与跳转语义不变。

| 分册 | 普通版 | 做题本 |
| --- | --- | --- |
| 高等数学 | [585 页](https://github.com/ai-npee/zhangyu36-25/releases/download/v2025.0.3/book-calculus.pdf) | [790 题 · 417 页](https://github.com/ai-npee/zhangyu36-25/releases/download/v2025.0.3/workbook-calculus.pdf) |
| 线性代数 | [178 页](https://github.com/ai-npee/zhangyu36-25/releases/download/v2025.0.3/book-linear-algebra.pdf) | [151 题 · 76 页](https://github.com/ai-npee/zhangyu36-25/releases/download/v2025.0.3/workbook-linear-algebra.pdf) |
| 概率论与数理统计 | [143 页](https://github.com/ai-npee/zhangyu36-25/releases/download/v2025.0.3/book-probability.pdf) | [138 题 · 74 页](https://github.com/ai-npee/zhangyu36-25/releases/download/v2025.0.3/workbook-probability.pdf) |

本机产物使用 `张宇强化36讲 XXX分册.pdf`；题本同名加 `[做题本] ` 前缀。Release 使用相同的中文显示名称，下载链接中的技术文件名为 ASCII。`PDF-SHA256.txt` 记录中文本机名称；[SHA256SUMS.txt](https://github.com/ai-npee/zhangyu36-25/releases/download/v2025.0.3/SHA256SUMS.txt) 按 Release 下载名校验。

## 一键编译

需要 XeLaTeX、PowerShell，以及各册原版式使用的字体（Windows 的华文行楷等）。`calculus/main.tex`、`linear/main.tex`、`probability/main.tex` 为各册普通版入口，相应的 `workbook.tex` 为做题本入口。

```powershell
.\build.ps1 -Mode book -Book all
.\build.ps1 -Mode workbook -Book all
```

`-Book` 可改为 `calculus`、`linear` 或 `probability`。省略 `-Mode` 默认为 `book`。启动器设置相对 `TEXINPUTS`、独立运行三遍 XeLaTeX，在 `编译输出/` 中新建一批产物，不覆盖 `dist/`，无需 Python 或原项目路径。公共 `shared/latex/zy36-book-info.sty` 管理信息页和本仓链接，二维码是内置矢量图，不需要联网生成。

做题本沿用普通版封面、目录、讲标题和例题题标，仅收录题干、选项与必要题图，不含答案、解析或提示。短题通常每页三题，常规题两题，长题和章末可例外。不加答题横线，也不另印题目索引，题目由 PDF 书签查找。题本版式可参考 [ExBookie](https://github.com/ExBook/ExBookie)，但本项目不依赖它。

## 许可证

本项目贡献者原创的构建脚本、LaTeX 排版代码和项目文档采用 [MIT 许可证](LICENSE)。
原书的正文、题目、图表、封面及其他第三方素材仍适用各自的权利声明。`dist/` 和 GitHub Releases 中的成品 PDF 不在本项目的 MIT 授权范围内。
