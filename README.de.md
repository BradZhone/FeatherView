<p align="center"><img src="docs/images/icon.png" width="128" alt="FeatherView-Symbol"></p>

<h1 align="center">FeatherView</h1>

<p align="center">
Ein federleichter, nativer macOS-Arbeitsbereich zum Lesen, für Vorschauen und schnelle Bearbeitungen.<br>
Markdown, HTML, CSV, JSON, Bilder, PDFs, Datenbanken, ein Terminal und ein schwebender Notizbereich – mit wenigen Dutzend Megabyte Arbeitsspeicher.
</p>

<p align="center">
<a href="https://bradzhone.com/en/p/featherview">Website</a> ·
<a href="https://github.com/BradZhone/FeatherView/releases/latest">Download</a> ·
<a href="docs/benchmark.md">Benchmark</a> ·
<a href="docs/architecture.md">Architektur</a> ·
<a href="CHANGELOG.md">Änderungsprotokoll</a>
</p>

<p align="center">
<a href="README.md">English</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <b>Deutsch</b> · <a href="README.fr.md">Français</a> · <a href="README.es.md">Español</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.it.md">Italiano</a>
</p>

<p align="center">
<img alt="Plattform: macOS 12+" src="https://img.shields.io/badge/platform-macOS%2012%2B-lightgrey">
<img alt="Universal-Binary" src="https://img.shields.io/badge/binary-arm64%20%2B%20x86__64-lightgrey">
<img alt="Abhängigkeiten: keine" src="https://img.shields.io/badge/dependencies-none-brightgreen">
<img alt="Lizenz: MIT" src="https://img.shields.io/badge/license-MIT-blue">
</p>

<p align="center"><img src="docs/images/en/markdown.png" width="900" alt="Eine Markdown-Datei mit Quelltext und gerenderter Vorschau nebeneinander"></p>

FeatherView ist ein kostenloser Open-Source-Betrachter und -Editor für Markdown, ein Betrachter für CSV und JSON und ein schlanker Texteditor für den Mac, für macOS 12 oder neuer auf Macs mit Apple Chips und Intel-Prozessoren. Es steht in keiner Verbindung zu Featherview, einer anderen Mac-App zum Ansehen von Bildern.

## Warum FeatherView

Auf einem Entwicklungsrechner laufen bereits eine IDE, ein Browser, Container, Terminals und KI-Assistenten. Ein Großteil der übrigen Arbeit besteht einfach darin, *Dateien anzusehen*: einen von einer KI erstellten Bericht lesen, eine Konfiguration prüfen, ein Protokoll überfliegen, einen CSV-Export untersuchen. Dafür muss meist eine weitere schwergewichtige App gestartet werden.

FeatherView erledigt diese Arbeit in einem einzigen nativen Fenster:

- **Leicht.** Etwa 25–70 MB Arbeitsspeicher und ein 4 MB großes Universal-Binary – ungefähr ein Zehntel eines Electron-Editors. Geschrieben in Objective-C auf Basis von AppKit, ohne Abhängigkeiten von Drittanbietern.
- **Jede Datei in ihrer besten Form.** Eine gerenderte Seite, eine sortierbare Tabelle, ein aufklappbarer Baum, ein Bild oder ein PDF – und der Quelltext zum Bearbeiten ist nur einen Tastendruck entfernt.
- **Nur einen Blick entfernt.** Ein globaler Kurzbefehl öffnet über jeder App einen schwebenden Arbeitsbereich für Notizen und Checklisten, die neben der Arbeit griffbereit bleiben.

FeatherView ist keine IDE. Es verzichtet bewusst auf Language Server, Debugger, Git-Integration und Plug-ins und ist dafür gedacht, neben einer vollwertigen IDE zu laufen, statt sie zu ersetzen.

## Ressourcenverbrauch

Gemessen im selben Arbeitsbereich mit denselben Dateien; Median aus drei Durchläufen. Der Arbeitsspeicher entspricht dem physischen Speicherbedarf laut Aktivitätsanzeige, summiert über alle Prozesse der jeweiligen App. Methode, Rohdaten und Einschränkungen finden sich in [docs/benchmark.md](docs/benchmark.md).

| Szenario | FeatherView | VS Code | Zed | Chrome |
|---|---:|---:|---:|---:|
| Arbeitsbereich geöffnet, keine Dateien | **25 MB** | 536 MB | 133 MB | — |
| Quelltextdatei, Markdown, JSON und eine CSV-Datei mit 20.000 Zeilen | **70 MB** | 697 MB | 149 MB | — |
| 50 MB große Protokolldatei | **49 MB** | 723 MB | 266 MB | — |
| Von einer KI erstellter HTML-Bericht | **98 MB** | — | — | 201 MB |
| Größe der App | **4 MB** | 659 MB | 176 MB | 1,5 GB |

<sub>Apple M4, 16 GB, macOS 15.5. FeatherView 1.0.1; VS Code 1.107.1 und Zed 1.27.0 mit neuen Profilen und ohne Erweiterungen; Chrome 158. Der Vergleich spiegelt den Aufwand für Ansehen und leichtes Bearbeiten wider; VS Code und Zed bieten deutlich mehr Funktionen.</sub>

## Highlights

### Ein schwebender Arbeitsbereich, nur einen Kurzbefehl entfernt

<p align="center"><img src="docs/images/en/float-demo.gif" width="900" alt="Umschalt-Befehl-E über der laufenden Arbeit drücken: Der schwebende Arbeitsbereich erscheint, eine Aufgabe wird in der Vorschau abgehakt, im Quelltext wird eine neue hinzugefügt, wobei der Zeilenschalter das Kästchen übernimmt, und der Bereich wird wieder ausgeblendet"></p>

**⇧⌘E** in einer beliebigen App drücken, und ein kleiner, stets im Vordergrund liegender Bereich mit eigenem Ordner, Dateibaum und Tabs erscheint; erneutes Drücken (oder Esc) blendet ihn aus, und der Fokus kehrt dorthin zurück, wo er vorher war.

- Mehrere Ordner, umschaltbar über die Kopfzeile des Bereichs; Tabs und Position bleiben über Neustarts hinweg erhalten.
- Bearbeiten wie im Hauptfenster – automatisches Speichern, mit ⌘N erstellte Entwürfe werden erst gespeichert, wenn Sie es wünschen; im Dateibaum Erstellen, Umbenennen und In den Papierkorb legen, Bewegen per Drag & Drop (⌥ kopiert), Ablegen aus dem Finder sowie ⌘C / ⌘V.
- Quelltext oder gerenderte Ansicht pro Datei; Aufgabenkästchen lassen sich direkt in der Vorschau abhaken.
- Optional ausblenden, sobald an eine andere Stelle geklickt wird. Der Kurzbefehl lässt sich in den Einstellungen ändern.

### Editorspalten und ein echtes Terminal

![Zwei Editorspalten mit einem Terminalbereich darunter](docs/images/en/split.png)

Bis zu drei Editorspalten und drei Terminalspalten, jeweils mit eigenen Tabs. Einen Tab an den Rand einer Spalte ziehen, um zu teilen, oder in die Mitte, um zusammenzuführen. ⌃\` öffnet einen Terminalbereich mit Ihrer Login-Shell – Truecolor, Mausunterstützung, IME-Eingabe –, und beim Verschieben eines Terminals zwischen Bereich und Tab bleibt die Sitzung erhalten.

### Daten als Daten

| CSV als sortierbare, filterbare Tabelle | JSON-Quelltext neben einem aufklappbaren Baum |
|---|---|
| ![CSV-Tabelle](docs/images/en/table.png) | ![JSON-Baum](docs/images/en/json.png) |

## Anwendungsfälle

- **KI-Ergebnisse prüfen.** HTML-Berichte werden mit ihren Stilen und Skripten dargestellt, Markdown wird nativ gesetzt, Notebooks zeigen Zellen und Ausgaben, und generierte CSV- oder JSON-Dateien öffnen sich als Tabellen und Bäume.
- **Notizen und Checklisten neben der Arbeit.** Einen Ordner mit Markdown-Notizen im schwebenden Arbeitsbereich ablegen; Listen werden mit dem Zeilenschalter fortgesetzt, und Kästchen lassen sich in der Vorschau abhaken.
- **Protokolle.** Dateien mit Hunderten Megabyte öffnen sofort (per Memory-Mapping); Zeilenumbruch, „Gehe zu Zeile“ und Suchen funktionieren auch bei dieser Größe.
- **Daten untersuchen.** CSV, TSV und JSON Lines werden zu Tabellen; SQLite-Datenbanken lassen sich schreibgeschützt durchsuchen und abfragen; JSON und Property Lists werden zu Bäumen.
- **Konfiguration.** YAML, TOML, JSON, `.env`, Dockerfiles und Shell-Skripte werden hervorgehoben und lassen sich schnell bearbeiten.
- **Rechner mit wenig Arbeitsspeicher.** Die IDE zum Schreiben und Debuggen behalten; alles, was nur gelesen werden muss, hier öffnen.
## Funktionen

| Bereich | Möglichkeiten |
|---|---|
| Text und Code | Widerrufen/Wiederholen, Suchen und Ersetzen, Gehe zu Zeile; mehrere Cursor (⌥-Klick, ⌘D, ⇧⌘L, Spaltenauswahl) und Zeilenbefehle (bewegen, kopieren, löschen, verbinden, sortieren, kommentieren); automatisch geschlossene Klammern und Anführungszeichen, Klammerzuordnung; Code-Faltung, Einrückungslinien, sichtbarer Leerraum; Zeilenumbruch (berücksichtigt Wörter, CJK-Text und Einrückung); Minimap; Syntaxhervorhebung für mehr als 40 Sprachen; Codierungen werden erkannt und unverändert zurückgeschrieben (UTF-8, UTF-16, GB18030, Big5, Shift-JIS, EUC-KR, Windows-1252); CRLF bleibt erhalten; Zeichenzahl für die Datei und die Auswahl |
| Markdown | Native Darstellung (Tabellen, Code, Bilder, Badges, Front Matter); Layouts mit Quelltext, nebeneinander und Vorschau mit synchronisiertem Scrollen; Vollbildvorschau (⌃⌘F); Links werden im selben Tab geöffnet, mit Zurück und Vorwärts (⌃⌘← / ⌃⌘→); Aufgabenkästchen lassen sich in der Vorschau abhaken, auch einfache `[ ]`-Zeilen; Listen und Aufgabenkästchen werden mit dem Zeilenschalter fortgesetzt (Esc nimmt die neue Markierung zurück) |
| HTML | Darstellung mit WebKit, inklusive Skripten und lokalen Ressourcen; Quelltextansicht daneben |
| CSV, TSV, JSON Lines | Tabellenansicht mit Sortieren, Filtern pro Spalte, Kopieren als TSV und Sprung zum Quelltext; bis zu 500.000 Zeilen |
| JSON, plist, Notebooks | Aufklappbarer Baum, der die Reihenfolge der Schlüssel beibehält, mit Pfaden und Zeilennummern; Zellen und Ausgaben von `.ipynb`-Dateien |
| Bilder, SVG, PDF | Zoomen (auch mit ⌘ und Scrollen) und Drehen; Vektor-SVG; PDF-Miniaturen, zweiseitiges Layout und Suche |
| Excel und Word | Tabellenansicht mit Formaten, verbundenen Zellen, fixierten Bereichen und Blatt-Tabs; beim Bearbeiten werden nur geänderte Zellen zurückgeschrieben; Seitenansicht für Word (schreibgeschützt) mit „In Pages / Word öffnen“ |
| SQLite und Archive | Schreibgeschützte Tabellen, Ansichten, Schema und freie SQL-Abfragen; Inhaltsverzeichnisse von zip, tar.gz, 7z, rar, jar, apk, whl, deb und iso mit Entpacken einzelner Einträge |
| Terminal | Login-Shell in einem unteren Bereich oder in einem Tab; ANSI mit 16 und 256 Farben sowie Truecolor; Mausunterstützung, Bracketed Paste, IME-Eingabe; ⌘-Klick öffnet eine Webadresse oder einen Dateipfad (`file:line:col` aus einer Compilerausgabe öffnet an dieser Zeile); abgelegte oder eingesetzte Dateien werden als Pfade in Anführungszeichen eingegeben; ⌘K löscht; Sitzungen bleiben beim Verschieben zwischen Bereich und Tab erhalten |
| Geteilte Ansicht | Bis zu drei Editorspalten und drei Terminalspalten, jeweils mit eigener Tableiste; Tabs ziehen, um zu teilen, zusammenzuführen oder neu anzuordnen, ohne Dokumente oder den Terminalzustand zu verlieren |
| Schwebender Arbeitsbereich | Globaler Kurzbefehl (standardmäßig ⇧⌘E), eigene Ordner, Dateibaum, Tabs und Entwürfe; Bearbeiten mit automatischem Speichern; Suchen und Ersetzen, Gehe zu Zeile, Zoomen; Quelltext, Vorschau oder beides nebeneinander; Bilder, PDFs und binäre Property Lists; der Dateibaum nimmt Drag & Drop, Ablegen aus dem Finder sowie ⌘C / ⌘V an; Tabs lassen sich per Drag & Drop zwischen ihm und dem Hauptfenster verschieben; optional Ausblenden bei Fokusverlust |
| Arbeitsbereich | Dateibaum, der externen Änderungen folgt, Mehrfachauswahl und Stapelvorgänge; Bewegen per Drag & Drop (⌥ kopiert), Ablegen aus dem Finder zum Hineinkopieren, ⌘C / ⌘V, Duplizieren; „Im Terminal öffnen“, „Relativen Pfad kopieren“ und „Im Dateibaum zeigen“ aus einem Tab; Tabs folgen Dateien, die von anderen Apps umbenannt oder bewegt werden; gleichnamige Tabs zeigen die Ordner an, durch die sie sich unterscheiden; an anderer Stelle auf das Fenster abgelegte Dateien werden geöffnet; Schnell öffnen (⌘P) nach Namen oder nach einem getippten absoluten Pfad (eine Datei wird geöffnet, auch mit `:Zeile`; ein Ordner wird zum Arbeitsbereich), ein Tab-Menü, das den übergeordneten Ordner zum Arbeitsbereich macht, Suche im Arbeitsbereich mit regulären Ausdrücken und Ein-/Ausschlussbereichen, unbenannte Entwürfe, Wiederherstellen der Sitzung, Erscheinungsbild hell/dunkel/wie System, automatisches Speichern |
| Sprachen | Englisch, vereinfachtes und traditionelles Chinesisch, Japanisch, Koreanisch, Deutsch, Französisch, Spanisch, Portugiesisch (Brasilien), Russisch und Italienisch; folgt standardmäßig der Systemsprache oder wird in den Einstellungen festgelegt |

## Installation

### Homebrew

```bash
brew tap bradzhone/tap
brew trust bradzhone/tap        # Homebrew 7 und neuer fragen einmalig nach, bevor ein Tap eines Drittanbieters geladen wird
brew install --cask bradzhone/tap/featherview   # voller Name: eine andere App namens Featherview hat einen eigenen Tap
```

### Download

`FeatherView-<version>-macos-universal.zip` von [Releases](https://github.com/BradZhone/FeatherView/releases/latest) laden. Die App läuft nativ auf Macs mit Apple Chips und Intel-Prozessoren. Das Archiv entpacken und **FeatherView.app** in den Ordner „Programme“ bewegen.

Die App ist ad-hoc signiert und nicht von Apple notarisiert, daher blockiert Gatekeeper den ersten Start. Auf eine der folgenden Arten lässt sie sich einmalig erlauben:

- FeatherView einmal zu öffnen versuchen, dann **Systemeinstellungen → Datenschutz & Sicherheit** öffnen und auf **Dennoch öffnen** klicken.
- Oder im Terminal `xattr -dr com.apple.quarantine /Applications/FeatherView.app` ausführen.
- Unter macOS 14 und älter funktioniert auch, im Finder bei gedrückter Control-Taste auf FeatherView zu klicken und **Öffnen** zu wählen; macOS 15 hat diesen Weg entfernt.

### Aus dem Quellcode erstellen

Erfordert die Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/BradZhone/FeatherView.git
cd FeatherView
make install        # erstellt und installiert nach /Applications oder, falls dort nicht beschreibbar, nach ~/Applications
```

FeatherView erfordert macOS 12 oder neuer. Die Installation von [ripgrep](https://github.com/BurntSushi/ripgrep) ist optional und beschleunigt die Inhaltssuche.

## Verwendung

Einen Ordner öffnen über **Datei → Ordner öffnen …** (⌘O), durch Ablegen auf dem Dock-Symbol oder dem Fenster oder über die Befehlszeile:

```bash
open -a FeatherView ~/projects/my-app
/Applications/FeatherView.app/Contents/MacOS/FeatherView ~/projects/my-app --open README.md --open data.csv
```

Jede Datei öffnet sich in der passenden Ansicht. **Darstellung → Vorschau** (⇧⌘V), **Vorschau nebeneinander** (⌥⌘V) und **Nur Quelltext** wechseln bei Markdown, HTML, Tabellen und JSON zwischen gerenderter Form und Quelltext.

**Schwebender Arbeitsbereich.** ⇧⌘E drücken (oder **Darstellung → Schwebender Arbeitsbereich** wählen) und dann in der Kopfzeile des Bereichs einen Ordner auswählen. Im Hauptfenster mit der rechten Maustaste auf eine Datei, einen Ordner oder einen Tab klicken und **Im schwebenden Arbeitsbereich öffnen** / **In den schwebenden Arbeitsbereich bewegen** wählen, um das Objekt dorthin zu übergeben, oder einen Tab aus einem Fenster in das andere ziehen. Solange der Bereich im Vordergrund ist, wirkt die Menüleiste (Suchen, Gehe zu Zeile, Zoomen, Tabs, Schnell öffnen) auf den Bereich. Esc oder der Kurzbefehl blendet den Bereich aus.

**Spalten.** ⌘\\ teilt den Editor, und ⌃1 / ⌃2 / ⌃3 fokussieren eine Spalte. Ein Doppelklick auf einen Tab oder ⌃⌘M lässt die fokussierte Spalte den größten Teil der Breite einnehmen; durch Ziehen einer Trennlinie werden die Breiten manuell festgelegt.

**Terminal.** ⌃\` blendet den Terminalbereich ein oder aus, ⌥⌘T öffnet ein neues Terminal, und **Darstellung → Terminal hier öffnen** (oder **Im Terminal öffnen** für eine Datei, einen Ordner oder einen Tab) startet eines in diesem Ordner. In einem fokussierten Terminal gehen Steuertasten wie ⌃C, ⌃R und ⌃G an die Shell; ⌘C kopiert eine Auswahl.

### Tastaturkurzbefehle

| Aktion | Kurzbefehl | Aktion | Kurzbefehl |
|---|---|---|---|
| Ordner öffnen | ⌘O | Schnell öffnen | ⌘P |
| Arbeitsbereich wechseln | ⌃R | Im Arbeitsbereich suchen | ⇧⌘F |
| Neues Dokument (Entwurf) / neue Datei | ⌘N / ⌥⌘N | Suchen / Suchen und ersetzen | ⌘F / ⌥⌘F |
| Speichern / Alle speichern | ⌘S / ⌥⌘S | Gehe zu Zeile | ⌘L |
| Tab schließen / Geschlossenen Tab wieder öffnen | ⌘W / ⇧⌘T | Vorschau / Vorschau nebeneinander | ⇧⌘V / ⌥⌘V |
| Vollbildvorschau | ⌃⌘F | Zurück / vorwärts (gefolgte Links) | ⌃⌘← / ⌃⌘→ |
| Schwebender Arbeitsbereich (global) | ⇧⌘E | Dateibaum / Seitenleiste ausblenden | ⌃⌘1 / ⌘B |
| Nächstes Vorkommen hinzufügen / alle auswählen | ⌘D / ⇧⌘L | Cursor oberhalb / unterhalb hinzufügen | ⌥⌘↑ / ⌥⌘↓ |
| Zeile nach oben / unten bewegen | ⌥↑ / ⌥↓ | Zeile nach oben / unten kopieren | ⇧⌥↑ / ⇧⌥↓ |
| Zeile löschen | ⇧⌘K | Zeilenkommentar ein/aus | ⌘/ |
| Einklappen / aufklappen | ⌥⌘[ / ⌥⌘] | Auswahl erweitern / verkleinern | ⌃⇧⌘→ / ⌃⇧⌘← |
| Terminalbereich | ⌃` | Neues Terminal | ⌥⌘T |
| Editor teilen | ⌘\ | Spalte 1–3 fokussieren | ⌃1 / ⌃2 / ⌃3 |
| Fokussierte Spalte maximieren | ⌃⌘M | Zeilenumbruch / Minimap | ⌥⌘Z / ⌥⌘M |
| Unsichtbare Dateien einblenden | ⇧⌘. | Vergrößern / verkleinern / zurücksetzen | ⌘= / ⌘- / ⌘0 |
| Als Text / Hex öffnen | ⌥⌘1 / ⌥⌘2 | Einstellungen | ⌘, |

Im schwebenden Arbeitsbereich: ⌘N neuer Entwurf, ⇧⌘N neuer Ordner, ⌘S speichern, ⌥⌘S alle speichern, ⌘W Tab schließen, ⇧⌘T wieder öffnen, ⌘1…⌘9 zu einem Tab wechseln, ⌃⇥ oder ⇧⌘] / ⇧⌘[ nächster / vorheriger Tab, ⌘F / ⌥⌘F suchen / ersetzen, ⌘L Gehe zu Zeile, ⌘P Schnell öffnen, ⌘+ / ⌘- zoomen, ⇧⌘V Quelltext / Vorschau, ⌥⌘V nebeneinander, ⌘B Seitenleiste, ⌘[ / ⌘] zurück / vorwärts (im Editor ausrücken / einrücken), Esc schließt die Suchleiste und blendet danach den Bereich aus.

## Konfiguration

**Einstellungen** (⌘,) legt Folgendes fest: das Erscheinungsbild (hell, dunkel oder wie System), die Sprache der Benutzeroberfläche, unsichtbare Dateien und Namen, die immer ausgeblendet werden (zum Beispiel `.git` und `.DS_Store`, Platzhalter erlaubt), Ordner, die bei der Suche übersprungen werden (zum Beispiel `node_modules`), ob `.gitignore` berücksichtigt wird, automatisches Speichern, Zeilenumbruch, die Minimap, das automatische Schließen von Klammern und Anführungszeichen, ob die Markdown-Vorschau Bilder aus dem Internet lädt, sowie Kurzbefehl, Ordner und Ausblenden bei Fokusverlust für den schwebenden Arbeitsbereich.

Unter **FeatherView → Standard-Apps …** lässt sich festlegen, welche Dateitypen sich bei einem Doppelklick im Finder in FeatherView öffnen; wird die Auswahl für einen Typ aufgehoben, wird die bisherige App wiederhergestellt. Die Installation von FeatherView ändert von sich aus niemals eine Standardeinstellung.

**Sprache.** FeatherView ist auf Englisch, vereinfachtem Chinesisch, traditionellem Chinesisch, Japanisch, Koreanisch, Deutsch, Französisch, Spanisch, Portugiesisch (Brasilien), Russisch und Italienisch verfügbar. Beim ersten Start folgt es der Sprachreihenfolge unter **Systemeinstellungen → Allgemein → Sprache & Region**. Um nur für FeatherView eine andere Sprache zu verwenden, diese unter **Einstellungen → Sprache** (⌘,) auswählen und auf **Jetzt neu öffnen** klicken oder FeatherView auf der Seite „Sprache & Region“ der Systemeinstellungen unter **Apps** hinzufügen; beide Einstellungen bleiben synchron.

## Projektstruktur

```
src/Support   Lokalisierung, globaler Kurzbefehl, geteilter Container und Drag & Drop von Tabs
src/App       App-Delegate, Fenster, Menüs, Tabs und Dokumente, schwebender Arbeitsbereich, Einstellungen
src/Editor    Textpuffer (Piece Table), Editoransicht, Syntaxhervorhebung
src/Files     Dateibaum, Ordnerüberwachung, Durchlaufen und Filtern, Dateivorgänge, Typerkennung
src/Search    Suche im Arbeitsbereich, Schnell öffnen
src/Preview   Markdown-, HTML-, Tabellen-, Baum- und Notebook-Ansichten; das Excel-Arbeitsmappenmodell
src/Viewers   Betrachter für Bilder, SVG, PDF, Hex, SQLite, Archive, Tabellenkalkulationen und Word
src/Terminal  PTY-Sitzungen, Escape-Sequenz-Parser, Zellraster, Terminalansicht und -bereich
Resources     Lokalisierte Texte (en, zh-Hans, zh-Hant, ja, ko, de, fr, es, pt-BR, ru, it)
tests         Zehn Testsuiten, von Logik und Markdown-Parsing bis zu echten Fenstern, Terminals und dem schwebenden Arbeitsbereich
tools         App-Symbol und die README-Bildschirmfotos (make screenshots)
scripts       Installation, Release-Pakete, Bildschirmfotos, Benchmark, Lokalisierungsprüfung
```

Designentscheidungen sind in [docs/architecture.md](docs/architecture.md) beschrieben. Entwicklungskonventionen, einschließlich des Hinzufügens oder Änderns von Texten der Benutzeroberfläche, stehen in [CONTRIBUTING.md](CONTRIBUTING.md).

## Häufige Fragen

**Ist FeatherView kostenlos?**
Ja. Es ist Open Source unter der MIT-Lizenz, ohne Konto, Abonnement oder In-App-Käufe.

**Auf welchen Macs läuft es?**
macOS 12 Monterey oder neuer. Der Download ist ein Universal-Binary, das nativ auf Macs mit Apple Chips und Intel-Prozessoren läuft.

**Sendet es Daten?**
Nein. Es gibt keine Telemetrie, kein Konto und keine Suche nach Updates. Die einzigen Netzwerkanfragen sind Bilder aus dem Internet, auf die eine Markdown-Datei verweist (in den Einstellungen abschaltbar), und das, was eine geöffnete HTML-Seite selbst lädt.

**Was unterscheidet es von „Übersicht“ oder der App „Vorschau“?**
„Übersicht“ zeigt jeweils nur eine Datei und kann sie nicht bearbeiten. FeatherView hält einen Ordner mit Dateibaum, Tabs, dateiübergreifender Suche und Terminal geöffnet, stellt Markdown, Tabellen und JSON gerendert dar und wechselt zum Bearbeiten in den Quelltext.

**Ersetzt es VS Code oder Zed?**
Nein. Es ist zum Lesen und für schnelle Änderungen neben einer vollwertigen IDE gedacht und braucht dabei etwa ein Zehntel des Arbeitsspeichers. Es hat keine Language Server, keinen Debugger, keine Git-Integration und keine Erweiterungen.

**Welche Dateien kann es öffnen?**
Markdown, HTML, CSV, TSV und JSON Lines, JSON, YAML, TOML und Property Lists, Excel-Arbeitsmappen (mit Bearbeitung), Word-Dokumente (schreibgeschützt), SQLite-Datenbanken, Archive, Bilder einschließlich SVG und HEIC, PDFs und große Protokolldateien, dazu Syntaxhervorhebung für mehr als 40 Programmiersprachen. Andere Dateien öffnen sich als Text, als Hex oder in „Übersicht“.

**Warum warnt macOS beim ersten Öffnen?**
Die Releases sind ad-hoc signiert, aber nicht von Apple notarisiert. Der Start lässt sich einmalig erlauben, wie unter [Installation](#installation) beschrieben.

**Welche Sprachen werden unterstützt?**
Englisch, vereinfachtes und traditionelles Chinesisch, Japanisch, Koreanisch, Deutsch, Französisch, Spanisch, Portugiesisch (Brasilien), Russisch und Italienisch. FeatherView folgt der Systemsprache oder der in den Einstellungen gewählten Sprache.

## Einschränkungen

- Die App ist nicht notarisiert; der erste Start muss manuell erlaubt werden (siehe [Installation](#installation)).
- Es gibt keine Unterstützung für Language Server (Gehe zu Definition, Vervollständigung, Diagnosen) und keine Git-Integration.
- Zeichen jenseits von 32 KB in einer einzelnen Zeile werden nicht angezeigt, bleiben aber erhalten und werden korrekt bearbeitet (nur bei extrem minifiziertem Code relevant). Dateien mit mehr als einer Million Zeilen oder 32 MB werden nicht umbrochen.
- `.html` kann nicht als Standard für FeatherView festgelegt werden, da macOS diesen Typ fest mit dem Standard-Webbrowser verknüpft.

## Lizenz

FeatherView wird unter der [MIT-Lizenz](LICENSE) veröffentlicht. Copyright © 2026 BradZhone.
