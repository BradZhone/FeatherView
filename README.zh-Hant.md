<p align="center"><img src="docs/images/icon.png" width="128" alt="FeatherView 圖示"></p>

<h1 align="center">FeatherView</h1>

<p align="center">
輕如羽毛的原生 macOS 工作區，用於閱讀、預覽和快速編輯。<br>
Markdown、HTML、CSV、JSON、圖片、PDF、資料庫、終端機與浮動筆記面板，記憶體用量僅數十 MB。
</p>

<p align="center">
<a href="https://bradzhone.com/en/p/featherview">官方網站</a> ·
<a href="https://github.com/BradZhone/FeatherView/releases/latest">下載</a> ·
<a href="docs/benchmark.md">資源用量比較</a> ·
<a href="docs/architecture.md">架構說明</a> ·
<a href="CHANGELOG.md">更新記錄</a>
</p>

<p align="center">
<a href="README.md">English</a> · <a href="README.zh-Hans.md">简体中文</a> · <b>繁體中文</b> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.de.md">Deutsch</a> · <a href="README.fr.md">Français</a> · <a href="README.es.md">Español</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.it.md">Italiano</a>
</p>

<p align="center">
<img alt="平台：macOS 12+" src="https://img.shields.io/badge/platform-macOS%2012%2B-lightgrey">
<img alt="通用二進位檔" src="https://img.shields.io/badge/binary-arm64%20%2B%20x86__64-lightgrey">
<img alt="無第三方相依套件" src="https://img.shields.io/badge/dependencies-none-brightgreen">
<img alt="授權條款：MIT" src="https://img.shields.io/badge/license-MIT-blue">
</p>

<p align="center"><img src="docs/images/en/markdown.png" width="900" alt="Markdown 檔案的原始碼與呈現後的預覽並排顯示"></p>

FeatherView 是一款免費、開源的 Mac 應用程式，集 Markdown 閱讀與編輯、CSV 與 JSON 檢視和輕量文字編輯於一身，支援 macOS 12 或以上版本，可在 Apple 晶片與 Intel 處理器的 Mac 上執行。它與另一款名為 Featherview 的 Mac 看圖應用程式沒有關係。

## 為什麼選擇 FeatherView

開發用的電腦通常已經執行著 IDE、瀏覽器、容器、多個終端機和 AI 助理。除此之外，相當一部分工作只是*查看檔案*：閱讀 AI 產生的報告、核對設定、瀏覽記錄檔、檢查匯出的 CSV。每做一件這樣的事，往往都得再啟動一個重量級的應用程式。

FeatherView 在一個原生視窗中完成這些工作：

- **輕巧**：記憶體用量約 25–70 MB，通用二進位檔約 4 MB，大約是 Electron 編輯器的十分之一。以 Objective-C 在 AppKit 上撰寫，沒有任何第三方相依套件。
- **每種檔案都以最合適的形式呈現**：呈現後的頁面、可排序的表格、可收合的樹狀結構、圖片或 PDF；需要修改時，按一個快速鍵即可切換到原始碼。
- **隨叫隨到**：全域快速鍵可在任何應用程式之上叫出浮動工作區，用來放置工作時隨手記下的筆記和待辦清單。

FeatherView 不是 IDE。它刻意不提供語言伺服器、除錯器、Git 整合和外掛程式，定位是與完整的 IDE 搭配使用，而非取而代之。

## 資源用量

在同一工作區、打開相同檔案的條件下測量，取 3 次執行的中位數。記憶體為「活動監視器」顯示的實體用量，依各應用程式的所有程序加總。測量方法、原始資料與注意事項請參閱 [docs/benchmark.md](docs/benchmark.md)。

| 情境 | FeatherView | VS Code | Zed | Chrome |
|---|---:|---:|---:|---:|
| 僅打開工作區，未打開檔案 | **25 MB** | 536 MB | 133 MB | — |
| 打開原始碼、Markdown、JSON 和 2 萬列的 CSV | **70 MB** | 697 MB | 149 MB | — |
| 打開 50 MB 的記錄檔 | **49 MB** | 723 MB | 266 MB | — |
| 查看 AI 產生的 HTML 報告 | **98 MB** | — | — | 201 MB |
| 應用程式大小 | **4 MB** | 659 MB | 176 MB | 1.5 GB |

<sub>測試環境：Apple M4，16 GB，macOS 15.5。FeatherView 1.0.1；VS Code 1.107.1 與 Zed 1.27.0 使用全新設定檔、未安裝延伸功能；Chrome 158。此比較反映的是「查看與簡單編輯」情境下的資源開銷，VS Code 與 Zed 提供的功能遠多於 FeatherView。</sub>

## 特色

### 浮動工作區，一鍵叫出

<p align="center"><img src="docs/images/en/float-demo.gif" width="900" alt="在工作中按下 Shift-Command-E：浮動工作區隨即出現，在預覽中勾選一項任務，在原始碼中按 Enter 自動帶出核取方塊並新增一項，然後隱藏面板"></p>

在任何應用程式中按下 **⇧⌘E**，即可叫出一個永遠在最上層的小面板，它有自己的資料夾、檔案樹和標籤頁；再按一次（或按 Esc）即可隱藏，焦點回到原本的位置。

- 可設定多個資料夾，從面板頂部切換；標籤頁和面板位置在重新啟動後仍會保留。
- 編輯方式與主視窗相同：自動儲存、⌘N 草稿僅在你選擇位置後才儲存；在其檔案樹中可新增 / 重新命名 / 丟到垃圾桶，拖移以搬移（按住 ⌥ 則拷貝），支援從 Finder 拖入及 ⌘C / ⌘V。
- 每個檔案可在原始碼與呈現檢視之間切換；預覽中可直接勾選任務核取方塊。
- 可選擇在按一下其他位置時立即隱藏。快速鍵可在「設定」中修改。

### 編輯器分欄與真正的終端機

![兩個編輯器欄位與下方的終端機面板](docs/images/en/split.png)

編輯區和終端機區各自最多支援 3 欄，每欄都有自己的標籤頁。將標籤頁拖到欄位邊緣即可分割，拖到中央即可合併。⌃\` 會打開執行登入 shell 的終端機面板，支援全彩、滑鼠回報和輸入法；終端機在面板與標籤頁之間移動時，工作階段保持不變。

### 資料就該以資料的方式查看

| CSV 以可排序、可篩選的表格呈現 | JSON 原始碼與可收合的樹狀結構並排 |
|---|---|
| ![CSV 表格](docs/images/en/table.png) | ![JSON 樹狀結構](docs/images/en/json.png) |

## 適用情境

- **審閱 AI 產生的內容**：HTML 報告連同樣式與指令碼直接呈現，Markdown 以原生方式排版，Notebook 顯示儲存格與輸出，產生的 CSV 或 JSON 以表格和樹狀結構打開。
- **工作時隨手的筆記與清單**：將 Markdown 筆記資料夾放進浮動工作區；列表按 Enter 自動延續，核取方塊可在預覽中直接勾選。
- **記錄檔**：數百 MB 的檔案透過記憶體對映立即打開；自動換行、跳至行和尋找在此規模下同樣可用。
- **資料檢查**：CSV、TSV 和 JSON Lines 以表格呈現；SQLite 資料庫可唯讀瀏覽與查詢；JSON 與屬性列表以樹狀結構呈現。
- **設定檔**：YAML、TOML、JSON、`.env`、Dockerfile 和 shell 指令碼都有語法突顯，便於快速編輯。
- **記憶體有限的電腦**：撰寫和除錯程式碼仍使用 IDE；只需閱讀的檔案都在這裡打開。
## 功能

| 類別 | 功能 |
|---|---|
| 文字與程式碼 | 還原與重做、尋找與取代、跳至行；多重游標（⌥ 按一下、⌘D、⇧⌘L、直欄選取）與行操作（搬移、拷貝、刪除、合併、排序、註解）；自動補齊括號與引號、括號配對；程式碼摺疊、縮排參考線、顯示空白字元；自動換行（依字詞斷行、支援中日韓文字、保留縮排）；迷你地圖；超過 40 種語言的語法突顯；自動偵測編碼並以原編碼儲存（UTF-8、UTF-16、GB18030、Big5、Shift-JIS、EUC-KR、Windows-1252）；保留 CRLF；顯示全文與選取範圍的字元數 |
| Markdown | 原生呈現（表格、程式碼、圖片、徽章、Front Matter）；原始碼、並排與預覽三種版面，捲動同步；全螢幕預覽（⌃⌘F）；在同一標籤頁中開啟連結，支援返回與前進（⌃⌘← / ⌃⌘→）；可在預覽中勾選任務核取方塊，行首直接寫 `[ ]` 也能辨識；列表與核取方塊按 Enter 自動延續（按 Esc 收回新帶出的標記） |
| HTML | WebKit 呈現，支援指令碼與本機資源；可與原始碼並排顯示 |
| CSV、TSV、JSON Lines | 表格檢視：排序、依欄篩選、拷貝為 TSV、跳至原始碼；最多 50 萬列 |
| JSON、plist、Notebook | 可收合的樹狀結構，保留鍵的順序，顯示路徑與行號；呈現 `.ipynb` 的儲存格與輸出 |
| 圖片、SVG、PDF | 縮放（也可按住 ⌘ 捲動）與旋轉；向量 SVG；PDF 縮圖、雙頁版面與搜尋 |
| Excel 與 Word | 試算表檢視保留格式、合併儲存格、凍結窗格與工作表標籤，編輯時只寫回有變更的儲存格；Word 頁面檢視（唯讀），並可「在 Pages / Word 中打開」 |
| SQLite 與壓縮檔 | 唯讀瀏覽資料表、檢視表與結構，執行臨時 SQL 查詢；列出 zip、tar.gz、7z、rar、jar、apk、whl、deb、iso 的內容，可解壓縮單一項目 |
| 終端機 | 在底部面板或標籤頁中執行登入 shell；支援 ANSI 16 色、256 色和全彩；滑鼠回報、括號貼上、輸入法；⌘ 按一下可打開網址或檔案路徑（編譯器輸出的 `file:line:col` 會跳至該行）；拖入或貼上檔案會輸入加上引號的路徑；⌘K 清除畫面；在面板與標籤頁之間移動時工作階段保留 |
| 分割顯示 | 編輯區和終端機區各自最多 3 欄，每欄有獨立的標籤列；拖移標籤頁即可分割、合併或重新排序，不會遺失文件或終端機狀態 |
| 浮動工作區 | 全域快速鍵（預設 ⇧⌘E），獨立的資料夾、檔案樹、標籤頁與草稿；可編輯並自動儲存；尋找與取代、跳至行、縮放；原始碼、預覽或並排顯示；支援圖片、PDF 與二進位屬性列表；檔案樹支援拖移、從 Finder 拖入及 ⌘C / ⌘V；標籤頁可在浮動工作區與主視窗之間拖移；可選擇失去焦點時自動隱藏 |
| 工作區 | 檔案樹隨外部變更自動更新，支援多重選取與批次操作；拖移以搬移（按住 ⌥ 則拷貝）、從 Finder 拖入即拷貝、⌘C / ⌘V、複製；在終端機中打開、拷貝相對路徑，並可從標籤頁「在檔案樹中顯示」；檔案被其他應用程式重新命名或搬移後，標籤頁隨之更新；同名標籤頁會顯示足以區分的資料夾；拖到視窗其他位置的檔案會直接打開；快速打開（⌘P）可按名稱，也可輸入絕對路徑（檔案直接打開，可帶 `:行`；資料夾作為工作區打開），標籤頁選單可將檔案所在資料夾作為工作區打開、支援正規表示式與包含 / 排除範圍的工作區搜尋、未命名草稿、工作階段回復、淺色 / 深色 / 跟隨系統外觀、自動儲存 |
| 介面語言 | 英文、簡體中文、繁體中文、日文、韓文、德文、法文、西班牙文、葡萄牙文（巴西）、俄文和義大利文；預設跟隨系統語言，也可在「設定」中另行指定 |

## 安裝

### Homebrew

```bash
brew tap bradzhone/tap
brew trust bradzhone/tap        # Homebrew 7 及以上版本，載入第三方 tap 前需確認一次
brew install --cask bradzhone/tap/featherview   # 使用全名：另一款同名 App Featherview 有自己的 tap
```

### 下載

從 [Releases](https://github.com/BradZhone/FeatherView/releases/latest) 下載 `FeatherView-<版本>-macos-universal.zip`，可在 Apple 晶片與 Intel 處理器的 Mac 上原生執行。解壓縮後將 **FeatherView.app** 搬移到「應用程式」資料夾。

本應用程式使用 ad-hoc 簽署，未經 Apple 公證，因此首次啟動時會被 Gatekeeper 阻擋。可透過以下任一方式允許一次：

- 先嘗試打開一次 FeatherView，然後打開 **「系統設定」→「隱私權與安全性」**，按一下 **「強制打開」**。
- 或在「終端機」中執行 `xattr -dr com.apple.quarantine /Applications/FeatherView.app`。
- 在 macOS 14 及更早版本中，也可以在 Finder 中按住 Control 鍵並按一下 FeatherView，然後選擇 **「打開」**；macOS 15 已移除此方式。

### 從原始碼建置

需要 Xcode Command Line Tools（`xcode-select --install`）。

```bash
git clone https://github.com/BradZhone/FeatherView.git
cd FeatherView
make install        # 建置並安裝到 /Applications；若該目錄無法寫入，則安裝到 ~/Applications
```

FeatherView 需要 macOS 12 或以上版本。可選擇安裝 [ripgrep](https://github.com/BurntSushi/ripgrep)，以加快內容搜尋速度。

## 使用方式

透過 **檔案 → 打開資料夾…**（⌘O）、將資料夾拖到 Dock 圖像或視窗上，或從命令列打開資料夾：

```bash
open -a FeatherView ~/projects/my-app
/Applications/FeatherView.app/Contents/MacOS/FeatherView ~/projects/my-app --open README.md --open data.csv
```

每個檔案都會以最合適的檢視打開。**顯示 → 預覽**（⇧⌘V）、**並排預覽**（⌥⌘V）和 **僅原始碼** 可在 Markdown、HTML、表格和 JSON 的呈現結果與原始碼之間切換。

**浮動工作區**：按下 ⇧⌘E（或選擇 **顯示 → 浮動工作區**），然後從面板頂部選擇資料夾。在主視窗中以右鍵按一下檔案、資料夾或標籤頁，選擇 **在浮動工作區中打開** / **移到浮動工作區** 即可送過去，也可以將標籤頁從一個視窗拖到另一個視窗。面板位於最前方時，選單列（尋找、跳至行、縮放、標籤頁、快速打開）會作用於面板。按 Esc 或快速鍵即可隱藏面板。

**分欄**：⌘\\ 分割編輯器，⌃1 / ⌃2 / ⌃3 聚焦對應的欄。按兩下標籤頁或按 ⌃⌘M，可讓目前聚焦的欄佔用大部分寬度；拖移分隔線則可手動設定欄寬。

**終端機**：⌃\` 顯示或隱藏終端機面板，⌥⌘T 打開新的終端機，**顯示 → 在此處打開終端機**（或在檔案、資料夾、標籤頁上選擇 **在終端機中打開**）會在該資料夾中啟動終端機。終端機取得焦點時，⌃C、⌃R、⌃G 等控制鍵會傳給 shell；⌘C 拷貝選取的文字。

### 鍵盤快速鍵

| 動作 | 快速鍵 | 動作 | 快速鍵 |
|---|---|---|---|
| 打開資料夾 | ⌘O | 快速打開 | ⌘P |
| 切換工作區 | ⌃R | 在工作區中搜尋 | ⇧⌘F |
| 新增文件（草稿）/ 新增檔案 | ⌘N / ⌥⌘N | 尋找 / 尋找與取代 | ⌘F / ⌥⌘F |
| 儲存 / 全部儲存 | ⌘S / ⌥⌘S | 跳至行 | ⌘L |
| 關閉標籤頁 / 重新打開已關閉的標籤頁 | ⌘W / ⇧⌘T | 預覽 / 並排預覽 | ⇧⌘V / ⌥⌘V |
| 全螢幕預覽 | ⌃⌘F | 返回 / 前進（開啟的連結） | ⌃⌘← / ⌃⌘→ |
| 浮動工作區（全域） | ⇧⌘E | 檔案樹 / 隱藏側邊欄 | ⌃⌘1 / ⌘B |
| 加入下一個相符項目 / 選取所有相符項目 | ⌘D / ⇧⌘L | 在上方 / 下方加入游標 | ⌥⌘↑ / ⌥⌘↓ |
| 將行上移 / 下移 | ⌥↑ / ⌥↓ | 向上 / 向下拷貝行 | ⇧⌥↑ / ⇧⌥↓ |
| 刪除行 | ⇧⌘K | 切換行註解 | ⌘/ |
| 摺疊 / 展開 | ⌥⌘[ / ⌥⌘] | 擴大 / 縮小選取範圍 | ⌃⇧⌘→ / ⌃⇧⌘← |
| 終端機面板 | ⌃` | 新增終端機 | ⌥⌘T |
| 分割編輯器 | ⌘\ | 聚焦第 1–3 欄 | ⌃1 / ⌃2 / ⌃3 |
| 放大目前聚焦的欄 | ⌃⌘M | 自動換行 / 迷你地圖 | ⌥⌘Z / ⌥⌘M |
| 顯示隱藏檔案 | ⇧⌘. | 放大 / 縮小 / 重設 | ⌘= / ⌘- / ⌘0 |
| 以文字 / 十六進位打開 | ⌥⌘1 / ⌥⌘2 | 設定 | ⌘, |

在浮動工作區中：⌘N 新增草稿，⇧⌘N 新增資料夾，⌘S 儲存，⌥⌘S 全部儲存，⌘W 關閉標籤頁，⇧⌘T 重新打開，⌘1…⌘9 前往指定標籤頁，⌃⇥ 或 ⇧⌘] / ⇧⌘[ 切換到下一個 / 上一個標籤頁，⌘F / ⌥⌘F 尋找 / 取代，⌘L 跳至行，⌘P 快速打開，⌘+ / ⌘- 縮放，⇧⌘V 切換原始碼 / 預覽，⌥⌘V 並排顯示，⌘B 側邊欄，⌘[ / ⌘] 返回 / 前進（在編輯器中為減少縮排 / 增加縮排），Esc 先關閉尋找列，再隱藏面板。

## 設定

**設定**（⌘,）可調整外觀（淺色、深色或跟隨系統）、介面語言、是否顯示隱藏檔案與一律隱藏的名稱（例如 `.git` 和 `.DS_Store`，可使用萬用字元）、搜尋時略過的資料夾（例如 `node_modules`）、是否遵循 `.gitignore`、自動儲存、自動換行、迷你地圖、括號與引號自動補齊、Markdown 預覽是否載入網路圖片，以及浮動工作區的快速鍵、資料夾和失去焦點時隱藏的行為。

**FeatherView → 預設應用程式…** 可選擇哪些檔案類型在 Finder 中按兩下時以 FeatherView 打開；取消勾選某個類型會回復原本的應用程式。安裝 FeatherView 本身絕不會自行變更任何預設值。

**語言**：FeatherView 提供英文、簡體中文、繁體中文、日文、韓文、德文、法文、西班牙文、葡萄牙文（巴西）、俄文和義大利文介面。首次啟動時會遵循 **「系統設定」→「一般」→「語言與地區」** 中的語言順序。若只想讓 FeatherView 使用其他語言，可在 **設定 → 語言**（⌘,）中選擇並按一下 **立即重新打開**，或在系統「語言與地區」頁面的 **「應用程式」** 下加入 FeatherView；兩處設定會保持一致。

## 專案結構

```
src/Support   在地化、全域快速鍵、分割容器與標籤頁拖放
src/App       應用程式委派、視窗、選單、標籤頁與文件、浮動工作區、設定
src/Editor    文字緩衝區（piece table）、編輯器檢視、語法突顯
src/Files     檔案樹、資料夾監看、走訪與篩選、檔案操作、類型偵測
src/Search    工作區搜尋、快速打開
src/Preview   Markdown、HTML、表格、樹狀與 Notebook 檢視；Excel 活頁簿模型
src/Viewers   圖片、SVG、PDF、十六進位、SQLite、壓縮檔、試算表與 Word 檢視器
src/Terminal  PTY 工作階段、跳脫序列解析、字元格、終端機檢視與面板
Resources     介面文字的翻譯（en、zh-Hans、zh-Hant、ja、ko、de、fr、es、pt-BR、ru、it）
tests         十組測試，從邏輯與 Markdown 解析到實際視窗、終端機和浮動工作區
tools         應用程式圖示，以及 README 截圖（make screenshots）
scripts       安裝、發行封裝、截圖、資源用量比較、在地化檢查
```

設計上的取捨請參閱 [docs/architecture.md](docs/architecture.md)。開發慣例（包括如何新增或修改使用者看到的文字）請參閱 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 常見問題

**FeatherView 免費嗎？**
免費。它以 MIT 授權條款開源，無需帳號，沒有訂閱或 App 內購買。

**支援哪些 Mac？**
macOS 12 Monterey 或以上版本。下載的檔案為通用二進位檔，可在 Apple 晶片與 Intel 處理器的 Mac 上原生執行。

**它會傳送資料嗎？**
不會。沒有遙測、帳號或更新檢查。唯一的網路請求是 Markdown 檔案所連結的網路圖片（可在「設定」中關閉），以及你打開的 HTML 頁面自行載入的內容。

**它和「快速查看」或「預覽程式」有什麼不同？**
「快速查看」一次只能顯示一個檔案，也無法編輯。FeatherView 可以打開整個資料夾，提供檔案樹、標籤頁、跨檔案搜尋和終端機；它會呈現 Markdown、表格和 JSON，並可切換到原始碼進行編輯。

**它能取代 VS Code 或 Zed 嗎？**
不能。它的定位是在完整的 IDE 旁邊閱讀和快速編輯，記憶體用量約為其十分之一，不提供語言伺服器、除錯器、Git 整合和延伸功能。

**可以打開哪些檔案？**
Markdown、HTML，CSV、TSV 與 JSON Lines，JSON、YAML、TOML 與屬性列表，Excel 活頁簿（可編輯）、Word 文件（唯讀）、SQLite 資料庫、壓縮檔，包括 SVG 和 HEIC 在內的圖片、PDF 和大型記錄檔，並為超過 40 種程式語言提供語法突顯。其他檔案會以文字、十六進位或「快速查看」打開。

**為什麼首次打開時 macOS 會顯示警告？**
發行版本使用 ad-hoc 簽署，但未經 Apple 公證。依照[安裝](#安裝)一節的說明允許一次即可。

**支援哪些語言？**
英文、簡體中文、繁體中文、日文、韓文、德文、法文、西班牙文、葡萄牙文（巴西）、俄文和義大利文。預設跟隨系統語言，也可在「設定」中另行指定。

## 已知限制

- 本應用程式未經公證，首次啟動時必須手動允許（請參閱[安裝](#安裝)）。
- 不支援語言伺服器（跳至定義、自動完成、診斷），也沒有 Git 整合。
- 單行超過 32 KB 的部分不會顯示，但仍會完整保留並可正確編輯（只有極端的壓縮程式碼才會遇到）。超過 100 萬行或 32 MB 的檔案不會自動換行。
- 無法將 `.html` 的預設應用程式設為 FeatherView，因為 macOS 將其交由預設網頁瀏覽器管理。

## 授權條款

FeatherView 以 [MIT 授權條款](LICENSE)發布。Copyright © 2026 BradZhone.
