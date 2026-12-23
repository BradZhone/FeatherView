<p align="center"><img src="docs/images/icon.png" width="128" alt="Icona di FeatherView"></p>

<h1 align="center">FeatherView</h1>

<p align="center">
Un’area di lavoro nativa per macOS, leggera come una piuma, per leggere, visualizzare in anteprima e fare modifiche rapide.<br>
Markdown, HTML, CSV, JSON, immagini, PDF, database, un terminale e un pannello fluttuante per le note — in poche decine di megabyte di memoria.
</p>

<p align="center">
<a href="https://bradzhone.com/en/p/featherview">Sito web</a> ·
<a href="https://github.com/BradZhone/FeatherView/releases/latest">Download</a> ·
<a href="docs/benchmark.md">Benchmark</a> ·
<a href="docs/architecture.md">Architettura</a> ·
<a href="CHANGELOG.md">Registro delle modifiche</a>
</p>

<p align="center">
<a href="README.md">English</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.de.md">Deutsch</a> · <a href="README.fr.md">Français</a> · <a href="README.es.md">Español</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <b>Italiano</b>
</p>

<p align="center">
<img alt="Piattaforma: macOS 12+" src="https://img.shields.io/badge/platform-macOS%2012%2B-lightgrey">
<img alt="Binario universale" src="https://img.shields.io/badge/binary-arm64%20%2B%20x86__64-lightgrey">
<img alt="Dipendenze: nessuna" src="https://img.shields.io/badge/dependencies-none-brightgreen">
<img alt="Licenza: MIT" src="https://img.shields.io/badge/license-MIT-blue">
</p>

<p align="center"><img src="docs/images/en/markdown.png" width="900" alt="Un file Markdown con il sorgente e l’anteprima resa affiancati"></p>

FeatherView è un visualizzatore ed editor Markdown, visualizzatore CSV e JSON ed editor di testo leggero, gratuito e open source, per Mac con macOS 12 o versioni successive, su Apple silicon e Intel. Non ha alcun legame con Featherview, un’altra app per Mac dedicata alla visualizzazione di immagini.

## Perché FeatherView

Una macchina di sviluppo esegue già un IDE, un browser, container, terminali e assistenti di IA. Gran parte del lavoro restante consiste semplicemente nel *guardare file*: leggere un report generato dall’IA, controllare una configurazione, scorrere un log, esaminare un’esportazione CSV. Ognuna di queste attività di solito richiede di avviare un’altra app pesante.

FeatherView svolge questo lavoro in un’unica finestra nativa:

- **Leggero.** Circa 25–70 MB di memoria e un binario universale di 4 MB — all’incirca un decimo di un editor basato su Electron. Scritto in Objective-C su AppKit, senza dipendenze di terze parti.
- **Ogni file nella sua forma migliore.** Una pagina resa, una tabella ordinabile, un albero comprimibile, un’immagine o un PDF — con il sorgente a un tasto di distanza per la modifica.
- **A portata di sguardo.** Un’abbreviazione globale apre un’area di lavoro fluttuante sopra qualsiasi app, per le note e le liste di controllo da tenere accanto al lavoro.

FeatherView non è un IDE. Non dispone deliberatamente di language server, debugger, integrazione con Git o plugin, ed è pensato per affiancare un IDE completo anziché sostituirlo.

## Uso delle risorse

Misurato sulla stessa area di lavoro con gli stessi file; mediana di tre esecuzioni. La memoria è l’impronta fisica mostrata in Monitoraggio Attività, sommata su tutti i processi di ciascuna applicazione. Consulta [docs/benchmark.md](docs/benchmark.md) per il metodo, i dati grezzi e le avvertenze.

| Scenario | FeatherView | VS Code | Zed | Chrome |
|---|---:|---:|---:|---:|
| Area di lavoro aperta, nessun file | **25 MB** | 536 MB | 133 MB | — |
| File sorgente, Markdown, JSON e un CSV di 20.000 righe | **70 MB** | 697 MB | 149 MB | — |
| File di log da 50 MB | **49 MB** | 723 MB | 266 MB | — |
| Report HTML generato dall’IA | **98 MB** | — | — | 201 MB |
| Dimensioni dell’applicazione | **4 MB** | 659 MB | 176 MB | 1,5 GB |

<sub>Apple M4, 16 GB, macOS 15.5. FeatherView 1.0.1; VS Code 1.107.1 e Zed 1.27.0 con profili nuovi e senza estensioni; Chrome 158. Il confronto riflette il costo della visualizzazione e delle modifiche leggere; VS Code e Zed offrono funzionalità sensibilmente più ampie.</sub>

## In evidenza

### Un’area di lavoro fluttuante, a un’abbreviazione di distanza

<p align="center"><img src="docs/images/en/float-demo.gif" width="900" alt="Premendo Maiuscole-Comando-E sopra il proprio lavoro compare l’area di lavoro fluttuante: un’attività viene spuntata nell’anteprima, una nuova viene aggiunta nel sorgente con Invio che riporta la casella, e il pannello viene chiuso"></p>

Premi **⇧⌘E** da qualsiasi app e compare un piccolo pannello sempre in primo piano, con cartella, albero dei file e schede propri; premilo di nuovo (o premi Esc) e scompare, riportando lo stato attivo dove eri.

- Più cartelle, selezionabili dall’intestazione del pannello; schede e posizione vengono conservate tra un avvio e l’altro.
- Modifica come nella finestra principale — salvataggio automatico, bozze ⌘N salvate solo quando lo decidi tu; nel suo albero: nuovo / rinomina / cestino, trascinamento per spostare (⌥ copia), rilascio dal Finder e ⌘C / ⌘V.
- Vista sorgente o resa per ogni file; le caselle delle attività si possono spuntare direttamente nell’anteprima.
- Facoltativamente si nasconde non appena fai clic altrove. L’abbreviazione è configurabile in Impostazioni.

### Colonne dell’editor e un vero terminale

![Due colonne dell’editor con un pannello del terminale sotto](docs/images/en/split.png)

Fino a tre colonne dell’editor e tre colonne di terminale, ciascuna con le proprie schede. Trascina una scheda sul bordo di una colonna per dividerla, al centro per unirla. ⌃\` apre un pannello del terminale che esegue la tua shell di login — truecolor, mouse reporting, input IME — e spostare un terminale tra il pannello e una scheda mantiene la sessione.

### I dati come dati

| CSV come tabella ordinabile e filtrabile | Sorgente JSON accanto a un albero comprimibile |
|---|---|
| ![Tabella CSV](docs/images/en/table.png) | ![Albero JSON](docs/images/en/json.png) |

## Casi d’uso

- **Revisione dell’output dell’IA.** I report HTML vengono resi con i loro stili e script, il Markdown viene impaginato in modo nativo, i notebook mostrano celle e output, e i CSV o JSON generati si aprono come tabelle e alberi.
- **Note e liste di controllo accanto al lavoro.** Tieni una cartella di note Markdown nell’area di lavoro fluttuante; gli elenchi proseguono con Invio e le caselle si spuntano dall’anteprima.
- **Log.** I file di centinaia di megabyte si aprono all’istante (mappati in memoria); a capo automatico, vai alla riga e ricerca funzionano anche a queste dimensioni.
- **Ispezione dei dati.** CSV, TSV e JSON Lines diventano tabelle; i database SQLite si possono sfogliare e interrogare in sola lettura; JSON ed elenchi di proprietà diventano alberi.
- **Configurazione.** YAML, TOML, JSON, `.env`, Dockerfile e script di shell vengono evidenziati e si modificano rapidamente.
- **Macchine con poca memoria.** Tieni l’IDE per scrivere e fare debug; apri qui tutto ciò che va solo letto.
## Funzionalità

| Ambito | Funzionalità |
|---|---|
| Testo e codice | Annulla/ripristina, trova e sostituisci, vai alla riga; cursori multipli (⌥-clic, ⌘D, ⇧⌘L, selezione per colonne) e comandi di riga (sposta, copia, elimina, unisci, ordina, commenta); chiusura automatica di parentesi e virgolette, corrispondenza delle parentesi; compressione del codice, guide di rientro, spazi vuoti visibili; a capo automatico (consapevole di parole, CJK e rientro); minimappa; evidenziazione per oltre 40 linguaggi; codifiche rilevate e risalvate invariate (UTF-8, UTF-16, GB18030, Big5, Shift-JIS, EUC-KR, Windows-1252); CRLF preservato; conteggio dei caratteri del file e della selezione |
| Markdown | Resa nativa (tabelle, codice, immagini, badge, front matter); layout sorgente, affiancato e anteprima con scorrimento sincronizzato; anteprima a tutto schermo (⌃⌘F); link seguiti nella stessa scheda con indietro e avanti (⌃⌘← / ⌃⌘→); caselle delle attività spuntate dall’anteprima, comprese le righe con un semplice `[ ]`; elenchi e caselle proseguono con Invio (Esc annulla il nuovo marcatore) |
| HTML | Resa WebKit con script e risorse locali; vista sorgente affiancata |
| CSV, TSV, JSON Lines | Vista tabella con ordinamento, filtro per colonna, copia come TSV e salto al sorgente; fino a 500.000 righe |
| JSON, plist, notebook | Albero comprimibile che preserva l’ordine delle chiavi, con percorsi e numeri di riga; celle e output di `.ipynb` |
| Immagini, SVG, PDF | Zoom (anche con ⌘ e scorrimento) e rotazione; SVG vettoriale; miniature PDF, layout a due pagine e ricerca |
| Excel e Word | Vista foglio di calcolo con formati, celle unite, riquadri bloccati e schede dei fogli, con modifiche che riscrivono solo le celle cambiate; vista pagina Word (sola lettura) con «Apri in Pages / Word» |
| SQLite e archivi | Tabelle, viste, schema e SQL ad hoc in sola lettura; elenchi di zip, tar.gz, 7z, rar, jar, apk, whl, deb, iso con estrazione di singoli elementi |
| Terminale | Shell di login in un pannello inferiore o in una scheda; ANSI a 16 colori, 256 colori e truecolor; mouse reporting, bracketed paste, input IME; ⌘-clic apre un indirizzo web o un percorso di file (`file:line:col` di un compilatore apre quella riga); i file rilasciati o incollati vengono inseriti come percorsi tra virgolette; ⌘K pulisce lo schermo; le sessioni sopravvivono allo spostamento tra pannello e scheda |
| Vista divisa | Fino a tre colonne dell’editor e tre colonne di terminale, ciascuna con la propria barra delle schede; trascina le schede per dividere, unire o riordinare senza perdere documenti o stato del terminale |
| Area di lavoro fluttuante | Abbreviazione globale (predefinita ⇧⌘E), con cartelle, albero, schede e bozze propri; modifica con salvataggio automatico; trova e sostituisci, vai alla riga, zoom; sorgente, anteprima o affiancato; immagini, PDF ed elenchi di proprietà binari; il suo albero accetta trascinamenti, rilasci dal Finder e ⌘C / ⌘V; le schede si spostano tra il pannello e la finestra principale trascinandole; occultamento facoltativo alla perdita dello stato attivo |
| Area di lavoro | Albero dei file che segue le modifiche esterne, selezione multipla e operazioni in blocco; trascinamento per spostare (⌥ copia), rilascio dal Finder per copiare all’interno, ⌘C / ⌘V, Duplica; Apri nel terminale, Copia percorso relativo, Mostra nell’albero dei file da una scheda; le schede seguono i file rinominati o spostati da altre app; le schede con lo stesso nome mostrano le cartelle che le distinguono; i file rilasciati in altri punti della finestra vengono aperti; Apertura rapida (⌘P) per nome o per un percorso assoluto digitato (un file si apre, anche a `:riga`; una cartella diventa l’area di lavoro), il menu di una scheda può aprire la cartella che la contiene come area di lavoro, ricerca nell’area di lavoro con espressioni regolari e ambiti di inclusione/esclusione, bozze senza nome, ripristino della sessione, aspetto chiaro/scuro/sistema, salvataggio automatico |
| Lingue | Inglese, cinese semplificato e tradizionale, giapponese, coreano, tedesco, francese, spagnolo, portoghese (Brasile), russo e italiano; segue la lingua di sistema per impostazione predefinita, oppure si imposta in Impostazioni |

## Installazione

### Homebrew

```bash
brew tap bradzhone/tap
brew trust bradzhone/tap        # Homebrew 7 e versioni successive chiedono conferma una volta prima di caricare un tap di terze parti
brew install --cask bradzhone/tap/featherview   # nome completo: un’altra app chiamata Featherview ha un proprio tap
```

### Download

Scarica `FeatherView-<version>-macos-universal.zip` da [Releases](https://github.com/BradZhone/FeatherView/releases/latest). Funziona in modo nativo sui Mac con Apple silicon e Intel. Decomprimi l’archivio e sposta **FeatherView.app** nella cartella Applicazioni.

L’applicazione ha una firma ad hoc e non è autenticata da Apple, quindi Gatekeeper ne blocca il primo avvio. Consentilo una volta con uno dei metodi seguenti:

- Prova ad aprire FeatherView una volta, quindi apri **Impostazioni di Sistema → Privacy e sicurezza** e fai clic su **Apri comunque**.
- Oppure esegui `xattr -dr com.apple.quarantine /Applications/FeatherView.app` in Terminale.
- Su macOS 14 e versioni precedenti funziona anche fare Control-clic su FeatherView nel Finder e scegliere **Apri**; macOS 15 ha rimosso questa scorciatoia.

### Compilazione dal sorgente

Richiede gli Strumenti da riga di comando di Xcode (`xcode-select --install`).

```bash
git clone https://github.com/BradZhone/FeatherView.git
cd FeatherView
make install        # compila e installa in /Applications, oppure in ~/Applications se la prima non è scrivibile
```

FeatherView richiede macOS 12 o versioni successive. L’installazione di [ripgrep](https://github.com/BurntSushi/ripgrep) è facoltativa e velocizza la ricerca nei contenuti.

## Utilizzo

Apri una cartella con **File → Apri cartella…** (⌘O), trascinandola sull’icona nel Dock o sulla finestra, oppure dalla riga di comando:

```bash
open -a FeatherView ~/projects/my-app
/Applications/FeatherView.app/Contents/MacOS/FeatherView ~/projects/my-app --open README.md --open data.csv
```

Ogni file si apre nella vista più adatta. **Vista → Anteprima** (⇧⌘V), **Anteprima affiancata** (⌥⌘V) e **Solo sorgente** passano dalla forma resa a quella sorgente di Markdown, HTML, tabelle e JSON.

**Area di lavoro fluttuante.** Premi ⇧⌘E (oppure scegli **Vista → Area di lavoro fluttuante**), quindi scegli una cartella dall’intestazione del pannello. Fai clic con il tasto destro su un file, una cartella o una scheda nella finestra principale e scegli **Apri nell’area di lavoro fluttuante** / **Sposta nell’area di lavoro fluttuante** per trasferirlo, oppure trascina una scheda da una finestra all’altra. Mentre il pannello è in primo piano, la barra dei menu (trova, vai alla riga, zoom, schede, Apertura rapida) agisce sul pannello. Esc o l’abbreviazione nascondono il pannello.

**Colonne.** ⌘\\ divide l’editor e ⌃1 / ⌃2 / ⌃3 attivano una colonna. Fai doppio clic su una scheda, o premi ⌃⌘M, per far occupare alla colonna attiva la maggior parte della larghezza; trascinando un divisore si impostano le larghezze manualmente.

**Terminale.** ⌃\` mostra o nasconde il pannello del terminale, ⌥⌘T apre un nuovo terminale e **Vista → Apri terminale qui** (o **Apri nel terminale** su un file, una cartella o una scheda) ne avvia uno in quella cartella. In un terminale attivo, i tasti di controllo come ⌃C, ⌃R e ⌃G vanno alla shell; ⌘C copia una selezione.

### Abbreviazioni da tastiera

| Azione | Abbreviazione | Azione | Abbreviazione |
|---|---|---|---|
| Apri cartella | ⌘O | Apertura rapida | ⌘P |
| Cambia area di lavoro | ⌃R | Cerca nell’area di lavoro | ⇧⌘F |
| Nuovo documento (bozza) / nuovo file | ⌘N / ⌥⌘N | Trova / Trova e sostituisci | ⌘F / ⌥⌘F |
| Salva / Salva tutto | ⌘S / ⌥⌘S | Vai alla riga | ⌘L |
| Chiudi scheda / Riapri scheda chiusa | ⌘W / ⇧⌘T | Anteprima / Anteprima affiancata | ⇧⌘V / ⌥⌘V |
| Anteprima a tutto schermo | ⌃⌘F | Indietro / avanti (link seguiti) | ⌃⌘← / ⌃⌘→ |
| Area di lavoro fluttuante (globale) | ⇧⌘E | Albero dei file / Nascondi barra laterale | ⌃⌘1 / ⌘B |
| Aggiungi occorrenza successiva / seleziona tutte | ⌘D / ⇧⌘L | Aggiungi cursore sopra / sotto | ⌥⌘↑ / ⌥⌘↓ |
| Sposta riga in alto / in basso | ⌥↑ / ⌥↓ | Copia riga sopra / sotto | ⇧⌥↑ / ⇧⌥↓ |
| Elimina riga | ⇧⌘K | Attiva/disattiva commento di riga | ⌘/ |
| Comprimi / espandi | ⌥⌘[ / ⌥⌘] | Espandi / riduci selezione | ⌃⇧⌘→ / ⌃⇧⌘← |
| Pannello del terminale | ⌃` | Nuovo terminale | ⌥⌘T |
| Dividi editor | ⌘\ | Attiva colonna 1–3 | ⌃1 / ⌃2 / ⌃3 |
| Massimizza la colonna attiva | ⌃⌘M | A capo automatico / Minimappa | ⌥⌘Z / ⌥⌘M |
| Mostra file nascosti | ⇧⌘. | Ingrandisci / riduci / ripristina | ⌘= / ⌘- / ⌘0 |
| Apri come testo / esadecimale | ⌥⌘1 / ⌥⌘2 | Impostazioni | ⌘, |

Nell’area di lavoro fluttuante: ⌘N nuova bozza, ⇧⌘N nuova cartella, ⌘S salva, ⌥⌘S salva tutto, ⌘W chiudi scheda, ⇧⌘T riaprila, ⌘1…⌘9 vai a una scheda, ⌃⇥ o ⇧⌘] / ⇧⌘[ scheda successiva / precedente, ⌘F / ⌥⌘F trova / sostituisci, ⌘L vai alla riga, ⌘P apertura rapida, ⌘+ / ⌘- zoom, ⇧⌘V sorgente / anteprima, ⌥⌘V affiancato, ⌘B barra laterale, ⌘[ / ⌘] indietro / avanti (nell’editor riduci / aumenta il rientro), Esc chiude la barra di ricerca e poi nasconde il pannello.

## Configurazione

**Impostazioni** (⌘,) controlla l’aspetto (chiaro, scuro o sistema), la lingua dell’interfaccia, i file nascosti e i nomi sempre nascosti (ad esempio `.git` e `.DS_Store`, con caratteri jolly ammessi), le cartelle escluse dalla ricerca (ad esempio `node_modules`), il rispetto di `.gitignore`, il salvataggio automatico, l’a capo automatico, la minimappa, la chiusura automatica di parentesi e virgolette, il caricamento delle immagini dal web nell’anteprima Markdown, nonché l’abbreviazione, le cartelle e il comportamento di occultamento alla perdita dello stato attivo dell’area di lavoro fluttuante.

**FeatherView → App predefinite…** consente di scegliere quali tipi di file si aprono in FeatherView quando si fa doppio clic su di essi nel Finder; deselezionando un tipo si ripristina l’applicazione precedente. L’installazione di FeatherView non modifica mai da sola un’app predefinita.

**Lingua.** FeatherView è disponibile in inglese, cinese semplificato, cinese tradizionale, giapponese, coreano, tedesco, francese, spagnolo, portoghese (Brasile), russo e italiano. Al primo avvio segue l’ordine delle lingue in **Impostazioni di Sistema → Generali → Lingua e zona**. Per usare un’altra lingua solo per FeatherView, sceglila in **Impostazioni → Lingua** (⌘,) e fai clic su **Riapri ora**, oppure aggiungi FeatherView in **Applicazioni** nella pagina Lingua e zona del sistema; le due impostazioni restano allineate.

## Struttura del progetto

```
src/Support   Localizzazione, abbreviazione globale, contenitore diviso e trascinamento delle schede
src/App       Delegate dell’applicazione, finestra, menu, schede e documenti, area di lavoro fluttuante, impostazioni
src/Editor    Buffer di testo (piece table), vista dell’editor, evidenziazione della sintassi
src/Files     Albero dei file, monitoraggio delle cartelle, attraversamento e filtro, operazioni sui file, rilevamento del tipo
src/Search    Ricerca nell’area di lavoro, Apertura rapida
src/Preview   Viste Markdown, HTML, tabella, albero e notebook; il modello delle cartelle di lavoro Excel
src/Viewers   Visualizzatori di immagini, SVG, PDF, esadecimale, SQLite, archivi, fogli di calcolo e Word
src/Terminal  Sessioni PTY, analisi delle sequenze di escape, griglia di celle, vista e pannello del terminale
Resources     Stringhe localizzate (en, zh-Hans, zh-Hant, ja, ko, de, fr, es, pt-BR, ru, it)
tests         Dieci suite, dalla logica e dall’analisi del Markdown alle finestre reali, ai terminali e all’area di lavoro fluttuante
tools         Icona dell’applicazione e screenshot del README (make screenshots)
scripts       Installazione, pacchetti di rilascio, screenshot, benchmark, controllo della localizzazione
```

Le scelte progettuali sono descritte in [docs/architecture.md](docs/architecture.md). Le convenzioni di sviluppo, incluso come aggiungere o modificare i testi visibili all’utente, si trovano in [CONTRIBUTING.md](CONTRIBUTING.md).

## Domande frequenti

**FeatherView è gratuito?**
Sì. È open source con licenza MIT, senza account, abbonamenti o acquisti in-app.

**Su quali Mac funziona?**
macOS 12 Monterey o versioni successive. Il download è un binario universale che funziona in modo nativo sui Mac con Apple silicon e Intel.

**Invia dei dati?**
No. Non ci sono telemetria, account o controllo degli aggiornamenti. Le uniche richieste di rete riguardano le immagini dal web a cui rimanda un file Markdown (disattivabili in Impostazioni) e ciò che una pagina HTML aperta da te carica da sé.

**In che cosa è diverso da Visualizzazione rapida o dall’app Anteprima?**
Visualizzazione rapida mostra un solo file alla volta e non permette di modificarlo. FeatherView tiene aperta una cartella con albero dei file, schede, ricerca in tutti i file e un terminale, rende Markdown, tabelle e JSON e passa al sorgente per modificarli.

**Sostituisce VS Code o Zed?**
No. È pensato per leggere e fare modifiche rapide accanto a un IDE completo, con circa un decimo della memoria. Non dispone di language server, debugger, integrazione con Git o estensioni.

**Quali file può aprire?**
Markdown, HTML, CSV, TSV e JSON Lines, JSON, YAML, TOML ed elenchi di proprietà, cartelle di lavoro Excel (con modifica), documenti Word (sola lettura), database SQLite, archivi, immagini comprese SVG e HEIC, PDF e log di grandi dimensioni, oltre all’evidenziazione della sintassi per più di 40 linguaggi di programmazione. Gli altri file si aprono come testo, in esadecimale o in Visualizzazione rapida.

**Perché macOS mostra un avviso la prima volta che lo apro?**
Le versioni pubblicate hanno una firma ad hoc ma non sono autenticate da Apple. Consentine l’apertura una volta come descritto in [Installazione](#installazione).

**Quali lingue supporta?**
Inglese, cinese semplificato e tradizionale, giapponese, coreano, tedesco, francese, spagnolo, portoghese (Brasile), russo e italiano. Segue la lingua di sistema oppure quella scelta in Impostazioni.

## Limitazioni

- L’applicazione non è autenticata; il primo avvio va consentito manualmente (vedi [Installazione](#installazione)).
- Non c’è supporto per i language server (vai alla definizione, completamento, diagnostica) né integrazione con Git.
- I caratteri oltre i 32 KB su una singola riga non vengono visualizzati, anche se vengono conservati e modificati correttamente (un problema solo per codice minificato estremo). I file con più di un milione di righe o più di 32 MB non vanno a capo automaticamente.
- `.html` non può essere associato a FeatherView come app predefinita, perché macOS lo lega al browser web predefinito.

## Licenza

FeatherView è distribuito con la [licenza MIT](LICENSE). Copyright © 2026 BradZhone.
