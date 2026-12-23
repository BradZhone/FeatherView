<p align="center"><img src="docs/images/icon.png" width="128" alt="FeatherView icon"></p>

<h1 align="center">FeatherView</h1>

<p align="center">
A featherweight native macOS workspace for reading, previewing and quick edits.<br>
Markdown, HTML, CSV, JSON, images, PDFs, databases, a terminal and a floating notes panel — in tens of megabytes of memory.
</p>

<p align="center">
<a href="https://bradzhone.com/en/p/featherview">Website</a> ·
<a href="https://github.com/BradZhone/FeatherView/releases/latest">Download</a> ·
<a href="docs/benchmark.md">Benchmark</a> ·
<a href="docs/architecture.md">Architecture</a> ·
<a href="CHANGELOG.md">Changelog</a>
</p>

<p align="center">
<b>English</b> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.de.md">Deutsch</a> · <a href="README.fr.md">Français</a> · <a href="README.es.md">Español</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.it.md">Italiano</a>
</p>

<p align="center">
<img alt="Platform: macOS 12+" src="https://img.shields.io/badge/platform-macOS%2012%2B-lightgrey">
<img alt="Universal binary" src="https://img.shields.io/badge/binary-arm64%20%2B%20x86__64-lightgrey">
<img alt="Dependencies: none" src="https://img.shields.io/badge/dependencies-none-brightgreen">
<img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue">
</p>

<p align="center"><img src="docs/images/en/markdown.png" width="900" alt="A Markdown file with its source and rendered preview side by side"></p>

FeatherView is a free, open-source Markdown viewer and editor, CSV and JSON viewer and lightweight text editor for the Mac, for macOS 12 or later on Apple silicon and Intel. It is not related to Featherview, a different Mac app for viewing images.

## Why FeatherView

A development machine already runs an IDE, a browser, containers, terminals and AI assistants. Much of the remaining work is simply *looking at files*: reading an AI-generated report, checking a config, skimming a log, inspecting a CSV export. Each of those usually means launching another heavyweight app.

FeatherView does that work in one native window:

- **Light.** About 25–70 MB of memory and a 4 MB universal binary — roughly a tenth of an Electron editor. Written in Objective-C on AppKit with no third-party dependencies.
- **Every file in its best form.** A rendered page, a sortable table, a collapsible tree, an image or a PDF — with the source one keystroke away for editing.
- **A glance away.** A global shortcut brings up a floating workspace over any app, for notes and checklists you keep beside your work.

FeatherView is not an IDE. It deliberately has no language servers, debugger, Git integration or plugins, and is designed to sit next to a full IDE rather than replace one.

## Resource usage

Measured on the same workspace with the same files; median of three runs. Memory is the physical footprint shown in Activity Monitor, summed over each application's processes. See [docs/benchmark.md](docs/benchmark.md) for the method, raw data and caveats.

| Scenario | FeatherView | VS Code | Zed | Chrome |
|---|---:|---:|---:|---:|
| Workspace open, no files | **25 MB** | 536 MB | 133 MB | — |
| Source file, Markdown, JSON and a 20,000-row CSV | **70 MB** | 697 MB | 149 MB | — |
| 50 MB log file | **49 MB** | 723 MB | 266 MB | — |
| AI-generated HTML report | **98 MB** | — | — | 201 MB |
| Application size | **4 MB** | 659 MB | 176 MB | 1.5 GB |

<sub>Apple M4, 16 GB, macOS 15.5. FeatherView 1.0.1; VS Code 1.107.1 and Zed 1.27.0 with fresh profiles and no extensions; Chrome 158. The comparison reflects the cost of viewing and light editing; VS Code and Zed provide substantially more functionality.</sub>

## Highlights

### A floating workspace, one shortcut away

<p align="center"><img src="docs/images/en/float-demo.gif" width="900" alt="Press Shift-Command-E over your work: the floating workspace appears, a task is ticked in the preview, a new one is added in the source with Enter carrying the box, and the panel is dismissed"></p>

Press **⇧⌘E** from any app and a small always-on-top panel appears with its own folder, file tree and tabs; press it again (or Esc) and it is gone, with focus back where you were.

- Several folders, switched from the panel's header; tabs and position are kept across launches.
- Edit like the main window — auto-save, ⌘N drafts saved only when you choose; in its tree, new / rename / trash, drag to move (⌥ copies), Finder drops and ⌘C / ⌘V.
- Source or rendered view per file; task boxes can be ticked right in the preview.
- Optionally hides as soon as you click elsewhere. The shortcut is configurable in Settings.

### Editor columns and a real terminal

![Two editor columns with a terminal panel underneath](docs/images/en/split.png)

Up to three editor columns and three terminal columns, each with its own tabs. Drag a tab to a column edge to split, to the centre to merge. ⌃\` opens a terminal panel running your login shell — truecolor, mouse reporting, IME input — and moving a terminal between the panel and a tab keeps the session.

### Data as data

| CSV as a sortable, filterable table | JSON source next to a collapsible tree |
|---|---|
| ![CSV table](docs/images/en/table.png) | ![JSON tree](docs/images/en/json.png) |

## Use cases

- **Reviewing AI output.** HTML reports render with their styles and scripts, Markdown is typeset natively, notebooks show cells and outputs, and generated CSV or JSON opens as tables and trees.
- **Notes and checklists beside your work.** Keep a folder of Markdown notes in the floating workspace; lists continue on Enter and boxes tick from the preview.
- **Logs.** Files of hundreds of megabytes open immediately (memory-mapped); soft wrap, go-to-line and find work at that size.
- **Data inspection.** CSV, TSV and JSON Lines become tables; SQLite databases can be browsed and queried read-only; JSON and property lists become trees.
- **Configuration.** YAML, TOML, JSON, `.env`, Dockerfiles and shell scripts are highlighted and quick to edit.
- **Memory-constrained machines.** Keep the IDE for writing and debugging; open everything that only needs reading here.
## Features

| Area | Capabilities |
|---|---|
| Text and code | Undo/redo, find and replace, go to line; multiple cursors (⌥-click, ⌘D, ⇧⌘L, column selection) and line commands (move, copy, delete, join, sort, comment); auto-closed brackets and quotes, bracket matching; code folding, indent guides, visible whitespace; soft wrap (word-, CJK- and indentation-aware); minimap; highlighting for more than 40 languages; encodings detected and saved back unchanged (UTF-8, UTF-16, GB18030, Big5, Shift-JIS, EUC-KR, Windows-1252); CRLF preserved; character counts for the file and the selection |
| Markdown | Native rendering (tables, code, images, badges, front matter); source, side-by-side and preview layouts with synchronized scrolling; full-screen preview (⌃⌘F); links followed in the same tab with back and forward (⌃⌘← / ⌃⌘→); task boxes ticked from the preview, including bare `[ ]` lines; lists and task boxes continue on Enter (Esc takes the new marker back) |
| HTML | WebKit rendering with scripts and local resources; side-by-side source view |
| CSV, TSV, JSON Lines | Table view with sorting, per-column filtering, copy as TSV and jump to source; up to 500,000 rows |
| JSON, plist, notebooks | Collapsible tree preserving key order, with paths and line numbers; `.ipynb` cells and outputs |
| Images, SVG, PDF | Zoom (also ⌘-scroll) and rotation; vector SVG; PDF thumbnails, two-page layout and search |
| Excel and Word | Spreadsheet view with formats, merged cells, frozen panes and sheet tabs, editing that writes back only changed cells; Word page view (read-only) with "Open in Pages / Word" |
| SQLite and archives | Read-only tables, views, schema and ad-hoc SQL; zip, tar.gz, 7z, rar, jar, apk, whl, deb, iso listings with single-entry extraction |
| Terminal | Login shell in a bottom panel or a tab; ANSI 16-color, 256-color and truecolor; mouse reporting, bracketed paste, IME input; ⌘-click opens a web address or a file path (`file:line:col` from a compiler opens at that line); files dropped or pasted in type as quoted paths; ⌘K clears; sessions survive moving between panel and tab |
| Split view | Up to three editor columns and three terminal columns, each with its own tab strip; drag tabs to split, merge or reorder without losing documents or terminal state |
| Floating workspace | Global shortcut (default ⇧⌘E), its own folders, tree, tabs and drafts; editing with auto-save; find and replace, go to line, zoom; source, preview or side by side; images, PDFs and binary property lists; its tree takes drags, Finder drops and ⌘C / ⌘V; tabs move between it and the main window by dragging; optional hide on losing focus |
| Workspace | File tree that follows outside changes, multi-selection and batch operations; drag to move (⌥ copies), drop from Finder to copy in, ⌘C / ⌘V, Duplicate; Open in Terminal, Copy Relative Path, Reveal in File Tree from a tab; tabs follow files renamed or moved by other apps; same-name tabs show the folders that tell them apart; files dropped elsewhere on the window open; Quick Open (⌘P) by name or by a typed absolute path (a file opens, at `:line` too; a folder becomes the workspace), a tab’s menu opening its enclosing folder as the workspace, workspace search with regex and include/exclude scopes, untitled drafts, session restore, light/dark/system appearance, auto-save |
| Languages | English, Simplified and Traditional Chinese, Japanese, Korean, German, French, Spanish, Portuguese (Brazil), Russian and Italian; follows the system language by default, or set in Settings |

## Installation

### Homebrew

```bash
brew tap bradzhone/tap
brew trust bradzhone/tap        # Homebrew 7 and later ask once before loading a third-party tap
brew install --cask bradzhone/tap/featherview   # the full name: another app called Featherview has its own tap
```

### Download

Download `FeatherView-<version>-macos-universal.zip` from [Releases](https://github.com/BradZhone/FeatherView/releases/latest). It runs natively on Apple silicon and Intel Macs. Unzip it and move **FeatherView.app** to the Applications folder.

The application is ad-hoc signed and not notarized by Apple, so Gatekeeper blocks the first launch. Allow it once using any of the following:

- Try to open FeatherView once, then open **System Settings → Privacy & Security** and click **Open Anyway**.
- Or run `xattr -dr com.apple.quarantine /Applications/FeatherView.app` in Terminal.
- On macOS 14 and earlier, Control-clicking FeatherView in Finder and choosing **Open** also works; macOS 15 removed that shortcut.

### Build from source

Requires the Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/BradZhone/FeatherView.git
cd FeatherView
make install        # builds and installs to /Applications, or ~/Applications if that is not writable
```

FeatherView requires macOS 12 or later. Installing [ripgrep](https://github.com/BurntSushi/ripgrep) is optional and speeds up content search.

## Usage

Open a folder with **File → Open Folder…** (⌘O), by dropping it on the Dock icon or the window, or from the command line:

```bash
open -a FeatherView ~/projects/my-app
/Applications/FeatherView.app/Contents/MacOS/FeatherView ~/projects/my-app --open README.md --open data.csv
```

Each file opens in the view that suits it. **View → Preview** (⇧⌘V), **Side-by-Side Preview** (⌥⌘V) and **Source Only** switch between the rendered and source forms of Markdown, HTML, tables and JSON.

**Floating workspace.** Press ⇧⌘E (or choose **View → Floating Workspace**), then pick a folder from the panel's header. Right-click a file, folder or tab in the main window and choose **Open in Floating Workspace** / **Move to Floating Workspace** to send it over, or drag a tab out of one window onto the other. While the panel is in front, the menu bar (find, go to line, zoom, tabs, Quick Open) acts on the panel. Esc or the shortcut hides the panel.

**Columns.** ⌘\\ splits the editor and ⌃1 / ⌃2 / ⌃3 focus a column. Double-click a tab, or press ⌃⌘M, to let the focused column take most of the width; dragging a divider sets the widths by hand.

**Terminal.** ⌃\` shows or hides the terminal panel, ⌥⌘T opens a new terminal, and **View → Open Terminal Here** (or **Open in Terminal** on a file, folder or tab) starts one in that folder. In a focused terminal, control keys such as ⌃C, ⌃R and ⌃G go to the shell; ⌘C copies a selection.

### Keyboard shortcuts

| Action | Shortcut | Action | Shortcut |
|---|---|---|---|
| Open folder | ⌘O | Quick Open | ⌘P |
| Switch workspace | ⌃R | Search in workspace | ⇧⌘F |
| New document (draft) / new file | ⌘N / ⌥⌘N | Find / Find and replace | ⌘F / ⌥⌘F |
| Save / Save all | ⌘S / ⌥⌘S | Go to line | ⌘L |
| Close tab / Reopen closed tab | ⌘W / ⇧⌘T | Preview / Side-by-side preview | ⇧⌘V / ⌥⌘V |
| Full-screen preview | ⌃⌘F | Back / forward (followed links) | ⌃⌘← / ⌃⌘→ |
| Floating workspace (global) | ⇧⌘E | File tree / Hide sidebar | ⌃⌘1 / ⌘B |
| Add next occurrence / select all | ⌘D / ⇧⌘L | Add cursor above / below | ⌥⌘↑ / ⌥⌘↓ |
| Move line up / down | ⌥↑ / ⌥↓ | Copy line up / down | ⇧⌥↑ / ⇧⌥↓ |
| Delete line | ⇧⌘K | Toggle line comment | ⌘/ |
| Fold / unfold | ⌥⌘[ / ⌥⌘] | Expand / shrink selection | ⌃⇧⌘→ / ⌃⇧⌘← |
| Terminal panel | ⌃` | New terminal | ⌥⌘T |
| Split editor | ⌘\ | Focus column 1–3 | ⌃1 / ⌃2 / ⌃3 |
| Maximize focused column | ⌃⌘M | Word wrap / Minimap | ⌥⌘Z / ⌥⌘M |
| Show hidden files | ⇧⌘. | Zoom in / out / reset | ⌘= / ⌘- / ⌘0 |
| Open as text / hex | ⌥⌘1 / ⌥⌘2 | Settings | ⌘, |

Inside the floating workspace: ⌘N new draft, ⇧⌘N new folder, ⌘S save, ⌥⌘S save all, ⌘W close tab, ⇧⌘T reopen it, ⌘1…⌘9 go to a tab, ⌃⇥ or ⇧⌘] / ⇧⌘[ next / previous tab, ⌘F / ⌥⌘F find / replace, ⌘L go to line, ⌘P quick open, ⌘+ / ⌘- zoom, ⇧⌘V source / preview, ⌥⌘V side by side, ⌘B sidebar, ⌘[ / ⌘] back / forward (outdent / indent in the editor), Esc close the find bar, then hide.

## Configuration

**Settings** (⌘,) controls the appearance (light, dark or system), the interface language, hidden files and names that are always hidden (for example `.git` and `.DS_Store`, wildcards allowed), folders skipped by search (for example `node_modules`), whether `.gitignore` is respected, auto-save, word wrap, the minimap, auto-closing of brackets and quotes, whether the Markdown preview loads images from the web, and the floating workspace's shortcut, folders and hide-on-blur behaviour.

**FeatherView → Default Apps…** lets you choose which file types open in FeatherView when double-clicked in Finder; deselecting a type restores the previous application. Installing FeatherView never changes a default by itself.

**Language.** FeatherView is available in English, Simplified Chinese, Traditional Chinese, Japanese, Korean, German, French, Spanish, Portuguese (Brazil), Russian and Italian. On first launch it follows the language order in **System Settings → General → Language & Region**. To use another language for FeatherView only, choose it under **Settings → Language** (⌘,) and click **Reopen Now**, or add FeatherView under **Applications** on the system's Language & Region page; the two stay in step.

## Project structure

```
src/Support   Localization, global shortcut, split container and tab drag and drop
src/App       Application delegate, window, menus, tabs and documents, floating workspace, settings
src/Editor    Text buffer (piece table), editor view, syntax highlighting
src/Files     File tree, folder watching, traversal and filtering, file operations, type detection
src/Search    Workspace search, Quick Open
src/Preview   Markdown, HTML, table, tree and notebook views; the Excel workbook model
src/Viewers   Image, SVG, PDF, hex, SQLite, archive, spreadsheet and Word viewers
src/Terminal  PTY sessions, escape parsing, cell grid, terminal view and panel
Resources     Localized strings (en, zh-Hans, zh-Hant, ja, ko, de, fr, es, pt-BR, ru, it)
tests         Ten suites, from logic and Markdown parsing to live windows, terminals and the floating workspace
tools         Application icon, and the README screenshots (make screenshots)
scripts       Installation, release packaging, screenshots, benchmark, localization check
```

Design decisions are described in [docs/architecture.md](docs/architecture.md). Development conventions, including how to add or change user-facing text, are in [CONTRIBUTING.md](CONTRIBUTING.md).

## FAQ

**Is FeatherView free?**
Yes. It is open source under the MIT License, with no account, subscription or in-app purchase.

**Which Macs does it run on?**
macOS 12 Monterey or later. The download is a universal binary that runs natively on Apple silicon and Intel Macs.

**Does it send any data?**
No. There is no telemetry, account or update check. The only network requests are web images that a Markdown file links to (Settings can turn these off), and whatever an HTML page you open loads itself.

**How is it different from Quick Look or Preview?**
Quick Look shows one file at a time and cannot edit it. FeatherView keeps a folder open with a file tree, tabs, search across files and a terminal, renders Markdown, tables and JSON, and switches to the source to edit them.

**Does it replace VS Code or Zed?**
No. It is meant for reading and quick edits beside a full IDE, at about a tenth of the memory. It has no language servers, debugger, Git integration or extensions.

**Which files can it open?**
Markdown, HTML, CSV, TSV and JSON Lines, JSON, YAML, TOML and property lists, Excel workbooks (with editing), Word documents (read only), SQLite databases, archives, images including SVG and HEIC, PDFs and large logs, plus syntax highlighting for more than 40 programming languages. Other files open as text, in hex or in Quick Look.

**Why does macOS warn the first time I open it?**
Releases are ad-hoc signed but not notarized by Apple. Allow it once as described under [Installation](#installation).

**Which languages does it support?**
English, Simplified and Traditional Chinese, Japanese, Korean, German, French, Spanish, Portuguese (Brazil), Russian and Italian. It follows the system language, or the one chosen in Settings.

## Limitations

- The application is not notarized; the first launch must be allowed manually (see [Installation](#installation)).
- There is no language server support (go to definition, completion, diagnostics) and no Git integration.
- Characters beyond 32 KB on a single line are not displayed, though they are kept and edited correctly (an issue only for extreme minified code). Files larger than one million lines or 32 MB are not soft-wrapped.
- `.html` cannot be made the default for FeatherView, because macOS ties it to the default web browser.

## License

FeatherView is released under the [MIT License](LICENSE). Copyright © 2026 BradZhone.
