<p align="center"><img src="docs/images/icon.png" width="128" alt="Ícone do FeatherView"></p>

<h1 align="center">FeatherView</h1>

<p align="center">
Um espaço de trabalho nativo e leve como uma pena para macOS, feito para leitura, pré-visualização e edições rápidas.<br>
Markdown, HTML, CSV, JSON, imagens, PDFs, bancos de dados, um terminal e um painel flutuante de notas — em dezenas de megabytes de memória.
</p>

<p align="center">
<a href="https://bradzhone.com/en/p/featherview">Site</a> ·
<a href="https://github.com/BradZhone/FeatherView/releases/latest">Download</a> ·
<a href="docs/benchmark.md">Benchmark</a> ·
<a href="docs/architecture.md">Arquitetura</a> ·
<a href="CHANGELOG.md">Histórico de alterações</a>
</p>

<p align="center">
<a href="README.md">English</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.de.md">Deutsch</a> · <a href="README.fr.md">Français</a> · <a href="README.es.md">Español</a> · <b>Português (Brasil)</b> · <a href="README.ru.md">Русский</a> · <a href="README.it.md">Italiano</a>
</p>

<p align="center">
<img alt="Plataforma: macOS 12+" src="https://img.shields.io/badge/platform-macOS%2012%2B-lightgrey">
<img alt="Binário universal" src="https://img.shields.io/badge/binary-arm64%20%2B%20x86__64-lightgrey">
<img alt="Dependências: nenhuma" src="https://img.shields.io/badge/dependencies-none-brightgreen">
<img alt="Licença: MIT" src="https://img.shields.io/badge/license-MIT-blue">
</p>

<p align="center"><img src="docs/images/en/markdown.png" width="900" alt="Um arquivo Markdown com o código-fonte e a pré-visualização renderizada lado a lado"></p>

O FeatherView é um visualizador e editor de Markdown, visualizador de CSV e JSON e editor de texto leve, gratuito e de código aberto, para Mac com macOS 12 ou posterior, em Apple silicon e Intel. Ele não tem relação com o Featherview, outro app para Mac voltado à visualização de imagens.

## Por que o FeatherView

Uma máquina de desenvolvimento já executa um IDE, um navegador, contêineres, terminais e assistentes de IA. Grande parte do trabalho restante consiste simplesmente em *olhar arquivos*: ler um relatório gerado por IA, conferir uma configuração, percorrer um log, inspecionar uma exportação em CSV. Cada uma dessas tarefas costuma exigir a abertura de mais um app pesado.

O FeatherView faz esse trabalho em uma única janela nativa:

- **Leve.** Cerca de 25–70 MB de memória e um binário universal de 4 MB — aproximadamente um décimo de um editor Electron. Escrito em Objective-C sobre o AppKit, sem dependências de terceiros.
- **Cada arquivo na sua melhor forma.** Uma página renderizada, uma tabela ordenável, uma árvore recolhível, uma imagem ou um PDF — com o código-fonte a um atalho de distância para edição.
- **Sempre à mão.** Um atalho global exibe um espaço de trabalho flutuante sobre qualquer app, para as notas e listas de verificação que você mantém ao lado do trabalho.

O FeatherView não é um IDE. Ele deliberadamente não tem servidores de linguagem, depurador, integração com Git nem plug-ins, e foi projetado para ficar ao lado de um IDE completo, não para substituí-lo.

## Uso de recursos

Medido no mesmo espaço de trabalho com os mesmos arquivos; mediana de três execuções. A memória é o espaço físico ocupado exibido no Monitor de Atividade, somado entre os processos de cada aplicativo. Consulte [docs/benchmark.md](docs/benchmark.md) para ver o método, os dados brutos e as ressalvas.

| Cenário | FeatherView | VS Code | Zed | Chrome |
|---|---:|---:|---:|---:|
| Espaço de trabalho aberto, sem arquivos | **25 MB** | 536 MB | 133 MB | — |
| Arquivo de código-fonte, Markdown, JSON e um CSV de 20.000 linhas | **70 MB** | 697 MB | 149 MB | — |
| Arquivo de log de 50 MB | **49 MB** | 723 MB | 266 MB | — |
| Relatório HTML gerado por IA | **98 MB** | — | — | 201 MB |
| Tamanho do aplicativo | **4 MB** | 659 MB | 176 MB | 1,5 GB |

<sub>Apple M4, 16 GB, macOS 15.5. FeatherView 1.0.1; VS Code 1.107.1 e Zed 1.27.0 com perfis novos e sem extensões; Chrome 158. A comparação reflete o custo de visualização e edição leve; o VS Code e o Zed oferecem consideravelmente mais funcionalidades.</sub>

## Destaques

### Um espaço de trabalho flutuante, a um atalho de distância

<p align="center"><img src="docs/images/en/float-demo.gif" width="900" alt="Pressione Shift-Command-E sobre o seu trabalho: o espaço de trabalho flutuante aparece, uma tarefa é marcada na pré-visualização, outra é adicionada no código-fonte com Enter levando a caixa de seleção adiante, e o painel é dispensado"></p>

Pressione **⇧⌘E** em qualquer app e um pequeno painel sempre em primeiro plano aparece, com pasta, árvore de arquivos e abas próprias; pressione novamente (ou Esc) e ele desaparece, devolvendo o foco para onde você estava.

- Várias pastas, alternadas pelo cabeçalho do painel; as abas e a posição são mantidas entre aberturas do app.
- Edição como na janela principal — salvamento automático, rascunhos ⌘N salvos somente quando você decidir; na árvore do painel, criar / renomear / mover para o Lixo, arrastar para mover (⌥ copia), soltar itens do Finder e ⌘C / ⌘V.
- Visualização do código-fonte ou renderizada por arquivo; as caixas de tarefa podem ser marcadas diretamente na pré-visualização.
- Opcionalmente, o painel é ocultado assim que você clica em outro lugar. O atalho pode ser configurado nos Ajustes.

### Colunas de editor e um terminal de verdade

![Duas colunas de editor com um painel de terminal embaixo](docs/images/en/split.png)

Até três colunas de editor e três colunas de terminal, cada uma com suas próprias abas. Arraste uma aba até a borda de uma coluna para dividir, ou até o centro para mesclar. ⌃\` abre um painel de terminal executando o seu shell de login — truecolor, relatório de mouse, entrada por IME — e mover um terminal entre o painel e uma aba mantém a sessão.

### Dados como dados

| CSV como tabela ordenável e filtrável | Código-fonte JSON ao lado de uma árvore recolhível |
|---|---|
| ![Tabela CSV](docs/images/en/table.png) | ![Árvore JSON](docs/images/en/json.png) |

## Casos de uso

- **Revisão de resultados de IA.** Relatórios HTML são renderizados com seus estilos e scripts, o Markdown é diagramado nativamente, notebooks exibem células e saídas, e arquivos CSV ou JSON gerados abrem como tabelas e árvores.
- **Notas e listas de verificação ao lado do trabalho.** Mantenha uma pasta de notas em Markdown no espaço de trabalho flutuante; as listas continuam ao pressionar Enter e as caixas são marcadas na pré-visualização.
- **Logs.** Arquivos de centenas de megabytes abrem imediatamente (mapeados em memória); quebra de linha, ir para a linha e busca funcionam nesse tamanho.
- **Inspeção de dados.** CSV, TSV e JSON Lines viram tabelas; bancos de dados SQLite podem ser navegados e consultados somente para leitura; JSON e listas de propriedades viram árvores.
- **Configuração.** YAML, TOML, JSON, `.env`, Dockerfiles e scripts de shell têm realce de sintaxe e são rápidos de editar.
- **Máquinas com pouca memória.** Mantenha o IDE para escrever e depurar; abra aqui tudo o que só precisa ser lido.
## Recursos

| Área | Capacidades |
|---|---|
| Texto e código | Desfazer/refazer, buscar e substituir, ir para a linha; múltiplos cursores (⌥-clique, ⌘D, ⇧⌘L, seleção em coluna) e comandos de linha (mover, copiar, apagar, unir, ordenar, comentar); fechamento automático de parênteses, colchetes e aspas, correspondência de colchetes; dobra de código, guias de recuo, espaços em branco visíveis; quebra de linha (considerando palavras, CJK e recuo); minimapa; realce de sintaxe para mais de 40 linguagens; codificações detectadas e salvas de volta sem alteração (UTF-8, UTF-16, GB18030, Big5, Shift-JIS, EUC-KR, Windows-1252); CRLF preservado; contagem de caracteres do arquivo e da seleção |
| Markdown | Renderização nativa (tabelas, código, imagens, selos, front matter); layouts de código-fonte, lado a lado e pré-visualização com rolagem sincronizada; pré-visualização em tela cheia (⌃⌘F); links seguidos na mesma aba com voltar e avançar (⌃⌘← / ⌃⌘→); caixas de tarefa marcadas na pré-visualização, inclusive linhas com apenas `[ ]`; listas e caixas de tarefa continuam ao pressionar Enter (Esc desfaz o novo marcador) |
| HTML | Renderização pelo WebKit com scripts e recursos locais; visualização do código-fonte lado a lado |
| CSV, TSV, JSON Lines | Visualização em tabela com ordenação, filtro por coluna, cópia como TSV e salto para o código-fonte; até 500.000 linhas |
| JSON, plist, notebooks | Árvore recolhível que preserva a ordem das chaves, com caminhos e números de linha; células e saídas de `.ipynb` |
| Imagens, SVG, PDF | Zoom (também com ⌘ + rolagem) e rotação; SVG vetorial; miniaturas de PDF, layout de duas páginas e busca |
| Excel e Word | Visualização de planilhas com formatos, células mescladas, painéis congelados e abas de planilha, com edição que grava de volta apenas as células alteradas; visualização de páginas do Word (somente leitura) com "Abrir no Pages / Word" |
| SQLite e arquivos compactados | Tabelas, visões, esquema e SQL avulso, somente leitura; listagem de zip, tar.gz, 7z, rar, jar, apk, whl, deb e iso com extração de itens individuais |
| Terminal | Shell de login em um painel inferior ou em uma aba; ANSI de 16 cores, 256 cores e truecolor; relatório de mouse, colagem entre colchetes (bracketed paste), entrada por IME; ⌘-clique abre um endereço web ou um caminho de arquivo (`file:line:col` de um compilador abre naquela linha); arquivos soltos ou colados são digitados como caminhos entre aspas; ⌘K limpa; as sessões sobrevivem à movimentação entre painel e aba |
| Visualização dividida | Até três colunas de editor e três colunas de terminal, cada uma com sua própria faixa de abas; arraste abas para dividir, mesclar ou reordenar sem perder documentos nem o estado do terminal |
| Espaço de trabalho flutuante | Atalho global (padrão ⇧⌘E), pastas, árvore, abas e rascunhos próprios; edição com salvamento automático; buscar e substituir, ir para a linha, zoom; código-fonte, pré-visualização ou lado a lado; imagens, PDFs e listas de propriedades binárias; sua árvore aceita arrastes, itens soltos do Finder e ⌘C / ⌘V; as abas se movem entre ele e a janela principal por arraste; ocultação opcional ao perder o foco |
| Espaço de trabalho | Árvore de arquivos que acompanha alterações externas, seleção múltipla e operações em lote; arrastar para mover (⌥ copia), soltar do Finder para copiar para dentro, ⌘C / ⌘V, Duplicar; Abrir no Terminal, Copiar Caminho Relativo e Mostrar na Árvore de Arquivos a partir de uma aba; as abas acompanham arquivos renomeados ou movidos por outros apps; abas com o mesmo nome exibem as pastas que as distinguem; arquivos soltos em outras partes da janela são abertos; Abertura Rápida (⌘P) por nome ou por um caminho absoluto digitado (um arquivo abre, também em `:linha`; uma pasta vira o espaço de trabalho), e o menu de uma aba pode abrir a pasta que a contém como espaço de trabalho, busca no espaço de trabalho com expressões regulares e escopos de inclusão/exclusão, rascunhos sem título, restauração de sessão, aparência clara/escura/do sistema, salvamento automático |
| Idiomas | Inglês, chinês simplificado e tradicional, japonês, coreano, alemão, francês, espanhol, português (Brasil), russo e italiano; segue o idioma do sistema por padrão ou pode ser definido nos Ajustes |

## Instalação

### Homebrew

```bash
brew tap bradzhone/tap
brew trust bradzhone/tap        # Homebrew 7 and later ask once before loading a third-party tap
brew install --cask bradzhone/tap/featherview   # nome completo: outro app chamado Featherview tem o próprio tap
```

### Download

Baixe `FeatherView-<version>-macos-universal.zip` em [Releases](https://github.com/BradZhone/FeatherView/releases/latest). Ele é executado nativamente em Macs com Apple silicon e Intel. Descompacte o arquivo e mova o **FeatherView.app** para a pasta Aplicativos.

O aplicativo tem assinatura ad hoc e não é notarizado pela Apple, por isso o Gatekeeper bloqueia a primeira abertura. Permita-a uma única vez de uma das seguintes formas:

- Tente abrir o FeatherView uma vez; depois abra **Ajustes do Sistema → Privacidade e Segurança** e clique em **Abrir Mesmo Assim**.
- Ou execute `xattr -dr com.apple.quarantine /Applications/FeatherView.app` no Terminal.
- No macOS 14 e anteriores, clicar no FeatherView com a tecla Control pressionada no Finder e escolher **Abrir** também funciona; o macOS 15 removeu esse atalho.

### Compilar a partir do código-fonte

Requer as Ferramentas de Linha de Comando do Xcode (`xcode-select --install`).

```bash
git clone https://github.com/BradZhone/FeatherView.git
cd FeatherView
make install        # builds and installs to /Applications, or ~/Applications if that is not writable
```

O FeatherView requer o macOS 12 ou posterior. A instalação do [ripgrep](https://github.com/BurntSushi/ripgrep) é opcional e acelera a busca de conteúdo.

## Uso

Abra uma pasta com **Arquivo → Abrir Pasta…** (⌘O), soltando-a no ícone do Dock ou na janela, ou pela linha de comando:

```bash
open -a FeatherView ~/projects/my-app
/Applications/FeatherView.app/Contents/MacOS/FeatherView ~/projects/my-app --open README.md --open data.csv
```

Cada arquivo abre na visualização mais adequada a ele. **Visualizar → Pré-visualização** (⇧⌘V), **Pré-visualização Lado a Lado** (⌥⌘V) e **Somente Código-fonte** alternam entre a forma renderizada e o código-fonte de Markdown, HTML, tabelas e JSON.

**Espaço de trabalho flutuante.** Pressione ⇧⌘E (ou escolha **Visualizar → Espaço de Trabalho Flutuante**) e escolha uma pasta no cabeçalho do painel. Clique com o botão direito em um arquivo, pasta ou aba da janela principal e escolha **Abrir no Espaço de Trabalho Flutuante** / **Mover para o Espaço de Trabalho Flutuante** para enviá-lo ao painel, ou arraste uma aba de uma janela para a outra. Enquanto o painel estiver em primeiro plano, a barra de menus (buscar, ir para a linha, zoom, abas, Abertura Rápida) atua sobre o painel. Esc ou o atalho ocultam o painel.

**Colunas.** ⌘\\ divide o editor e ⌃1 / ⌃2 / ⌃3 focam uma coluna. Clique duas vezes em uma aba, ou pressione ⌃⌘M, para que a coluna em foco ocupe a maior parte da largura; arrastar um divisor define as larguras manualmente.

**Terminal.** ⌃\` mostra ou oculta o painel do terminal, ⌥⌘T abre um novo terminal e **Visualizar → Abrir Terminal Aqui** (ou **Abrir no Terminal** em um arquivo, pasta ou aba) inicia um terminal naquela pasta. Em um terminal em foco, teclas de controle como ⌃C, ⌃R e ⌃G vão para o shell; ⌘C copia uma seleção.

### Atalhos de teclado

| Ação | Atalho | Ação | Atalho |
|---|---|---|---|
| Abrir pasta | ⌘O | Abertura Rápida | ⌘P |
| Alternar espaço de trabalho | ⌃R | Buscar no espaço de trabalho | ⇧⌘F |
| Novo documento (rascunho) / novo arquivo | ⌘N / ⌥⌘N | Buscar / Buscar e substituir | ⌘F / ⌥⌘F |
| Salvar / Salvar tudo | ⌘S / ⌥⌘S | Ir para a linha | ⌘L |
| Fechar aba / Reabrir aba fechada | ⌘W / ⇧⌘T | Pré-visualização / Pré-visualização lado a lado | ⇧⌘V / ⌥⌘V |
| Pré-visualização em tela cheia | ⌃⌘F | Voltar / avançar (links seguidos) | ⌃⌘← / ⌃⌘→ |
| Espaço de trabalho flutuante (global) | ⇧⌘E | Árvore de arquivos / Ocultar barra lateral | ⌃⌘1 / ⌘B |
| Adicionar próxima ocorrência / selecionar todas | ⌘D / ⇧⌘L | Adicionar cursor acima / abaixo | ⌥⌘↑ / ⌥⌘↓ |
| Mover linha para cima / baixo | ⌥↑ / ⌥↓ | Copiar linha para cima / baixo | ⇧⌥↑ / ⇧⌥↓ |
| Apagar linha | ⇧⌘K | Ativar/desativar comentário de linha | ⌘/ |
| Dobrar / desdobrar | ⌥⌘[ / ⌥⌘] | Expandir / reduzir seleção | ⌃⇧⌘→ / ⌃⇧⌘← |
| Painel do terminal | ⌃` | Novo terminal | ⌥⌘T |
| Dividir editor | ⌘\ | Focar coluna 1–3 | ⌃1 / ⌃2 / ⌃3 |
| Maximizar coluna em foco | ⌃⌘M | Quebra de linha / Minimapa | ⌥⌘Z / ⌥⌘M |
| Mostrar arquivos ocultos | ⇧⌘. | Ampliar / reduzir / redefinir zoom | ⌘= / ⌘- / ⌘0 |
| Abrir como texto / hexadecimal | ⌥⌘1 / ⌥⌘2 | Ajustes | ⌘, |

Dentro do espaço de trabalho flutuante: ⌘N novo rascunho, ⇧⌘N nova pasta, ⌘S salvar, ⌥⌘S salvar tudo, ⌘W fechar aba, ⇧⌘T reabri-la, ⌘1…⌘9 ir para uma aba, ⌃⇥ ou ⇧⌘] / ⇧⌘[ próxima / anterior aba, ⌘F / ⌥⌘F buscar / substituir, ⌘L ir para a linha, ⌘P abertura rápida, ⌘+ / ⌘- zoom, ⇧⌘V código-fonte / pré-visualização, ⌥⌘V lado a lado, ⌘B barra lateral, ⌘[ / ⌘] voltar / avançar (no editor, diminuir / aumentar o recuo), Esc fecha a barra de busca e, em seguida, oculta o painel.

## Configuração

**Ajustes** (⌘,) controla a aparência (clara, escura ou do sistema), o idioma da interface, os arquivos ocultos e os nomes sempre ocultos (por exemplo `.git` e `.DS_Store`, com curingas permitidos), as pastas ignoradas pela busca (por exemplo `node_modules`), se o `.gitignore` é respeitado, o salvamento automático, a quebra de linha, o minimapa, o fechamento automático de parênteses, colchetes e aspas, se a pré-visualização de Markdown carrega imagens da web, e o atalho, as pastas e o comportamento de ocultação ao perder o foco do espaço de trabalho flutuante.

**FeatherView → Apps Padrão…** permite escolher quais tipos de arquivo abrem no FeatherView quando clicados duas vezes no Finder; desmarcar um tipo restaura o aplicativo anterior. A instalação do FeatherView nunca altera um padrão por conta própria.

**Idioma.** O FeatherView está disponível em inglês, chinês simplificado, chinês tradicional, japonês, coreano, alemão, francês, espanhol, português (Brasil), russo e italiano. Na primeira abertura, ele segue a ordem de idiomas definida em **Ajustes do Sistema → Geral → Idioma e Região**. Para usar outro idioma apenas no FeatherView, escolha-o em **Ajustes → Idioma** (⌘,) e clique em **Reabrir Agora**, ou adicione o FeatherView em **Aplicativos** na página Idioma e Região do sistema; as duas configurações permanecem sincronizadas.

## Estrutura do projeto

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

As decisões de design estão descritas em [docs/architecture.md](docs/architecture.md). As convenções de desenvolvimento, incluindo como adicionar ou alterar textos exibidos ao usuário, estão em [CONTRIBUTING.md](CONTRIBUTING.md).

## Perguntas frequentes

**O FeatherView é gratuito?**
Sim. Ele é de código aberto sob a Licença MIT, sem conta, assinatura nem compras dentro do app.

**Em quais Macs ele funciona?**
macOS 12 Monterey ou posterior. O download é um binário universal executado nativamente em Macs com Apple silicon e Intel.

**Ele envia algum dado?**
Não. Não há telemetria, conta nem verificação de atualizações. As únicas requisições de rede são as imagens da web vinculadas por um arquivo Markdown (que podem ser desativadas nos Ajustes) e o que uma página HTML aberta por você carregar por conta própria.

**Qual é a diferença entre ele e a Visualização Rápida ou o app Pré-Visualização?**
A Visualização Rápida mostra um arquivo de cada vez e não permite editá-lo. O FeatherView mantém uma pasta aberta com árvore de arquivos, abas, busca em todos os arquivos e um terminal, renderiza Markdown, tabelas e JSON, e alterna para o código-fonte para editá-los.

**Ele substitui o VS Code ou o Zed?**
Não. Ele foi feito para leitura e edições rápidas ao lado de um IDE completo, usando cerca de um décimo da memória. Não tem servidores de linguagem, depurador, integração com Git nem extensões.

**Quais arquivos ele abre?**
Markdown, HTML, CSV, TSV e JSON Lines, JSON, YAML, TOML e listas de propriedades, pastas de trabalho do Excel (com edição), documentos do Word (somente leitura), bancos de dados SQLite, arquivos compactados, imagens (inclusive SVG e HEIC), PDFs e logs grandes, além de realce de sintaxe para mais de 40 linguagens de programação. Outros arquivos abrem como texto, em hexadecimal ou na Visualização Rápida.

**Por que o macOS exibe um aviso na primeira vez que eu o abro?**
As versões publicadas têm assinatura ad hoc, mas não são notarizadas pela Apple. Permita a abertura uma única vez como descrito em [Instalação](#instalação).

**Quais idiomas são suportados?**
Inglês, chinês simplificado e tradicional, japonês, coreano, alemão, francês, espanhol, português (Brasil), russo e italiano. Ele segue o idioma do sistema ou o escolhido nos Ajustes.

## Limitações

- O aplicativo não é notarizado; a primeira abertura precisa ser permitida manualmente (consulte [Instalação](#instalação)).
- Não há suporte a servidores de linguagem (ir para a definição, preenchimento automático, diagnósticos) nem integração com Git.
- Caracteres além de 32 KB em uma única linha não são exibidos, embora sejam mantidos e editados corretamente (um problema apenas para código minificado extremo). Arquivos com mais de um milhão de linhas ou 32 MB não recebem quebra de linha.
- Não é possível tornar o FeatherView o app padrão para `.html`, porque o macOS vincula esse tipo ao navegador padrão.

## Licença

O FeatherView é distribuído sob a [Licença MIT](LICENSE). Copyright © 2026 BradZhone.
