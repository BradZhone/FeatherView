# Changelog

[简体中文](CHANGELOG.zh-Hans.md)

All notable changes to FeatherView are documented here. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project follows [Semantic Versioning](https://semver.org/). Before 1.0, minor versions may contain incompatible changes.

## [Unreleased]

## [1.0.4] — 2026-12-23

### Added

- **Open by path.** Quick Open (⌘P) and the new **File → Open by Path…** take a typed absolute path or a `~/…` path: as you type, the folder offers what matches, and a file opens (with `:line` or `:line:column` to jump there), a folder becomes the workspace (in the floating workspace, a folder in its list), and a path that isn’t there is shown as Not Found.
- A file outside the workspace gets a button in the status bar that opens its folder as the workspace; the floating workspace’s title bar shows the file’s path, as the main window’s does.
- **Open Enclosing Folder as Workspace** in a tab’s menu, in the main window and the floating workspace: the folder holding the file becomes the workspace (in the panel it joins the panel’s folders), with the file open and revealed in the tree.

## [1.0.3] — 2026-12-16

### Added

- **Nine more languages**: Traditional Chinese, Japanese, Korean, German, French, Spanish, Portuguese (Brazil), Russian and Italian, for the whole interface and the README. FeatherView picks the first of its languages in the system's language order; **Settings → Language** sets one for FeatherView alone (shown from the next launch, with **Reopen Now** to restart straight away). The choice is the same one System Settings → Language & Region → Applications makes, so the two stay in step.

### Changed

- The Settings window scrolls when it is taller than the screen, instead of running off its top edge.
- In the floating workspace, a single click (or an arrow key) in the file tree opens a preview tab that the next single click replaces, and a double click opens a tab that stays, as in the main window. A preview tab is kept by double-clicking it, editing it or **Keep Open**, and follows the main window's **Tabs → Single Click Opens a Preview Tab** setting. Before, every click left a tab open.
- In the floating workspace's editor, ⌘[ / ⌘] outdent and indent lines as in the main window; elsewhere in the panel they still go back and forward.

### Fixed

- With **Hide it as soon as it loses the keyboard** on, the floating workspace sometimes needed two clicks elsewhere to hide, or stayed up: when the app in front took the keyboard back just after the shortcut showed the panel, the panel was left on screen without it, and the first click went by unnoticed. A click in any other app or another FeatherView window now hides it either way, even right after it appears.

## [1.0.2] — 2026-12-14

### Added

- **File tree.** Drag files and folders onto another folder to move them, with open tabs (and unsaved edits) following; hold ⌥ to copy instead. Files dropped from Finder are copied in. ⌘C puts the selected files on the pasteboard and ⌘V copies files into the selected folder. New context-menu items: **Open in Terminal**, **Open with Default App**, **Copy Relative Path** and **Duplicate** ("name copy", as in Finder). Nothing is ever overwritten; a name already taken is reported. Dragging out of the tree to Finder or another app copies, never moves.
- **Tabs.** The context menu adds **Reveal in File Tree**, **Open in Terminal** and **Copy Relative Path**.
- **Terminal links.** ⌘-click opens a web address, or a file path in the output (relative to the shell's directory) in a tab; `file:12:5` from a compiler opens at that line and column; a workspace folder is shown in the tree. Links are underlined while ⌘ is held. This also works in programs that take the mouse, such as vim or less.
- **Terminal.** Files dropped onto a terminal, or pasted after copying them in Finder or the tree, are typed as shell-quoted paths. ⌘K clears the screen and scrollback.
- **Floating workspace: the menu bar works in it.** With the panel in front, the menu bar's commands act on the panel instead of the main window behind it: Find and Replace (⌘F, ⌥⌘F, ⌘G, ⇧⌘G, with the find bar under the panel's tab strip), Go to Line / Page (⌘L), zoom (⌘+ / ⌘- / ⌘0) for text, previews, images and PDFs, Rotate, PDF Thumbnails and Two Pages, Quick Open over the panel's folder (⌘P), Close Other / All Tabs, Reopen Closed Tab (⇧⌘T), ⌘1…⌘9, Show in Finder, Copy Path and Refresh File Tree. A zoom made in either window applies to the other's open tabs too.
- **Floating workspace: tabs and tree.** The tab strip has a context menu (close others / to the right / all, Reveal in File Tree, Show in Finder, Open in Terminal, Copy Path, Copy Relative Path, Move to Main Window). The tree adds Duplicate, Open with Default App, Open in Terminal (a shell in the main window's terminal panel), Open in Main Window and Copy Relative Path. Each tab's caret line is restored on the next launch.
- **Floating workspace: moving tabs between windows.** Drag a panel tab out over the main window, or a main-window tab out over the panel, to move the file; **Move to Main Window** on a panel tab does the same. Unsaved edits are saved first.
- **Floating workspace: side by side and more files.** Source and preview can be shown side by side (⌥⌘V, or the middle segment) when the panel is at least 640 points wide; narrower, it shows the preview and returns to both when widened. Binary property lists open in the panel as a read-only tree.

### Changed

- A Finder file dropped onto the file tree is now copied into the folder under the pointer; dropped elsewhere in the window it still opens.
- Renaming in the main window's tree also updates tabs open in the floating workspace.
- A plain click in a terminal no longer opens a link; it only places the selection. Use ⌘-click.
- A tab follows its file when another app, a shell or Finder renames or moves it (on the same disk), instead of showing it as deleted. A file moved to the Trash still reads as deleted.
- Tabs of files with the same name show the shortest run of folders that tells them apart (`…/a/x` and `…/b/x`), not just the parent folder.
- The floating workspace's file tree takes drags, Finder drops and ⌘C / ⌘V like the main window's.
- The floating workspace reloads a tab whose file another app changed (an unsaved tab keeps its edits and says the file changed), and follows a file renamed or moved elsewhere. It checks when shown, when the app comes to the front, and when its folder changes.
- In the floating workspace, Esc closes the find bar first, then the panel; ⌘W with no tabs left hides the panel.

### Fixed

- The floating workspace's shortcut worked once after launch and then never again (since 1.0.1). The launch-time registration's event handler was removed when it handed over to the panel, and later presses went unanswered. One handler now serves every shortcut for the life of the app.
- With “hide when inactive” on, the floating workspace could vanish the instant it appeared: activating the app hands the keyboard back to the main window a moment after the panel shows, and a late deactivation can follow. Within the show these no longer hide it, and the panel takes the keyboard back.
- Quitting FeatherView no longer asks you to save a ⌘N draft in the floating workspace. Like the main window's untitled tabs, the draft is kept and comes back on the next launch; only real files with unsaved changes are asked about. Closing a draft's tab still asks.
- Undo takes back a whole run of typing, including text committed by an input method (Pinyin and the like). Each committed word used to be its own undo step, so undoing Chinese text went back one word at a time. A new line, a caret move or a different kind of edit still starts a new step.
- With the floating workspace in front, ⌘F, ⌘G, ⌘+ / ⌘- and the View menu's preview, rotation and PDF commands acted on the main window behind it. They now act on the panel.
- PDF Thumbnails moved from ⌥⌘T to ⌥⌘P. Both it and New Terminal asked for ⌥⌘T, and AppKit kept the shortcut on PDF Thumbnails only, so ⌥⌘T never opened a terminal.

## [1.0.1] — 2026-12-02

### Changed

- Lower memory use: about 25 MB with a workspace open and no files (down from about 32 MB in 1.0.0), and 6–9 MB less with files open. The floating workspace is now built the first time it is shown; until then only its global shortcut is registered. Views that only fill a background no longer keep a full-size drawing buffer.
- The installation notes describe how to open an unsigned build on macOS 15, where right-click → Open no longer bypasses Gatekeeper.

## [1.0.0] — 2026-11-30

The first stable release: a floating workspace for notes and checklists beside any app, editor and terminal columns, and a more capable Markdown editor and preview.

### Added

- **Floating workspace.** A global shortcut (⇧⌘E by default, works while another app is in front) shows and hides a small always-on-top panel with its own folders, file tree and tabs. Files open in the panel and can be edited like in the main window, with auto-save; images and PDFs show in it read-only. ⌘N opens a draft that is written to a real file only when saved. Its tree can create, rename, trash and reveal items. Files, folders and tabs can be sent to it from the main window's context menus. Tabs, folders, position and size are restored on the next launch. Esc or the shortcut hides it; it can optionally hide whenever focus moves to another window, app or desktop. Shortcut, folders and hide-on-blur are configurable in Settings.
- **Markdown editing.** Enter continues a list item, an ordered item (counting up) or a task box on the next line; Esc right after takes the new marker back. Task boxes can be ticked in the preview, which edits the source as one undoable step. A box written without a list marker (`[ ] item`, `[] item`) is recognised as a task too.
- Links in a rendered preview open in the same tab by default, with back and forward (⌃⌘← / ⌃⌘→) returning to the earlier reading position; a tab with unsaved edits is never replaced.
- Full-screen preview (⌃⌘F) for reading a rendered document without the rest of the window.
- ⌘-scroll zooms text, images and PDFs.
- The status bar shows the document's character count, and how many characters are selected (in the editor or the rendered preview).
- Split view. Editor and terminal each support up to three columns independently, with an independent tab strip per column. ⌘\ splits the editor; ⌃1 / ⌃2 / ⌃3 focus editor columns. A regular new terminal adds a tab to the current terminal column. Drag tabs to a column body's left or right edge to create a column, or to the center or tab strip to move or reorder; empty source columns are removed. Unsaved text, undo history and terminal state are preserved; focus changes and column removal keep the remaining viewers and tabs intact. Editor column assignments are saved with the session.
- Split expansion is off by default, independently in the editor and terminal areas. Double-click a tab or use ⌃⌘M to toggle it; double-clicking still pins an editor preview tab. While enabled, expansion follows focus without changing column order; other columns retain a 180 pt minimum, reduced only when space is insufficient. Toggling off restores saved manual widths. Dragging a divider disables expansion and retains the chosen proportions across resizes; focus never re-enables it. Reducing an area to one or zero columns resets expansion to off.
- The title-bar sidebar button and ⌘B hide or show the entire Files/Search sidebar and restore its width. File Tree (⌃⌘1) and workspace search (⇧⌘F) reveal it. A native **Collapse All** text button above the file tree collapses expanded folders recursively without closing documents.
- A terminal session has one canonical `TerminalView` reused between an editor tab and the terminal panel, so moving it preserves the viewport and selection. Each session supports the ANSI 16-color palette, xterm 256 colors and truecolor; explicit truecolor black remains black.

### Changed

- File Tree moved from ⇧⌘E to ⌃⌘1; ⇧⌘E is now the floating workspace's global shortcut.
- A single double-click now pins a preview tab.

### Fixed

- The empty checkbox of an unchecked task was drawn invisible in the Markdown preview.
- A side-by-side Markdown preview opened a little below the top of the page.
- Fixed HTML preview tabs being swallowed by the web view during an edge drag. The drag preview now covers only the body, uses a stable half-column width, and remains distinct from the tab-strip insertion line. Tab order can be changed by dragging within or between tab strips; terminal tabs use the same path and preserve their PTY and `TerminalView` identity. Escape, focus loss and window close cancel an in-flight drag safely.

- Terminal control keys are handled before the input context: ⌃C sends an interrupt even with a selection, and standard control and navigation keys reach the shell. While the terminal has focus, ⌃R and ⌃G bypass the Switch Workspace and Go to Line menu shortcuts; ⌘ commands and IME text composition remain available.
- Fresh Markdown and PDF views start at the document beginning or the displayed top of page 1 after the first valid layout. Explicit anchors and source, page or find navigation take precedence over this one-shot positioning; later resize or focus changes do not jump back to the beginning.
- Terminal grid resizing preserves full-screen and scroll-region margins, moves rows into and out of history correctly, and does not resize a live PTY from unusable geometry. Scrolling upward pauses follow mode until the viewport returns to the bottom; output is drained through the final tail after the shell exits.

### Security and reliability

- `TSession` now has a global live-session registry independent of UI owners. Process records include the child and owner PID identities, kernel birth times and UIDs. Orphan sweeping signals processes only when the recorded owner is provably dead and the child/job identities still match; reused PIDs and unverifiable legacy records never authorize a signal. PTY descriptors use close-on-exec. Termination sends HUP to verified jobs, then KILL to verified survivors after a grace period, reaps the shell and drains output before completion. Asynchronous application quit waits for the registry to empty.

### Tests

- `make test` and `make sanitize` include ten executable suites: logic, Markdown, terminal core, editing, live views, application lifecycle, terminal input, file-tree/sidebar behavior, end-to-end tab dragging and the floating workspace. The drag suite covers editor and terminal reorder/split/merge, HTML body routing, preview geometry, PTY/view identity, cancellation and window-layout stability. `FLOAT_ONLY=<test>` runs a single floating-workspace test.
- `make screenshots` regenerates the README images from the real window in both languages.

## [0.21.0] — 2026-11-12

### Added

- An integrated terminal. ⌃` shows or hides the bottom panel; ⌥⌘T opens a new terminal (a terminal button sits at the right end of the status bar); File → Open Terminal Here starts one in the selected folder (or the workspace root). New terminals start in the workspace; the terminal strip shows each shell's current directory. Terminals run your login shell with a 256-color + truecolor terminal emulator written for FeatherView, with scrollback of 5,000 lines per terminal.
- A terminal lives either in the bottom panel (a strip of terminals, dragged taller from its top edge) or in a regular tab; moving between the two keeps the session, output and scrollback. Closing one ends its process without asking; quitting the app ends every open shell, and shells left behind by an earlier crash are cleaned up on the next launch.
- Terminal input: all keys reach the shell (arrows, ⌃-combinations, ⌥-prefixes), Chinese and other input methods compose at the cursor, ⌘C copies the selection (or sends an interrupt without one), ⌘V pastes with bracketed-paste when the program asks, ⌘K clears screen and scrollback, ⌘= / ⌘- change the font size. Programs that turn on mouse reporting (less, htop) receive clicks and wheel events; otherwise the wheel scrolls back through history. URLs underline on hover and open on click. Colors follow the light / dark appearance.

## [0.20.0] — 2026-11-11

### Added

- Code folding. Regions follow indentation (Markdown: headings, skipping code blocks). Fold (⌥⌘[), Unfold (⌥⌘]), Fold All (⇧⌥⌘[) and Unfold All (⇧⌥⌘]) are in the View menu; the control next to the line number folds a region, and clicking the ⋯ after a folded line opens it. Folds follow edits made elsewhere, and a caret that reaches folded lines (Go to Line, find, undo) opens them.
- Indent guides, on by default, and Show Whitespace (dots for spaces, arrows for tabs), off by default; both are in the View menu and in Settings.
- Expand Selection (⌃⇧⌘→) grows each selection to the word, the string, the bracket contents, the brackets, the line and the whole text; Shrink Selection (⌃⇧⌘←) goes back.
- The indentation step of a file (2, 4 or 8 spaces) is detected, and Tab, backspace in the indentation and the indent guides use it.

## [0.19.0] — 2026-11-10

### Added

- Multiple cursors. ⌥-click adds or removes a cursor, ⇧⌥-drag selects a column, ⌥⌘↑ / ⌥⌘↓ add a cursor on the line above or below, ⌥⌘I puts one at the end of every selected line, ⌘D selects the word and then adds its next occurrence, ⇧⌘D moves the last selection to the next occurrence, ⇧⌘L selects all occurrences, ⌘U takes the last cursor change back and Esc returns to one cursor. Typing, deleting, moving, input methods, copy and paste (one piece per cursor when the counts match) work at every cursor, and each change is one undo step that restores all cursors. Up to 10,000 cursors; typing a word at all of them in a 2 MB file takes about 50 ms.
- A Selection menu with line commands: move line up / down (⌥↑ / ⌥↓), copy line up / down (⇧⌥↑ / ⇧⌥↓), delete line (⇧⌘K), insert line below / above (⌘↩ / ⇧⌘↩), join lines (⌃J), indent / outdent (⌘] / ⌘[), toggle line comment (⌘/, with the language's comment syntax), go to matching bracket (⇧⌘\), sort lines, trim trailing whitespace, and upper / lower case. Its shortcuts apply only while a text editor has the focus.
- Brackets and quotes close automatically, selections are wrapped when an opening bracket or quote is typed, a closing one that was added automatically is typed over, and backspace removes an empty pair. Quotes are not closed in plain text and Markdown. It can be turned off in Settings.
- The matching bracket is outlined, the caret's line is shaded, and other occurrences of the word at the caret (or of the selected text) are marked.
- Enter after `{`, `[`, `(` or a Python `:` indents one more level, and between a pair of brackets puts the closing one on its own line. Backspace in the indentation removes spaces back to the previous tab stop, and Tab inserts spaces to the next one.
- ⌘C and ⌘X without a selection copy or cut the whole line, and such a line is pasted above the caret's line.
- ⌃G goes to a line, as well as ⌘L.

### Changed

- ⌘← goes to the first non-blank character of the line, and a second press to its start; ⌃A always goes to the start.

## [0.18.0] — 2026-11-10

### Added

- Excel workbooks (.xlsx, .xlsm) open in a spreadsheet view: sheet tabs, column letters and row numbers, number and date formats, fonts, fills, borders, merged cells, column widths, hidden rows and columns, and frozen panes. Cells can be edited in place or in the formula bar, with undo, copy and paste, and find. Saving (⌘S) writes only the edited cells back into the file; every other part of the workbook is kept byte for byte, and Excel or Numbers recalculates formulas when the file is next opened. Shared-formula sources, array formulas, table header rows, merged cells and protected sheets are read-only, with the reason shown. Workbooks are never auto-saved.
- Word documents (.docx, .doc, .rtf, .odt) are rendered by the system's Office renderer as pages, with zoom and find, read-only. "Open in Pages" (or Word, WPS Office …) hands the file to an app that can edit it.

### Fixed

- YAML (`---`) and TOML (`+++`) front matter at the top of a Markdown file is shown as a property table instead of being rendered as a heading.

## [0.17.0] — 2026-11-09

A reliability release: data-loss, security and crash fixes found in a full review, each with a regression test.

### Fixed — data safety

- ⌘S works again on a new document after its draft has been backed up.
- Quitting after the main window was closed and reopened asks about unsaved changes again, and the window brings its tabs back.
- Backspace and Delete on a line longer than 32 KB remove one character instead of the hidden part of the line (up to 13 KB at once).
- Read-only files are no longer replaced by ⌘S or auto-save; the status bar says the file is read-only.
- Saving a draft over a file that is open in another tab asks first when that tab has unsaved changes, and leaves a single tab for the file.
- Replace All keeps the caret on the same text, never inside a multi-byte character.
- A draft containing a NUL byte comes back as text, not hex. Drafts no session refers to (after a crash) are reopened as tabs instead of being deleted after a week. The saved session of a workspace on a disk that is not mounted is kept.
- Saving keeps extended attributes (Finder tags, quarantine) and ACLs, keeps hard links pointing at the same file, saves UTF-16 in its original byte order, and works in a read-only folder when the file itself is writable.

### Fixed — security

- An archive entry that is a symbolic link is no longer extracted and opened, so saving the "copy" can't write to a file outside the archive.
- In the HTML preview, a page script can no longer open links or windows by itself; links open only right after a click or key press.
- A file-type filter in workspace search no longer brings back hidden files or files excluded by `.gitignore`.
- Queries in the SQLite viewer can't write files: `VACUUM INTO`, `ATTACH` and other writing statements are refused.
- Links in PDFs open only for web and mail addresses; links to local files open in a tab.

### Fixed — crashes and freezes

- Markdown: deeply nested lists or quotes no longer crash the preview, and emphasis, links and code spans are parsed in linear time (a 120 KB paragraph took up to 15 s).
- A small binary property list that expands exponentially is cut off at 2 million nodes instead of exhausting memory.
- A CSV with hundreds of thousands of columns shows the first 1,000.
- Notebooks with unexpected metadata types render instead of throwing.
- A regular expression with catastrophic backtracking gives up on the line instead of hanging the search, and a new search cancels it.
- Replace All, its undo and its redo with 100,000 matches take milliseconds instead of minutes.
- A slow SQLite query is stopped by the next one instead of blocking it.

### Fixed — other

- Text in Shift-JIS, EUC-JP, EUC-KR, Big5 and Windows-1252 is detected correctly instead of as garbled GB18030; the status bar names the encoding.
- WAL-mode SQLite databases in read-only folders show their tables, including changes not yet checkpointed.
- Archive entries with non-ASCII names, or with `*` or `[` in the name, extract correctly. Old temporary copies are removed.
- Workspace search reports ripgrep errors instead of "No results", falls back to the built-in scanner for regular expressions ripgrep can't parse, finds matches beyond column 4,000, follows a symlinked workspace folder, and ignores the user's ripgrep configuration file.
- ⌘W in Settings or another panel closes that window, not a tab behind it, and works in an empty main window. Save All carries on past a cancelled save panel. Reopen Closed Tab stays within the current workspace.
- Press-and-hold accents replace the letter instead of adding to it. Text inserted by dictation gets the file's line endings. After Home or End, moving up or down keeps the new column. Undoing past the 2,000-step history limit no longer marks the file as saved.
- Close All no longer loads every remaining tab while closing. Settings keeps a list typed without pressing Return.
- The Default Apps panel's "and N more" count was one too high.
- A click during IME composition commits the text instead of discarding it.

### Added

- The workspace folder is watched: files created, renamed or deleted outside FeatherView appear in the tree and search without a manual refresh. Folders are re-read in the background.
- Drag files onto the window to open them, or a folder to make it the workspace.
- Tab and Shift-Tab indent and outdent every selected line.
- Find and Replace All are case-insensitive for all scripts (`Ä` finds `ä`), not only ASCII.
- Option-arrow and double-click stop at word boundaries in Chinese and Japanese text.
- Emacs-style keys: ⌃K, ⌃Y, ⌃T, ⌃O and the paragraph motions.
- Dragging a selection above or below the editor keeps scrolling while the mouse is held there.
- VoiceOver: insertion line, selected text and selection range, with change notifications.
- A Window menu.
- Settings → Previews: turn off web images in the Markdown preview.
- `make sanitize` (tests under AddressSanitizer and UndefinedBehaviorSanitizer) and `make analyze` (clang static analyzer).

### Changed

- Word Wrap is now ⌥⌘Z. ⌥Z types a character on many keyboard layouts (Ω on US, ż on Polish).
- ⌘S on a file without changes does nothing, instead of beeping.

## [0.16.0] — 2026-11-06

### Added

- English user interface. English is now the development language, with a Simplified Chinese translation; macOS selects the language from the system's preferred-language order. A language can be set for FeatherView alone under System Settings → General → Language & Region → Applications.
- Correct singular and plural forms for counts in English ("1 file", "2 files").
- `scripts/l10n.py`, run by `make test`, which checks that every user-interface string is translated with matching format specifiers.
- English documentation as the default, with Simplified Chinese versions of the README, benchmark, architecture and contributing documents.

### Changed

- Documentation rewritten in a more formal style.
- English labels were fitted to the existing layouts: the Settings window now has proper margins, and the Default Apps panel has a wider name column.

## [0.15.0] — 2026-11-06

First packaged release. The project was renamed **FeatherView**.

### Added

- Soft wrap in the editor that follows the window width. Breaks occur at word boundaries, between CJK characters (closing punctuation never starts a row), and continuation rows keep the line's indentation. Toggle with ⌥Z or in Settings; on by default. Files over one million lines or 32 MB are not wrapped, as noted in the status bar.
- Tab stops every four columns (previously about 3.6).
- Multiple `--open <file>` arguments on the command line.
- `scripts/release.sh` for universal (arm64 + x86_64) packages and `scripts/bench.sh` for the resource comparison.
- README, benchmark, architecture notes, contributing guide and MIT license.

### Changed

- The application, its menus and its install location are now FeatherView.app. The bundle identifier remains `local.feather.editor`, so existing settings, sessions, recent workspaces and default-app choices are kept. `make install` moves an old Feather.app to the Trash.
- Sources split into the modules `src/App`, `Editor`, `Files`, `Search`, `Preview` and `Viewers`.

## [0.14] — 2026-11-06

- CSV, TSV and JSON Lines shown as sortable, filterable tables.
- JSON and property lists (including binary) shown as collapsible trees; Jupyter notebooks rendered as documents.
- Read-only SQLite browser; archive listing with double-click to extract and open.
- Settings window (⌘,): appearance, hidden files, always-hidden names, search exclusions, `.gitignore`, auto-save, minimap.

## [0.13]

- Untitled documents (⌘N) kept as drafts until closed, as in VS Code.
- Light, dark and system appearance; recent workspaces can be removed individually.
- The Default Apps panel explains that only a web browser can be the default for `.html`.

## [0.12] and earlier

- Workspace search (all, file names, contents; match case, whole word, regular expressions; include and exclude paths).
- Multi-selection and batch operations in the file tree; SVG and TypeScript detection; new icon and colour scheme.
- Native Markdown rendering, HTML preview, image, PDF and hex viewers, minimap, auto-save, session restore.

[1.0.4]: https://github.com/BradZhone/FeatherView/releases/tag/v1.0.4
[1.0.3]: https://github.com/BradZhone/FeatherView/releases/tag/v1.0.3
[1.0.2]: https://github.com/BradZhone/FeatherView/releases/tag/v1.0.2
[1.0.1]: https://github.com/BradZhone/FeatherView/releases/tag/v1.0.1
[1.0.0]: https://github.com/BradZhone/FeatherView/releases/tag/v1.0.0
[0.21.0]: https://github.com/BradZhone/FeatherView/releases/tag/v0.21.0
[0.20.0]: https://github.com/BradZhone/FeatherView/releases/tag/v0.20.0
[0.19.0]: https://github.com/BradZhone/FeatherView/releases/tag/v0.19.0
[0.18.0]: https://github.com/BradZhone/FeatherView/releases/tag/v0.18.0
[0.17.0]: https://github.com/BradZhone/feather/releases/tag/v0.17.0
[0.16.0]: https://github.com/BradZhone/feather/releases/tag/v0.16.0
[0.15.0]: https://github.com/BradZhone/feather/releases/tag/v0.15.0
