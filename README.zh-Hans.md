<p align="center"><img src="docs/images/icon.png" width="128" alt="FeatherView 图标"></p>

<h1 align="center">FeatherView</h1>

<p align="center">
轻如羽毛的原生 macOS 工作区，用于阅读、预览和快速编辑。<br>
Markdown、HTML、CSV、JSON、图片、PDF、数据库、终端与浮窗笔记，内存占用仅数十 MB。
</p>

<p align="center">
<a href="https://bradzhone.com/p/featherview">官网</a> ·
<a href="https://github.com/BradZhone/FeatherView/releases/latest">下载</a> ·
<a href="docs/benchmark.zh-Hans.md">资源占用对比</a> ·
<a href="docs/architecture.zh-Hans.md">架构说明</a> ·
<a href="CHANGELOG.zh-Hans.md">更新记录</a>
</p>

<p align="center">
<a href="README.md">English</a> · <b>简体中文</b> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.de.md">Deutsch</a> · <a href="README.fr.md">Français</a> · <a href="README.es.md">Español</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.it.md">Italiano</a>
</p>

<p align="center">
<img alt="平台：macOS 12+" src="https://img.shields.io/badge/platform-macOS%2012%2B-lightgrey">
<img alt="通用二进制" src="https://img.shields.io/badge/binary-arm64%20%2B%20x86__64-lightgrey">
<img alt="无第三方依赖" src="https://img.shields.io/badge/dependencies-none-brightgreen">
<img alt="许可证：MIT" src="https://img.shields.io/badge/license-MIT-blue">
</p>

<p align="center"><img src="docs/images/zh-Hans/markdown.png" width="900" alt="Markdown 文件的源码与渲染预览并排显示"></p>

FeatherView 是一款免费、开源的 Mac 应用，集 Markdown 阅读与编辑、CSV 与 JSON 查看和轻量文本编辑于一体，支持 macOS 12 及以上版本，兼容 Apple 芯片和 Intel 机型。它与另一款名为 Featherview 的 Mac 看图应用没有关系。

## 为什么选择 FeatherView

开发环境通常已经运行着 IDE、浏览器、容器、多个终端和 AI 助手。在这之外，相当一部分工作只是**查看文件**：阅读 AI 生成的报告、核对配置、浏览日志、检查导出的 CSV。每做一件这样的事，往往都要再启动一个重量级应用。

FeatherView 在一个原生窗口中完成这些工作：

- **轻量**：内存占用约 25–70 MB，通用二进制安装包约 4 MB，大约是 Electron 编辑器的十分之一。基于 AppKit、使用 Objective-C 编写，无第三方依赖。
- **每种文件都以最合适的形式呈现**：渲染后的页面、可排序的表格、可折叠的树、图片或 PDF；需要修改时，一个快捷键即可切换到源码。
- **随叫随到**：全局快捷键可在任何应用之上唤出浮窗工作区，用来放随手的笔记和待办清单。

FeatherView 不是 IDE。它有意不提供语言服务器、调试器、Git 集成和插件系统，定位是与完整 IDE 配合使用，而非取而代之。

## 资源占用

在同一工作区、打开相同文件的条件下测量，取 3 次运行的中位数。内存为活动监视器“内存”列显示的物理占用（phys_footprint），按应用的全部进程求和。测量方法、原始数据与注意事项见 [docs/benchmark.zh-Hans.md](docs/benchmark.zh-Hans.md)。

| 场景 | FeatherView | VS Code | Zed | Chrome |
|---|---:|---:|---:|---:|
| 仅打开工作区 | **25 MB** | 536 MB | 133 MB | — |
| 打开源码、Markdown、JSON 和 2 万行 CSV | **70 MB** | 697 MB | 149 MB | — |
| 打开 50 MB 日志 | **49 MB** | 723 MB | 266 MB | — |
| 查看 AI 生成的 HTML 报告 | **98 MB** | — | — | 201 MB |
| 应用体积 | **4 MB** | 659 MB | 176 MB | 1.5 GB |

<sub>测试环境：Apple M4，16 GB，macOS 15.5。FeatherView 1.0.1；VS Code 1.107.1 与 Zed 1.27.0 使用全新配置、未安装扩展；Chrome 158。该对比反映的是“查看与简单编辑”场景下的资源开销，VS Code 与 Zed 提供的功能远多于 FeatherView。</sub>

## 亮点

### 浮窗工作区，一键唤出

<p align="center"><img src="docs/images/zh-Hans/float-demo.gif" width="900" alt="在工作中按 ⇧⌘E 唤出浮窗工作区，在预览中勾选任务，在源码中回车自动带出任务框并新增一项，然后隐藏面板"></p>

在任何应用中按 **⇧⌘E**，即可唤出一个置顶的小面板，它有自己的文件夹、文件树和标签页；再按一次（或按 Esc）即可隐藏，焦点回到原来的位置。

- 可配置多个文件夹，在面板顶部切换；标签页和窗口位置在重启后保留。
- 与主窗口一样可编辑：自动保存、⌘N 新建草稿（仅在选择位置后才保存）；文件树中可新建 / 重命名 / 移到废纸篓，拖动移动（⌥ 拷贝）、从访达拖入和 ⌘C / ⌘V。
- 每个文件可在源码与渲染视图之间切换，预览中可直接勾选任务框。
- 可选择在点击其他位置时自动隐藏；快捷键可在设置中修改。

### 编辑器分栏与真正的终端

![两栏编辑器与下方的终端面板](docs/images/zh-Hans/split.png)

编辑区和终端区分别最多支持 3 栏，每栏都有自己的标签条。把标签拖到栏的边缘即可分栏，拖到中央即可合并。⌃\` 打开运行登录 shell 的终端面板，支持真彩色、鼠标上报和输入法；终端在面板与标签页之间移动时会话保持不变。

### 数据就该按数据来看

| CSV 表格，可排序、可筛选 | JSON 源码与可折叠的树并排 |
|---|---|
| ![CSV 表格](docs/images/zh-Hans/table.png) | ![JSON 树](docs/images/zh-Hans/json.png) |

## 适用场景

- **审阅 AI 生成的内容**：HTML 报告连同样式与脚本直接渲染，Markdown 原生排版，Notebook 显示单元格与输出，生成的 CSV、JSON 以表格和树形呈现。
- **工作旁的笔记与清单**：把 Markdown 笔记文件夹放进浮窗工作区；列表回车自动延续，任务框在预览中即可勾选。
- **日志排查**：数百 MB 的文件通过内存映射即时打开，自动换行、跳转到行、查找在此规模下同样可用。
- **数据检查**：CSV、TSV、JSON Lines 显示为表格；SQLite 数据库可只读浏览和查询；JSON 与属性列表显示为树。
- **配置文件**：YAML、TOML、JSON、`.env`、Dockerfile、Shell 脚本均有语法高亮，便于快速修改。
- **内存有限的电脑**：编写和调试代码仍用 IDE，只需阅读的文件都交给 FeatherView。
## 功能

| 类别 | 功能 |
|---|---|
| 文本与代码 | 撤销与重做、查找替换、跳转到行；多光标（⌥ 点按、⌘D、⇧⌘L、按列选择）与行操作（移动、复制、删除、合并、排序、注释）；括号与引号自动补全、括号匹配；代码折叠、缩进参考线、显示空白字符；自动换行（按词断行、支持中日韩文字、保留缩进）；小地图；40 余种语言的语法高亮；自动识别并按原编码保存（UTF-8、UTF-16、GB18030、Big5、Shift-JIS、EUC-KR、Windows-1252）；保留 CRLF；显示全文与选区的字符数 |
| Markdown | 原生渲染（表格、代码、图片、徽章、Front Matter）；源码、并排、预览三种布局，滚动同步；全屏预览（⌃⌘F）；在同一标签页内跟随链接，支持后退与前进（⌃⌘← / ⌃⌘→）；预览中可勾选任务框，行首直接写 `[ ]` 也会识别；回车自动延续列表与任务框（按 Esc 撤回新带出的标记） |
| HTML | WebKit 渲染，支持脚本与本地资源；可与源码并排显示 |
| CSV、TSV、JSON Lines | 表格视图：排序、按列筛选、复制为 TSV、跳转到源码；最多 50 万行 |
| JSON、plist、Notebook | 可折叠的树，保留键的顺序，显示路径与行号；渲染 `.ipynb` 的单元格与输出 |
| 图片、SVG、PDF | 缩放（也可 ⌘ + 滚轮）与旋转；SVG 矢量渲染；PDF 缩略图、双页显示与查找 |
| Excel 与 Word | 表格视图保留格式、合并单元格、冻结窗格和工作表标签，编辑时只写回改动的单元格；Word 按页面只读显示，可“在 Pages / Word 中打开” |
| SQLite 与压缩包 | 只读浏览表、视图与结构，执行 SQL 查询；列出 zip、tar.gz、7z、rar、jar、apk、whl、deb、iso 等格式的内容，可解压打开单个文件 |
| 终端 | 在底部面板或标签页中运行登录 shell；支持 ANSI 16 色、256 色和真彩色，鼠标上报、括号粘贴、输入法；⌘ 点按可打开网址或文件路径（编译器输出的 `file:line:col` 会跳到对应行）；拖入或粘贴文件会输入带引号的路径；⌘K 清屏；在面板与标签页之间移动时会话保留 |
| 分屏 | 编辑区和终端区分别最多 3 栏，每栏有独立标签条；拖动标签即可分栏、合并或排序，不丢失文档或终端状态 |
| 浮窗工作区 | 全局快捷键（默认 ⇧⌘E），独立的文件夹、文件树、标签页与草稿；可编辑并自动保存；查找与替换、转到行、缩放；源码、预览或并排显示；支持图片、PDF 与二进制属性列表；文件树支持拖动、从访达拖入和 ⌘C / ⌘V；标签页可在浮窗与主窗口之间拖动；可选失焦自动隐藏 |
| 工作区 | 文件树随外部修改自动更新、多选与批量操作；拖动移动（⌥ 拷贝）、从访达拖入即拷贝、⌘C / ⌘V、复制副本；在终端中打开、拷贝相对路径，标签页可“在文件树中显示”；文件被其他应用重命名或移动后标签页随之更新；同名标签页显示足以区分的文件夹；拖到窗口其他位置的文件直接打开；快速打开（⌘P）可按名称，也可输入绝对路径（文件直接打开，可带 `:行`；文件夹作为工作区打开），标签页菜单可将文件所在文件夹作为工作区打开、支持正则和包含 / 排除范围的工作区搜索、未命名草稿、会话恢复、浅色 / 深色 / 跟随系统外观、自动保存 |
| 界面语言 | 英文、简体中文、繁体中文、日文、韩文、德文、法文、西班牙文、葡萄牙文（巴西）、俄文和意大利文；默认跟随系统语言，也可在设置中单独指定 |

## 安装

### Homebrew

```bash
brew tap bradzhone/tap
brew trust bradzhone/tap        # Homebrew 7 及以上版本，加载第三方 tap 前需确认一次
brew install --cask bradzhone/tap/featherview   # 使用全名：另一款同名应用 Featherview 有自己的 tap
```

### 下载安装

从 [Releases](https://github.com/BradZhone/FeatherView/releases/latest) 下载 `FeatherView-<版本>-macos-universal.zip`，该安装包可在 Apple 芯片与 Intel 芯片的 Mac 上原生运行。解压后将 **FeatherView.app** 移至“应用程序”文件夹。

本应用使用 ad-hoc 签名，未经 Apple 公证，首次启动时会被 Gatekeeper 拦截。可通过以下任一方式放行：

- 先尝试打开一次 FeatherView，然后打开“系统设置 → 隐私与安全性”，点按“仍要打开”。
- 或在终端中执行 `xattr -dr com.apple.quarantine /Applications/FeatherView.app`。
- 在 macOS 14 及更早版本中，也可以在访达中按住 Control 键点按 FeatherView 并选择“打开”；macOS 15 已取消这一方式。

### 从源码构建

需要安装 Xcode Command Line Tools（`xcode-select --install`）。

```bash
git clone https://github.com/BradZhone/FeatherView.git
cd FeatherView
make install        # 构建并安装到 /Applications；若该目录不可写，则安装到 ~/Applications
```

FeatherView 需要 macOS 12 或更高版本。可选安装 [ripgrep](https://github.com/BurntSushi/ripgrep)，以提升内容搜索速度。

## 使用

通过“文件 → 打开文件夹…”（⌘O）、将文件夹拖到程序坞图标或窗口上，或在命令行中打开工作区：

```bash
open -a FeatherView ~/projects/my-app
/Applications/FeatherView.app/Contents/MacOS/FeatherView ~/projects/my-app --open README.md --open data.csv
```

文件会以最合适的视图打开。对于 Markdown、HTML、表格和 JSON，可通过“显示 → 预览”（⇧⌘V）、“并排预览”（⌥⌘V）或“仅源码”在渲染结果与源码之间切换。

**浮窗工作区**：按 ⇧⌘E（或选择“显示 → 浮窗工作区”），然后在面板顶部选择文件夹。在主窗口中右键点按文件、文件夹或标签页，选择“在浮窗工作区中打开”或“移到浮窗工作区”即可送入浮窗，也可以把标签页从一个窗口拖到另一个窗口。浮窗在前台时，菜单栏（查找、转到行、缩放、标签页、快速打开）作用于浮窗。按 Esc 或再次按快捷键隐藏面板。

**分栏**：⌘\\ 分屏编辑器，⌃1 / ⌃2 / ⌃3 聚焦对应的栏。双击标签或按 ⌃⌘M，可让当前聚焦的栏占用大部分宽度；拖动分隔条则手动设定栏宽。

**终端**：⌃\` 显示或隐藏终端面板，⌥⌘T 新建终端，“显示 → 在此处打开终端”（或在文件、文件夹、标签页上右键“在终端中打开”）在对应文件夹中启动终端。终端获得焦点时，⌃C、⌃R、⌃G 等控制键直接传给 shell；⌘C 复制选中文字。

### 快捷键

| 操作 | 快捷键 | 操作 | 快捷键 |
|---|---|---|---|
| 打开文件夹 | ⌘O | 快速打开 | ⌘P |
| 切换工作区 | ⌃R | 在工作区中搜索 | ⇧⌘F |
| 新建文档（草稿）/ 新建文件 | ⌘N / ⌥⌘N | 查找 / 查找和替换 | ⌘F / ⌥⌘F |
| 保存 / 全部保存 | ⌘S / ⌥⌘S | 跳到行 | ⌘L |
| 关闭标签页 / 重新打开关闭的标签页 | ⌘W / ⇧⌘T | 预览 / 并排预览 | ⇧⌘V / ⌥⌘V |
| 全屏预览 | ⌃⌘F | 后退 / 前进（跟随的链接） | ⌃⌘← / ⌃⌘→ |
| 浮窗工作区（全局） | ⇧⌘E | 文件树 / 隐藏侧边栏 | ⌃⌘1 / ⌘B |
| 添加下一个匹配项 / 选择所有匹配项 | ⌘D / ⇧⌘L | 在上方 / 下方添加光标 | ⌥⌘↑ / ⌥⌘↓ |
| 上移 / 下移行 | ⌥↑ / ⌥↓ | 向上 / 向下复制行 | ⇧⌥↑ / ⇧⌥↓ |
| 删除行 | ⇧⌘K | 切换行注释 | ⌘/ |
| 折叠 / 展开 | ⌥⌘[ / ⌥⌘] | 扩大 / 缩小选区 | ⌃⇧⌘→ / ⌃⇧⌘← |
| 终端面板 | ⌃` | 新建终端 | ⌥⌘T |
| 分屏编辑器 | ⌘\ | 聚焦第 1–3 栏 | ⌃1 / ⌃2 / ⌃3 |
| 最大化当前聚焦的栏 | ⌃⌘M | 自动换行 / 小地图 | ⌥⌘Z / ⌥⌘M |
| 显示隐藏文件 | ⇧⌘. | 放大 / 缩小 / 还原 | ⌘= / ⌘- / ⌘0 |
| 作为文本 / 十六进制打开 | ⌥⌘1 / ⌥⌘2 | 设置 | ⌘, |

浮窗工作区内：⌘N 新建草稿，⇧⌘N 新建文件夹，⌘S 保存，⌥⌘S 全部保存，⌘W 关闭标签页，⇧⌘T 重新打开，⌘1…⌘9 切换到指定标签页，⌃⇥ 或 ⇧⌘] / ⇧⌘[ 切换下一个 / 上一个标签页，⌘F / ⌥⌘F 查找 / 替换，⌘L 转到行，⌘P 快速打开，⌘+ / ⌘- 缩放，⇧⌘V 切换源码 / 预览，⌥⌘V 并排显示，⌘B 侧边栏，⌘[ / ⌘] 后退 / 前进（在编辑器中为减少缩进 / 增加缩进），Esc 先关闭查找栏，再隐藏浮窗。

## 配置

**设置**（⌘,）包括：外观（浅色、深色或跟随系统）、界面语言、是否显示隐藏文件与始终隐藏的名称（如 `.git`、`.DS_Store`，支持通配符）、搜索时跳过的文件夹（如 `node_modules`）、是否遵循 `.gitignore`、自动保存、自动换行、小地图、括号与引号自动补全、Markdown 预览是否加载网络图片，以及浮窗工作区的快捷键、文件夹列表和失焦自动隐藏。

**FeatherView → 默认打开方式…** 用于选择在访达中双击时由 FeatherView 打开的文件类型；取消勾选会恢复原来的应用。安装 FeatherView 本身不会更改任何文件类型的默认应用。

**界面语言**：FeatherView 提供英文、简体中文、繁体中文、日文、韩文、德文、法文、西班牙文、葡萄牙文（巴西）、俄文和意大利文界面。首次启动时遵循“系统设置 → 通用 → 语言与地区”中的语言顺序。如需仅为 FeatherView 使用其他语言，可在“设置 → 语言”（⌘,）中选择并点按“立即重新打开”，也可在系统“语言与地区”页面的“应用程序”中添加 FeatherView；两处设置保持一致。

## 项目结构

```
src/Support   本地化、全局快捷键、分屏容器与标签拖放
src/App       应用入口、窗口、菜单、标签页与文档管理、浮窗工作区、设置
src/Editor    文本缓冲区（piece table）、编辑器视图、语法高亮
src/Files     文件树、文件夹监视、遍历与过滤、文件操作、类型识别
src/Search    工作区搜索、快速打开
src/Preview   Markdown、HTML、表格、树形与 Notebook 视图；Excel 工作簿模型
src/Viewers   图片、SVG、PDF、十六进制、SQLite、压缩包、电子表格与 Word 查看器
src/Terminal  PTY 会话、转义序列解析、字符网格、终端视图与面板
Resources     界面文字的翻译（en、zh-Hans、zh-Hant、ja、ko、de、fr、es、pt-BR、ru、it）
tests         十组测试，从逻辑与 Markdown 解析到真实窗口、终端和浮窗工作区
tools         应用图标，以及 README 截图（make screenshots）
scripts       安装、发布打包、截图、资源占用对比、本地化检查
```

设计取舍见 [docs/architecture.zh-Hans.md](docs/architecture.zh-Hans.md)；开发约定（包括如何新增或修改界面文字）见 [CONTRIBUTING.zh-Hans.md](CONTRIBUTING.zh-Hans.md)。

## 常见问题

**FeatherView 免费吗？**
免费。它以 MIT 许可证开源，无需注册账号，没有订阅或应用内购买。

**支持哪些 Mac？**
macOS 12 Monterey 及以上版本。安装包为通用二进制，在 Apple 芯片和 Intel 机型上均原生运行。

**它会上传数据吗？**
不会。没有遥测、账号和自动检查更新。唯一的网络请求是 Markdown 文件引用的网络图片（可在设置中关闭），以及你打开的 HTML 页面自身加载的内容。

**它和“快速查看”或“预览”有什么不同？**
“快速查看”一次只能看一个文件，也不能编辑。FeatherView 可以打开整个文件夹，带有文件树、标签页、跨文件搜索和终端；它会渲染 Markdown、表格和 JSON，并可切换到源码进行编辑。

**它能取代 VS Code 或 Zed 吗？**
不能。它面向在完整 IDE 旁边阅读和快速编辑，内存约为其十分之一，不提供语言服务器、调试器、Git 集成和扩展。

**能打开哪些文件？**
Markdown、HTML，CSV、TSV 与 JSON Lines，JSON、YAML、TOML 与属性列表，Excel 工作簿（可编辑）、Word 文档（只读）、SQLite 数据库、压缩包，包括 SVG 和 HEIC 在内的图片、PDF 和大型日志，并为 40 余种编程语言提供语法高亮。其他文件以文本、十六进制或“快速查看”打开。

**为什么首次打开时 macOS 会提示警告？**
发布版本使用临时签名，未经 Apple 公证。按[安装](#安装)一节的说明允许一次即可。

**支持哪些语言？**
英文、简体中文、繁体中文、日文、韩文、德文、法文、西班牙文、葡萄牙文（巴西）、俄文和意大利文。默认跟随系统语言，也可以在设置中单独指定。

## 已知限制

- 应用未经公证，首次启动需要手动放行（见[安装](#安装)）。
- 不提供语言服务器功能（跳转到定义、补全、诊断），也没有 Git 集成。
- 单行超过 32 KB 的部分不显示，但会被完整保留并能正确编辑（仅影响极端的压缩代码）；超过 100 万行或 32 MB 的文件不自动换行。
- 无法将 `.html` 的默认打开方式设为 FeatherView，因为 macOS 将其交由默认浏览器管理。

## 许可证

FeatherView 以 [MIT 许可证](LICENSE) 发布。Copyright © 2026 BradZhone.
