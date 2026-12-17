# 张宇 2025 三册 LaTeX 源码（原版式）

直接用 [高数 584 页](dist/高等数学18讲.pdf)、[线代 177 页](dist/线性代数9讲.pdf)、[概率 142 页](dist/概率论与数理统计9讲.pdf)。高数、线代、概率的入口分别是 calculus/main.tex、linear/main.tex、probability/main.tex。各册按原印页拆分 pages/；前页、图和卷内样式随各册，公共类与字库在 shared/。附录与正文连续排版，不拷贝原扫描或历史工程。

## 编译

本包可移动，不依赖旧 E 盘项目或 general-book。保留原印版所需的本机系统字体（Windows 的华文行楷等）及 XeLaTeX。PowerShell 从本目录执行：

    .\build.ps1 -Book calculus
    .\build.ps1 -Book linear
    .\build.ps1 -Book all

-Book 接受 calculus、linear、probability 或 all。启动器仅设置相对 TEXINPUTS，并直接运行 XeLaTeX 三遍；可照启动器给出的各册工作目录直接执行本机 XeLaTeX，或让 latexmk 调用 XeLaTeX，不需要 Python。输出到新建的 编译输出，不覆盖 dist；高数的编译结果名为 高等数学18讲.pdf。

## 编译做题本

    .\build.ps1 -Book calculus -Mode workbook
    .\build.ps1 -Book all -Mode workbook

省略 -Mode 时照常编译普通版。做题本保留原封面、原版式的章节目录、讲标题与例题题标，只收录题干、选项和必要题图，不含答案、解析或提示。正文留白供手写，通常短题每页三道、常规题每页两道；长题、必要续题及章末可例外。不加答题横线，也不另印题目索引，题号可用 PDF 书签查找。

可直接阅读三个题本：[高等数学18讲-做题本（790 题，416 页）](dist/高等数学18讲-做题本.pdf)、[线性代数9讲-做题本（151 题，75 页）](dist/线性代数9讲-做题本.pdf)、[概率论与数理统计9讲-做题本（138 题，73 页）](dist/概率论与数理统计9讲-做题本.pdf)。批量编译会在三册都成功后才提交该次做题本输出，普通 PDF 不作覆盖。

也可阅读 [ExBookie](https://github.com/ExBook/ExBookie) 作做题本排版参考；本包不依赖 ExBookie，不承诺接口互通。

## 核验

三册都从本包单独编译三遍。903 页的画面（108 dpi）、文字、纸幅、书签和命名目的地与迁移前冻结版无差，线代和概率成品字节保持原签。高数在印 233 页源将真实图引分为两个可点片段，修掉它跨页时串到页码和页眉的链接；纯 XeLaTeX 即生效，不需 PDF 后处理。第 243 物理页不再有跳错的页码按钮，两个真图引和目录回链都保留。整套没有引向外部文件的 PDF 链接。完整编译历史和签名旧本保留在原项目。

## 许可证

本项目贡献者原创的构建脚本、LaTeX 排版代码和项目文档采用 [MIT 许可证](LICENSE)。
原书的正文、题目、图表、封面及其他第三方素材仍适用各自的权利声明。`dist/` 和 GitHub Releases 中的成品 PDF 不在本项目的 MIT 授权范围内。
