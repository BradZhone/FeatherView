<p align="center"><img src="docs/images/icon.png" width="128" alt="Icône de FeatherView"></p>

<h1 align="center">FeatherView</h1>

<p align="center">
Un espace de travail macOS natif et ultraléger pour lire, prévisualiser et effectuer des modifications rapides.<br>
Markdown, HTML, CSV, JSON, images, PDF, bases de données, un terminal et un panneau de notes flottant — en quelques dizaines de mégaoctets de mémoire.
</p>

<p align="center">
<a href="https://bradzhone.com/en/p/featherview">Site web</a> ·
<a href="https://github.com/BradZhone/FeatherView/releases/latest">Télécharger</a> ·
<a href="docs/benchmark.md">Mesures de performances</a> ·
<a href="docs/architecture.md">Architecture</a> ·
<a href="CHANGELOG.md">Historique des versions</a>
</p>

<p align="center">
<a href="README.md">English</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.de.md">Deutsch</a> · <b>Français</b> · <a href="README.es.md">Español</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.it.md">Italiano</a>
</p>

<p align="center">
<img alt="Plateforme : macOS 12+" src="https://img.shields.io/badge/platform-macOS%2012%2B-lightgrey">
<img alt="Binaire universel" src="https://img.shields.io/badge/binary-arm64%20%2B%20x86__64-lightgrey">
<img alt="Dépendances : aucune" src="https://img.shields.io/badge/dependencies-none-brightgreen">
<img alt="Licence : MIT" src="https://img.shields.io/badge/license-MIT-blue">
</p>

<p align="center"><img src="docs/images/en/markdown.png" width="900" alt="Un fichier Markdown affiché côte à côte avec sa source et son aperçu rendu"></p>

FeatherView est une application gratuite et open source pour Mac qui réunit une visionneuse et un éditeur Markdown, une visionneuse CSV et JSON et un éditeur de texte léger ; elle fonctionne sous macOS 12 ou version ultérieure, sur les Mac à puce Apple et Intel. Elle n’a aucun lien avec Featherview, une autre app pour Mac destinée à afficher des images.

## Pourquoi FeatherView

Une machine de développement fait déjà tourner un IDE, un navigateur, des conteneurs, des terminaux et des assistants d’IA. Une grande partie du travail restant consiste simplement à *regarder des fichiers* : lire un rapport généré par une IA, vérifier une configuration, parcourir un journal, examiner un export CSV. Chacune de ces tâches implique généralement de lancer une autre application lourde.

FeatherView effectue ce travail dans une seule fenêtre native :

- **Légère.** Environ 25 à 70 Mo de mémoire et un binaire universel de 4 Mo — à peu près un dixième d’un éditeur Electron. Écrite en Objective-C sur AppKit, sans aucune dépendance tierce.
- **Chaque fichier sous sa meilleure forme.** Une page rendue, un tableau triable, une arborescence repliable, une image ou un PDF — la source restant à une touche de distance pour la modification.
- **À portée de regard.** Un raccourci global affiche un espace de travail flottant au-dessus de n’importe quelle app, pour les notes et listes de tâches que vous gardez à côté de votre travail.

FeatherView n’est pas un IDE. Elle ne comporte délibérément ni serveur de langage, ni débogueur, ni intégration Git, ni modules d’extension, et elle est conçue pour accompagner un IDE complet plutôt que pour le remplacer.

## Consommation de ressources

Mesures effectuées sur le même espace de travail avec les mêmes fichiers ; médiane de trois exécutions. La mémoire correspond à l’empreinte physique indiquée par le Moniteur d’activité, additionnée sur l’ensemble des processus de chaque application. Consultez [docs/benchmark.md](docs/benchmark.md) pour la méthode, les données brutes et les réserves.

| Scénario | FeatherView | VS Code | Zed | Chrome |
|---|---:|---:|---:|---:|
| Espace de travail ouvert, aucun fichier | **25 Mo** | 536 Mo | 133 Mo | — |
| Fichier source, Markdown, JSON et un CSV de 20 000 lignes | **70 Mo** | 697 Mo | 149 Mo | — |
| Fichier journal de 50 Mo | **49 Mo** | 723 Mo | 266 Mo | — |
| Rapport HTML généré par une IA | **98 Mo** | — | — | 201 Mo |
| Taille de l’application | **4 Mo** | 659 Mo | 176 Mo | 1,5 Go |

<sub>Apple M4, 16 Go, macOS 15.5. FeatherView 1.0.1 ; VS Code 1.107.1 et Zed 1.27.0 avec des profils neufs et sans extension ; Chrome 158. La comparaison reflète le coût de la consultation et de la modification légère ; VS Code et Zed offrent nettement plus de fonctionnalités.</sub>

## Points forts

### Un espace de travail flottant, à un raccourci de distance

<p align="center"><img src="docs/images/en/float-demo.gif" width="900" alt="Appuyer sur Maj-Commande-E par-dessus votre travail : l’espace de travail flottant apparaît, une tâche est cochée dans l’aperçu, une nouvelle tâche est ajoutée dans la source avec Entrée qui reporte la case, puis le panneau est masqué"></p>

Appuyez sur **⇧⌘E** depuis n’importe quelle app : un petit panneau toujours au premier plan apparaît, avec son propre dossier, sa propre arborescence et ses propres onglets ; appuyez de nouveau (ou sur Échap) et il disparaît, le focus revenant là où vous étiez.

- Plusieurs dossiers, que l’on change depuis l’en-tête du panneau ; les onglets et la position sont conservés d’un lancement à l’autre.
- Modification comme dans la fenêtre principale — enregistrement automatique, brouillons ⌘N enregistrés uniquement quand vous le décidez ; dans son arborescence : création, renommage, placement dans la corbeille, glisser pour déplacer (⌥ copie), dépôts depuis le Finder et ⌘C / ⌘V.
- Vue source ou rendue pour chaque fichier ; les cases de tâches peuvent être cochées directement dans l’aperçu.
- Masquage facultatif dès que vous cliquez ailleurs. Le raccourci est configurable dans les Réglages.

### Colonnes d’éditeur et un vrai terminal

![Deux colonnes d’éditeur avec un panneau Terminal en dessous](docs/images/en/split.png)

Jusqu’à trois colonnes d’éditeur et trois colonnes de terminal, chacune avec ses propres onglets. Faites glisser un onglet vers le bord d’une colonne pour diviser, vers le centre pour fusionner. ⌃\` ouvre un panneau Terminal exécutant votre shell de connexion — truecolor, signalement de la souris, saisie par méthode d’entrée (IME) — et déplacer un terminal entre le panneau et un onglet conserve la session.

### Les données en tant que données

| CSV sous forme de tableau triable et filtrable | Source JSON à côté d’une arborescence repliable |
|---|---|
| ![Tableau CSV](docs/images/en/table.png) | ![Arborescence JSON](docs/images/en/json.png) |

## Cas d’utilisation

- **Relire les productions d’IA.** Les rapports HTML s’affichent avec leurs styles et leurs scripts, le Markdown est mis en page nativement, les notebooks présentent leurs cellules et leurs sorties, et les CSV ou JSON générés s’ouvrent sous forme de tableaux et d’arborescences.
- **Notes et listes de tâches à côté de votre travail.** Conservez un dossier de notes Markdown dans l’espace de travail flottant ; les listes se poursuivent avec Entrée et les cases se cochent depuis l’aperçu.
- **Journaux.** Les fichiers de plusieurs centaines de mégaoctets s’ouvrent immédiatement (projection en mémoire) ; le retour à la ligne automatique, l’accès à une ligne et la recherche fonctionnent à cette échelle.
- **Inspection de données.** Les fichiers CSV, TSV et JSON Lines deviennent des tableaux ; les bases de données SQLite peuvent être parcourues et interrogées en lecture seule ; le JSON et les listes de propriétés deviennent des arborescences.
- **Configuration.** YAML, TOML, JSON, `.env`, Dockerfiles et scripts shell bénéficient de la coloration syntaxique et se modifient rapidement.
- **Machines à mémoire limitée.** Gardez l’IDE pour écrire et déboguer ; ouvrez ici tout ce qui doit seulement être lu.
## Fonctionnalités

| Domaine | Capacités |
|---|---|
| Texte et code | Annuler/rétablir, rechercher et remplacer, aller à la ligne ; curseurs multiples (⌥-clic, ⌘D, ⇧⌘L, sélection en colonne) et commandes de ligne (déplacer, copier, supprimer, joindre, trier, commenter) ; fermeture automatique des parenthèses et des guillemets, mise en correspondance des parenthèses ; repli du code, repères de retrait, espaces visibles ; retour à la ligne automatique (tenant compte des mots, du CJK et du retrait) ; minimap ; coloration syntaxique pour plus de 40 langages ; encodages détectés et réenregistrés à l’identique (UTF-8, UTF-16, GB18030, Big5, Shift-JIS, EUC-KR, Windows-1252) ; CRLF préservé ; nombre de caractères du fichier et de la sélection |
| Markdown | Rendu natif (tableaux, code, images, badges, front matter) ; dispositions source, côte à côte et aperçu avec défilement synchronisé ; aperçu en plein écran (⌃⌘F) ; liens suivis dans le même onglet avec précédent et suivant (⌃⌘← / ⌃⌘→) ; cases de tâches cochées depuis l’aperçu, y compris les lignes `[ ]` seules ; listes et cases de tâches poursuivies avec Entrée (Échap retire le nouveau marqueur) |
| HTML | Rendu WebKit avec scripts et ressources locales ; vue source côte à côte |
| CSV, TSV, JSON Lines | Vue tableau avec tri, filtrage par colonne, copie au format TSV et accès à la source ; jusqu’à 500 000 lignes |
| JSON, plist, notebooks | Arborescence repliable qui préserve l’ordre des clés, avec chemins et numéros de ligne ; cellules et sorties `.ipynb` |
| Images, SVG, PDF | Zoom (également ⌘-défilement) et rotation ; SVG vectoriel ; vignettes PDF, disposition sur deux pages et recherche |
| Excel et Word | Vue de feuille de calcul avec formats, cellules fusionnées, volets figés et onglets de feuilles, modification qui ne réécrit que les cellules changées ; vue de page Word (lecture seule) avec « Ouvrir dans Pages / Word » |
| SQLite et archives | Tables, vues, schéma et SQL ponctuel en lecture seule ; listes du contenu des archives zip, tar.gz, 7z, rar, jar, apk, whl, deb, iso avec extraction élément par élément |
| Terminal | Shell de connexion dans un panneau inférieur ou un onglet ; ANSI 16 couleurs, 256 couleurs et truecolor ; signalement de la souris, collage entre crochets (bracketed paste), saisie par IME ; ⌘-clic ouvre une adresse web ou un chemin de fichier (un `file:line:col` émis par un compilateur s’ouvre à cette ligne) ; les fichiers déposés ou collés sont saisis sous forme de chemins entre guillemets ; ⌘K efface ; les sessions survivent au déplacement entre panneau et onglet |
| Vue divisée | Jusqu’à trois colonnes d’éditeur et trois colonnes de terminal, chacune avec sa propre barre d’onglets ; faites glisser les onglets pour diviser, fusionner ou réordonner sans perdre de documents ni l’état des terminaux |
| Espace de travail flottant | Raccourci global (⇧⌘E par défaut), ses propres dossiers, arborescence, onglets et brouillons ; modification avec enregistrement automatique ; rechercher et remplacer, aller à la ligne, zoom ; source, aperçu ou côte à côte ; images, PDF et listes de propriétés binaires ; son arborescence accepte les glisser-déposer, les dépôts depuis le Finder et ⌘C / ⌘V ; les onglets passent par glisser-déposer entre lui et la fenêtre principale ; masquage facultatif à la perte du focus |
| Espace de travail | Arborescence qui suit les modifications externes, sélection multiple et opérations groupées ; glisser pour déplacer (⌥ copie), déposer depuis le Finder pour copier, ⌘C / ⌘V, Dupliquer ; Ouvrir dans le terminal, Copier le chemin relatif, Afficher dans l’arborescence depuis un onglet ; les onglets suivent les fichiers renommés ou déplacés par d’autres apps ; les onglets homonymes affichent les dossiers qui les distinguent ; les fichiers déposés ailleurs sur la fenêtre s’ouvrent ; Ouverture rapide (⌘P) par nom ou par un chemin absolu saisi (un fichier s’ouvre, à `:ligne` près ; un dossier devient l’espace de travail), le menu d’un onglet permettant d’ouvrir son dossier parent comme espace de travail, recherche dans l’espace de travail avec expressions régulières et portées d’inclusion/exclusion, brouillons sans titre, restauration de session, apparence claire/sombre/système, enregistrement automatique |
| Langues | Anglais, chinois simplifié et traditionnel, japonais, coréen, allemand, français, espagnol, portugais (Brésil), russe et italien ; suit la langue du système par défaut, ou se règle dans les Réglages |

## Installation

### Homebrew

```bash
brew tap bradzhone/tap
brew trust bradzhone/tap        # Homebrew 7 and later ask once before loading a third-party tap
brew install --cask bradzhone/tap/featherview   # nom complet : une autre app nommée Featherview a son propre tap
```

### Téléchargement

Téléchargez `FeatherView-<version>-macos-universal.zip` depuis la page [Releases](https://github.com/BradZhone/FeatherView/releases/latest). L’application s’exécute nativement sur les Mac à puce Apple et Intel. Décompressez l’archive et déplacez **FeatherView.app** dans le dossier Applications.

L’application est signée ad hoc et n’est pas notariée par Apple ; Gatekeeper bloque donc le premier lancement. Autorisez-la une fois par l’une des méthodes suivantes :

- Essayez d’ouvrir FeatherView une fois, puis ouvrez **Réglages Système → Confidentialité et sécurité** et cliquez sur **Ouvrir quand même**.
- Ou exécutez `xattr -dr com.apple.quarantine /Applications/FeatherView.app` dans Terminal.
- Sous macOS 14 et versions antérieures, cliquer sur FeatherView dans le Finder en maintenant la touche Contrôle enfoncée, puis choisir **Ouvrir**, fonctionne également ; macOS 15 a supprimé ce raccourci.

### Compilation à partir des sources

Nécessite les outils de ligne de commande Xcode (`xcode-select --install`).

```bash
git clone https://github.com/BradZhone/FeatherView.git
cd FeatherView
make install        # builds and installs to /Applications, or ~/Applications if that is not writable
```

FeatherView nécessite macOS 12 ou une version ultérieure. L’installation de [ripgrep](https://github.com/BurntSushi/ripgrep) est facultative et accélère la recherche dans le contenu.

## Utilisation

Ouvrez un dossier avec **Fichier → Ouvrir un dossier…** (⌘O), en le déposant sur l’icône du Dock ou sur la fenêtre, ou depuis la ligne de commande :

```bash
open -a FeatherView ~/projects/my-app
/Applications/FeatherView.app/Contents/MacOS/FeatherView ~/projects/my-app --open README.md --open data.csv
```

Chaque fichier s’ouvre dans la vue qui lui convient. **Présentation → Aperçu** (⇧⌘V), **Aperçu côte à côte** (⌥⌘V) et **Source uniquement** permettent de passer de la forme rendue à la forme source pour le Markdown, le HTML, les tableaux et le JSON.

**Espace de travail flottant.** Appuyez sur ⇧⌘E (ou choisissez **Présentation → Espace de travail flottant**), puis sélectionnez un dossier dans l’en-tête du panneau. Cliquez avec le bouton droit sur un fichier, un dossier ou un onglet dans la fenêtre principale et choisissez **Ouvrir dans l’espace de travail flottant** / **Déplacer vers l’espace de travail flottant** pour l’y envoyer, ou faites glisser un onglet d’une fenêtre vers l’autre. Lorsque le panneau est au premier plan, la barre des menus (recherche, aller à la ligne, zoom, onglets, Ouverture rapide) agit sur le panneau. Échap ou le raccourci masque le panneau.

**Colonnes.** ⌘\\ divise l’éditeur et ⌃1 / ⌃2 / ⌃3 activent une colonne. Double-cliquez sur un onglet, ou appuyez sur ⌃⌘M, pour que la colonne active occupe la majeure partie de la largeur ; faire glisser un séparateur règle les largeurs manuellement.

**Terminal.** ⌃\` affiche ou masque le panneau Terminal, ⌥⌘T ouvre un nouveau terminal, et **Présentation → Ouvrir un terminal ici** (ou **Ouvrir dans le terminal** sur un fichier, un dossier ou un onglet) en démarre un dans ce dossier. Dans un terminal actif, les touches de contrôle comme ⌃C, ⌃R et ⌃G sont transmises au shell ; ⌘C copie une sélection.

### Raccourcis clavier

| Action | Raccourci | Action | Raccourci |
|---|---|---|---|
| Ouvrir un dossier | ⌘O | Ouverture rapide | ⌘P |
| Changer d’espace de travail | ⌃R | Rechercher dans l’espace de travail | ⇧⌘F |
| Nouveau document (brouillon) / nouveau fichier | ⌘N / ⌥⌘N | Rechercher / Rechercher et remplacer | ⌘F / ⌥⌘F |
| Enregistrer / Tout enregistrer | ⌘S / ⌥⌘S | Aller à la ligne | ⌘L |
| Fermer l’onglet / Rouvrir l’onglet fermé | ⌘W / ⇧⌘T | Aperçu / Aperçu côte à côte | ⇧⌘V / ⌥⌘V |
| Aperçu en plein écran | ⌃⌘F | Précédent / suivant (liens suivis) | ⌃⌘← / ⌃⌘→ |
| Espace de travail flottant (global) | ⇧⌘E | Arborescence / Masquer la barre latérale | ⌃⌘1 / ⌘B |
| Ajouter l’occurrence suivante / tout sélectionner | ⌘D / ⇧⌘L | Ajouter un curseur au-dessus / en dessous | ⌥⌘↑ / ⌥⌘↓ |
| Déplacer la ligne vers le haut / bas | ⌥↑ / ⌥↓ | Copier la ligne vers le haut / bas | ⇧⌥↑ / ⇧⌥↓ |
| Supprimer la ligne | ⇧⌘K | Commenter/décommenter la ligne | ⌘/ |
| Replier / déplier | ⌥⌘[ / ⌥⌘] | Étendre / réduire la sélection | ⌃⇧⌘→ / ⌃⇧⌘← |
| Panneau Terminal | ⌃` | Nouveau terminal | ⌥⌘T |
| Diviser l’éditeur | ⌘\ | Activer la colonne 1–3 | ⌃1 / ⌃2 / ⌃3 |
| Agrandir la colonne active | ⌃⌘M | Retour à la ligne / Minimap | ⌥⌘Z / ⌥⌘M |
| Afficher les fichiers masqués | ⇧⌘. | Zoom avant / arrière / réinitialiser | ⌘= / ⌘- / ⌘0 |
| Ouvrir en texte / hexadécimal | ⌥⌘1 / ⌥⌘2 | Réglages | ⌘, |

Dans l’espace de travail flottant : ⌘N nouveau brouillon, ⇧⌘N nouveau dossier, ⌘S enregistrer, ⌥⌘S tout enregistrer, ⌘W fermer l’onglet, ⇧⌘T le rouvrir, ⌘1…⌘9 aller à un onglet, ⌃⇥ ou ⇧⌘] / ⇧⌘[ onglet suivant / précédent, ⌘F / ⌥⌘F rechercher / remplacer, ⌘L aller à la ligne, ⌘P ouverture rapide, ⌘+ / ⌘- zoom, ⇧⌘V source / aperçu, ⌥⌘V côte à côte, ⌘B barre latérale, ⌘[ / ⌘] précédent / suivant (dans l’éditeur : réduire / augmenter le retrait), Échap ferme la barre de recherche, puis masque le panneau.

## Configuration

Les **Réglages** (⌘,) définissent l’apparence (claire, sombre ou système), la langue de l’interface, les fichiers masqués et les noms toujours masqués (par exemple `.git` et `.DS_Store`, caractères génériques autorisés), les dossiers ignorés par la recherche (par exemple `node_modules`), la prise en compte ou non de `.gitignore`, l’enregistrement automatique, le retour à la ligne automatique, la minimap, la fermeture automatique des parenthèses et des guillemets, le chargement ou non des images du web dans l’aperçu Markdown, ainsi que le raccourci, les dossiers et le comportement de masquage à la perte du focus de l’espace de travail flottant.

**FeatherView → Apps par défaut…** permet de choisir quels types de fichiers s’ouvrent dans FeatherView lorsqu’on double-clique dessus dans le Finder ; décocher un type restaure l’application précédente. L’installation de FeatherView ne modifie jamais d’elle-même une app par défaut.

**Langue.** FeatherView est disponible en anglais, chinois simplifié, chinois traditionnel, japonais, coréen, allemand, français, espagnol, portugais (Brésil), russe et italien. Au premier lancement, elle suit l’ordre des langues défini dans **Réglages Système → Général → Langue et région**. Pour utiliser une autre langue pour FeatherView uniquement, choisissez-la dans **Réglages → Langue** (⌘,) et cliquez sur **Rouvrir maintenant**, ou ajoutez FeatherView sous **Applications** dans la page Langue et région du système ; les deux réglages restent synchronisés.

## Structure du projet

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

Les choix de conception sont décrits dans [docs/architecture.md](docs/architecture.md). Les conventions de développement, notamment la manière d’ajouter ou de modifier les textes visibles par l’utilisateur, se trouvent dans [CONTRIBUTING.md](CONTRIBUTING.md).

## Questions fréquentes

**FeatherView est-elle gratuite ?**
Oui. Elle est open source sous licence MIT, sans compte, sans abonnement et sans achat intégré.

**Sur quels Mac fonctionne-t-elle ?**
macOS 12 Monterey ou version ultérieure. Le téléchargement est un binaire universel qui s’exécute nativement sur les Mac à puce Apple et Intel.

**Envoie-t-elle des données ?**
Non. Il n’y a ni télémétrie, ni compte, ni vérification des mises à jour. Les seules requêtes réseau concernent les images du web vers lesquelles pointe un fichier Markdown (désactivables dans les Réglages) et ce que charge elle-même une page HTML que vous ouvrez.

**En quoi diffère-t-elle de Coup d’œil ou de l’app Aperçu ?**
Coup d’œil affiche un seul fichier à la fois et ne permet pas de le modifier. FeatherView garde un dossier ouvert avec une arborescence, des onglets, une recherche dans tous les fichiers et un terminal, affiche le rendu du Markdown, des tableaux et du JSON, et passe à la source pour les modifier.

**Remplace-t-elle VS Code ou Zed ?**
Non. Elle est conçue pour la lecture et les modifications rapides à côté d’un IDE complet, avec environ un dixième de la mémoire. Elle n’a ni serveur de langage, ni débogueur, ni intégration Git, ni extensions.

**Quels fichiers peut-elle ouvrir ?**
Markdown, HTML, CSV, TSV et JSON Lines, JSON, YAML, TOML et listes de propriétés, classeurs Excel (avec modification), documents Word (lecture seule), bases de données SQLite, archives, images y compris SVG et HEIC, PDF et journaux volumineux, avec en plus la coloration syntaxique pour plus de 40 langages de programmation. Les autres fichiers s’ouvrent en texte, en hexadécimal ou dans Coup d’œil.

**Pourquoi macOS affiche-t-il un avertissement à la première ouverture ?**
Les versions publiées sont signées ad hoc mais ne sont pas notariées par Apple. Autorisez l’application une fois, comme indiqué dans la section [Installation](#installation).

**Quelles langues sont prises en charge ?**
Anglais, chinois simplifié et traditionnel, japonais, coréen, allemand, français, espagnol, portugais (Brésil), russe et italien. Elle suit la langue du système, ou celle choisie dans les Réglages.

## Limitations

- L’application n’est pas notariée ; le premier lancement doit être autorisé manuellement (voir [Installation](#installation)).
- Il n’y a ni prise en charge de serveur de langage (aller à la définition, complétion, diagnostics) ni intégration Git.
- Les caractères situés au-delà de 32 Ko sur une seule ligne ne sont pas affichés, bien qu’ils soient conservés et modifiés correctement (cela ne concerne que du code minifié extrême). Les fichiers de plus d’un million de lignes ou de 32 Mo ne sont pas renvoyés à la ligne automatiquement.
- `.html` ne peut pas avoir FeatherView comme app par défaut, car macOS l’associe au navigateur web par défaut.

## Licence

FeatherView est distribuée sous [licence MIT](LICENSE). Copyright © 2026 BradZhone.
