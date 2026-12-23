<p align="center"><img src="docs/images/icon.png" width="128" alt="Icono de FeatherView"></p>

<h1 align="center">FeatherView</h1>

<p align="center">
Un espacio de trabajo nativo para macOS, ligero como una pluma, para leer, previsualizar y hacer ediciones rápidas.<br>
Markdown, HTML, CSV, JSON, imágenes, PDF, bases de datos, un terminal y un panel flotante de notas, en unas decenas de megabytes de memoria.
</p>

<p align="center">
<a href="https://bradzhone.com/en/p/featherview">Sitio web</a> ·
<a href="https://github.com/BradZhone/FeatherView/releases/latest">Descargar</a> ·
<a href="docs/benchmark.md">Pruebas de rendimiento</a> ·
<a href="docs/architecture.md">Arquitectura</a> ·
<a href="CHANGELOG.md">Historial de cambios</a>
</p>

<p align="center">
<a href="README.md">English</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.de.md">Deutsch</a> · <a href="README.fr.md">Français</a> · <b>Español</b> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.it.md">Italiano</a>
</p>

<p align="center">
<img alt="Plataforma: macOS 12 o posterior" src="https://img.shields.io/badge/platform-macOS%2012%2B-lightgrey">
<img alt="Binario universal" src="https://img.shields.io/badge/binary-arm64%20%2B%20x86__64-lightgrey">
<img alt="Dependencias: ninguna" src="https://img.shields.io/badge/dependencies-none-brightgreen">
<img alt="Licencia: MIT" src="https://img.shields.io/badge/license-MIT-blue">
</p>

<p align="center"><img src="docs/images/en/markdown.png" width="900" alt="Un archivo Markdown con su código fuente y su previsualización renderizada en paralelo"></p>

FeatherView es un visor y editor de Markdown, visor de CSV y JSON y editor de texto ligero, gratuito y de código abierto, para Mac con macOS 12 o posterior, con Apple silicon o Intel. No tiene relación con Featherview, otra app para Mac destinada a ver imágenes.

## Por qué FeatherView

Un equipo de desarrollo ya ejecuta un IDE, un navegador, contenedores, terminales y asistentes de IA. Buena parte del trabajo restante consiste simplemente en *mirar archivos*: leer un informe generado por IA, revisar una configuración, echar un vistazo a un registro, examinar un CSV exportado. Cada una de esas tareas suele implicar abrir otra aplicación pesada.

FeatherView hace ese trabajo en una sola ventana nativa:

- **Ligero.** Entre 25 y 70 MB de memoria aproximadamente y un binario universal de 4 MB, más o menos una décima parte de un editor basado en Electron. Escrito en Objective-C sobre AppKit, sin dependencias de terceros.
- **Cada archivo en su mejor forma.** Una página renderizada, una tabla ordenable, un árbol plegable, una imagen o un PDF, con el código fuente a una pulsación de distancia para editarlo.
- **Siempre a mano.** Una función rápida global muestra un espacio de trabajo flotante sobre cualquier app, para las notas y listas de tareas que tienes junto a tu trabajo.

FeatherView no es un IDE. Deliberadamente no incluye servidores de lenguaje, depurador, integración con Git ni plugins, y está pensado para usarse junto a un IDE completo, no para sustituirlo.

## Uso de recursos

Medido en el mismo espacio de trabajo con los mismos archivos; mediana de tres ejecuciones. La memoria es la huella física que muestra el Monitor de Actividad, sumada para todos los procesos de cada aplicación. Consulta [docs/benchmark.md](docs/benchmark.md) para conocer el método, los datos sin procesar y las salvedades.

| Escenario | FeatherView | VS Code | Zed | Chrome |
|---|---:|---:|---:|---:|
| Espacio de trabajo abierto, sin archivos | **25 MB** | 536 MB | 133 MB | — |
| Archivo de código fuente, Markdown, JSON y un CSV de 20.000 filas | **70 MB** | 697 MB | 149 MB | — |
| Archivo de registro de 50 MB | **49 MB** | 723 MB | 266 MB | — |
| Informe HTML generado por IA | **98 MB** | — | — | 201 MB |
| Tamaño de la aplicación | **4 MB** | 659 MB | 176 MB | 1,5 GB |

<sub>Apple M4, 16 GB, macOS 15.5. FeatherView 1.0.1; VS Code 1.107.1 y Zed 1.27.0 con perfiles nuevos y sin extensiones; Chrome 158. La comparación refleja el coste de visualizar y hacer ediciones ligeras; VS Code y Zed ofrecen bastante más funcionalidad.</sub>

## Aspectos destacados

### Un espacio de trabajo flotante, a una función rápida de distancia

<p align="center"><img src="docs/images/en/float-demo.gif" width="900" alt="Al pulsar Mayúsculas-Comando-E sobre tu trabajo aparece el espacio de trabajo flotante; se marca una tarea en la previsualización, se añade otra en el código fuente con Retorno, que continúa la casilla, y se oculta el panel"></p>

Pulsa **⇧⌘E** desde cualquier app y aparecerá un pequeño panel, siempre en primer plano, con su propia carpeta, su árbol de archivos y sus pestañas; vuelve a pulsarlo (o pulsa Esc) y desaparecerá, devolviendo el foco a donde estabas.

- Varias carpetas, entre las que se cambia desde la cabecera del panel; las pestañas y la posición se conservan entre sesiones.
- Se edita como en la ventana principal: guardado automático y borradores con ⌘N que solo se guardan cuando tú decides; en su árbol, crear, renombrar y trasladar a la papelera, arrastrar para mover (⌥ copia), soltar desde Finder y ⌘C / ⌘V.
- Vista de código fuente o renderizada para cada archivo; las casillas de tareas se pueden marcar directamente en la previsualización.
- Opcionalmente, se oculta en cuanto haces clic en otro sitio. La función rápida se puede configurar en Ajustes.

### Columnas de editor y un terminal de verdad

![Dos columnas de editor con un panel de terminal debajo](docs/images/en/split.png)

Hasta tres columnas de editor y tres columnas de terminal, cada una con sus propias pestañas. Arrastra una pestaña al borde de una columna para dividirla, o al centro para combinarlas. ⌃\` abre un panel de terminal con tu shell de inicio de sesión (color verdadero, notificación del ratón, entrada mediante métodos de entrada), y al mover un terminal entre el panel y una pestaña se conserva la sesión.

### Los datos, como datos

| CSV como tabla ordenable y filtrable | Código fuente JSON junto a un árbol plegable |
|---|---|
| ![Tabla CSV](docs/images/en/table.png) | ![Árbol JSON](docs/images/en/json.png) |

## Casos de uso

- **Revisar lo que genera la IA.** Los informes HTML se renderizan con sus estilos y scripts, el Markdown se compone de forma nativa, los cuadernos muestran celdas y salidas, y los CSV o JSON generados se abren como tablas y árboles.
- **Notas y listas de tareas junto a tu trabajo.** Ten una carpeta de notas en Markdown en el espacio de trabajo flotante; las listas continúan al pulsar Retorno y las casillas se marcan desde la previsualización.
- **Registros.** Los archivos de cientos de megabytes se abren al instante (proyectados en memoria); el ajuste de líneas, ir a la línea y la búsqueda funcionan con ese tamaño.
- **Inspección de datos.** CSV, TSV y JSON Lines se convierten en tablas; las bases de datos SQLite se pueden explorar y consultar en solo lectura; JSON y las listas de propiedades se convierten en árboles.
- **Configuración.** YAML, TOML, JSON, `.env`, Dockerfiles y scripts de shell se resaltan y se editan rápidamente.
- **Equipos con poca memoria.** Reserva el IDE para escribir y depurar; abre aquí todo lo que solo necesita leerse.
## Funciones

| Área | Capacidades |
|---|---|
| Texto y código | Deshacer/rehacer, buscar y reemplazar, ir a la línea; varios cursores (⌥-clic, ⌘D, ⇧⌘L, selección en columna) y comandos de línea (mover, copiar, eliminar, unir, ordenar, comentar); cierre automático de corchetes y comillas, emparejamiento de corchetes; plegado de código, guías de sangría, espacios en blanco visibles; ajuste de líneas (respetando palabras, texto CJK y sangría); minimapa; resaltado para más de 40 lenguajes; codificaciones detectadas y conservadas al guardar (UTF-8, UTF-16, GB18030, Big5, Shift-JIS, EUC-KR, Windows-1252); se conserva CRLF; recuento de caracteres del archivo y de la selección |
| Markdown | Renderizado nativo (tablas, código, imágenes, insignias, front matter); disposiciones de código fuente, en paralelo y previsualización con desplazamiento sincronizado; previsualización a pantalla completa (⌃⌘F); los enlaces se siguen en la misma pestaña con atrás y adelante (⌃⌘← / ⌃⌘→); casillas de tareas que se marcan desde la previsualización, incluidas las líneas con `[ ]` sueltos; las listas y casillas continúan al pulsar Retorno (Esc retira el nuevo marcador) |
| HTML | Renderizado con WebKit, con scripts y recursos locales; vista de código fuente en paralelo |
| CSV, TSV, JSON Lines | Vista de tabla con ordenación, filtrado por columna, copia como TSV y salto al código fuente; hasta 500.000 filas |
| JSON, plist, cuadernos | Árbol plegable que conserva el orden de las claves, con rutas y números de línea; celdas y salidas de `.ipynb` |
| Imágenes, SVG, PDF | Zoom (también con ⌘ y desplazamiento) y giro; SVG vectorial; miniaturas de PDF, disposición a dos páginas y búsqueda |
| Excel y Word | Vista de hoja de cálculo con formatos, celdas combinadas, paneles inmovilizados y pestañas de hojas, con una edición que solo escribe las celdas modificadas; vista de páginas de Word (solo lectura) con «Abrir en Pages / Word» |
| SQLite y archivos comprimidos | Tablas, vistas, esquema y SQL ad hoc en solo lectura; listados de zip, tar.gz, 7z, rar, jar, apk, whl, deb e iso con extracción de elementos individuales |
| Terminal | Shell de inicio de sesión en un panel inferior o en una pestaña; ANSI de 16 colores, 256 colores y color verdadero; notificación del ratón, pegado entre corchetes (bracketed paste), entrada mediante métodos de entrada; ⌘-clic abre una dirección web o una ruta de archivo (un `file:line:col` de un compilador se abre en esa línea); los archivos que se sueltan o se pegan se escriben como rutas entre comillas; ⌘K borra; las sesiones se conservan al moverlas entre el panel y una pestaña |
| Vista dividida | Hasta tres columnas de editor y tres columnas de terminal, cada una con su propia tira de pestañas; arrastra pestañas para dividir, combinar o reordenar sin perder documentos ni el estado del terminal |
| Espacio de trabajo flotante | Función rápida global (por omisión ⇧⌘E), con sus propias carpetas, árbol, pestañas y borradores; edición con guardado automático; buscar y reemplazar, ir a la línea, zoom; código fuente, previsualización o en paralelo; imágenes, PDF y listas de propiedades binarias; su árbol admite arrastrar, soltar desde Finder y ⌘C / ⌘V; las pestañas se mueven entre él y la ventana principal arrastrándolas; ocultación opcional al perder el foco |
| Espacio de trabajo | Árbol de archivos que refleja los cambios externos, selección múltiple y operaciones por lotes; arrastrar para mover (⌥ copia), soltar desde Finder para copiar dentro, ⌘C / ⌘V, Duplicar; Abrir en el terminal, Copiar ruta relativa y Mostrar en el árbol de archivos desde una pestaña; las pestañas siguen a los archivos que otras apps renombran o mueven; las pestañas con el mismo nombre muestran las carpetas que las distinguen; los archivos soltados en cualquier otro punto de la ventana se abren; Apertura rápida (⌘P) por nombre o por una ruta absoluta escrita (se abre un archivo, también en `:línea`; una carpeta pasa a ser el espacio de trabajo), y el menú de una pestaña puede abrir su carpeta contenedora como espacio de trabajo, búsqueda en el espacio de trabajo con expresiones regulares y ámbitos de inclusión/exclusión, borradores sin título, restauración de la sesión, aspecto claro/oscuro/del sistema, guardado automático |
| Idiomas | Inglés, chino simplificado y tradicional, japonés, coreano, alemán, francés, español, portugués (Brasil), ruso e italiano; sigue el idioma del sistema por omisión, o se puede elegir en Ajustes |

## Instalación

### Homebrew

```bash
brew tap bradzhone/tap
brew trust bradzhone/tap        # Homebrew 7 and later ask once before loading a third-party tap
brew install --cask bradzhone/tap/featherview   # nombre completo: otra app llamada Featherview tiene su propio tap
```

### Descarga

Descarga `FeatherView-<version>-macos-universal.zip` desde [Releases](https://github.com/BradZhone/FeatherView/releases/latest). Se ejecuta de forma nativa en Mac con Apple silicon e Intel. Descomprímelo y mueve **FeatherView.app** a la carpeta Aplicaciones.

La aplicación tiene una firma ad hoc y Apple no la ha notarizado, por lo que Gatekeeper bloquea el primer inicio. Permítelo una vez de cualquiera de estas formas:

- Intenta abrir FeatherView una vez; después, abre **Ajustes del Sistema → Privacidad y seguridad** y haz clic en **Abrir igualmente**.
- O bien ejecuta `xattr -dr com.apple.quarantine /Applications/FeatherView.app` en Terminal.
- En macOS 14 y versiones anteriores, también funciona hacer clic en FeatherView con la tecla Control pulsada en Finder y elegir **Abrir**; macOS 15 eliminó ese atajo.

### Compilar desde el código fuente

Requiere las Command Line Tools de Xcode (`xcode-select --install`).

```bash
git clone https://github.com/BradZhone/FeatherView.git
cd FeatherView
make install        # builds and installs to /Applications, or ~/Applications if that is not writable
```

FeatherView requiere macOS 12 o posterior. Instalar [ripgrep](https://github.com/BurntSushi/ripgrep) es opcional y acelera la búsqueda en el contenido.

## Uso

Abre una carpeta con **Archivo → Abrir carpeta…** (⌘O), soltándola sobre el icono del Dock o sobre la ventana, o desde la línea de comandos:

```bash
open -a FeatherView ~/projects/my-app
/Applications/FeatherView.app/Contents/MacOS/FeatherView ~/projects/my-app --open README.md --open data.csv
```

Cada archivo se abre en la vista que mejor le conviene. **Visualización → Previsualización** (⇧⌘V), **Previsualización en paralelo** (⌥⌘V) y **Solo código fuente** alternan entre la forma renderizada y el código fuente de Markdown, HTML, tablas y JSON.

**Espacio de trabajo flotante.** Pulsa ⇧⌘E (o elige **Visualización → Espacio de trabajo flotante**) y luego elige una carpeta en la cabecera del panel. Haz clic con el botón derecho en un archivo, una carpeta o una pestaña de la ventana principal y elige **Abrir en el espacio de trabajo flotante** / **Mover al espacio de trabajo flotante** para enviarlo allí, o arrastra una pestaña de una ventana a la otra. Mientras el panel está en primer plano, la barra de menús (buscar, ir a la línea, zoom, pestañas, apertura rápida) actúa sobre el panel. Esc o la función rápida ocultan el panel.

**Columnas.** ⌘\\ divide el editor y ⌃1 / ⌃2 / ⌃3 activan una columna. Haz doble clic en una pestaña, o pulsa ⌃⌘M, para que la columna activa ocupe la mayor parte del ancho; al arrastrar un divisor, los anchos se ajustan a mano.

**Terminal.** ⌃\` muestra u oculta el panel del terminal, ⌥⌘T abre un nuevo terminal y **Visualización → Abrir terminal aquí** (o **Abrir en el terminal** sobre un archivo, una carpeta o una pestaña) inicia uno en esa carpeta. En un terminal activo, las teclas de control como ⌃C, ⌃R y ⌃G van a la shell; ⌘C copia la selección.

### Funciones rápidas de teclado

| Acción | Función rápida | Acción | Función rápida |
|---|---|---|---|
| Abrir carpeta | ⌘O | Apertura rápida | ⌘P |
| Cambiar de espacio de trabajo | ⌃R | Buscar en el espacio de trabajo | ⇧⌘F |
| Nuevo documento (borrador) / nuevo archivo | ⌘N / ⌥⌘N | Buscar / Buscar y reemplazar | ⌘F / ⌥⌘F |
| Guardar / Guardar todo | ⌘S / ⌥⌘S | Ir a la línea | ⌘L |
| Cerrar pestaña / Reabrir pestaña cerrada | ⌘W / ⇧⌘T | Previsualización / Previsualización en paralelo | ⇧⌘V / ⌥⌘V |
| Previsualización a pantalla completa | ⌃⌘F | Atrás / adelante (enlaces seguidos) | ⌃⌘← / ⌃⌘→ |
| Espacio de trabajo flotante (global) | ⇧⌘E | Árbol de archivos / Ocultar barra lateral | ⌃⌘1 / ⌘B |
| Añadir siguiente coincidencia / seleccionar todas | ⌘D / ⇧⌘L | Añadir cursor encima / debajo | ⌥⌘↑ / ⌥⌘↓ |
| Mover línea arriba / abajo | ⌥↑ / ⌥↓ | Copiar línea arriba / abajo | ⇧⌥↑ / ⇧⌥↓ |
| Eliminar línea | ⇧⌘K | Comentar/descomentar línea | ⌘/ |
| Contraer / expandir | ⌥⌘[ / ⌥⌘] | Ampliar / reducir selección | ⌃⇧⌘→ / ⌃⇧⌘← |
| Panel del terminal | ⌃` | Nuevo terminal | ⌥⌘T |
| Dividir editor | ⌘\ | Activar columna 1–3 | ⌃1 / ⌃2 / ⌃3 |
| Maximizar la columna activa | ⌃⌘M | Ajuste de líneas / Minimapa | ⌥⌘Z / ⌥⌘M |
| Mostrar archivos ocultos | ⇧⌘. | Ampliar / reducir / restablecer zoom | ⌘= / ⌘- / ⌘0 |
| Abrir como texto / hexadecimal | ⌥⌘1 / ⌥⌘2 | Ajustes | ⌘, |

Dentro del espacio de trabajo flotante: ⌘N nuevo borrador, ⇧⌘N nueva carpeta, ⌘S guardar, ⌥⌘S guardar todo, ⌘W cerrar pestaña, ⇧⌘T reabrirla, ⌘1…⌘9 ir a una pestaña, ⌃⇥ o ⇧⌘] / ⇧⌘[ pestaña siguiente / anterior, ⌘F / ⌥⌘F buscar / reemplazar, ⌘L ir a la línea, ⌘P apertura rápida, ⌘+ / ⌘- zoom, ⇧⌘V código fuente / previsualización, ⌥⌘V en paralelo, ⌘B barra lateral, ⌘[ / ⌘] atrás / adelante (en el editor, reducir / aumentar la sangría), Esc cierra la barra de búsqueda y, después, oculta el panel.

## Configuración

**Ajustes** (⌘,) controla el aspecto (claro, oscuro o el del sistema), el idioma de la interfaz, los archivos ocultos y los nombres que se ocultan siempre (por ejemplo, `.git` y `.DS_Store`; se admiten comodines), las carpetas que omite la búsqueda (por ejemplo, `node_modules`), si se respeta `.gitignore`, el guardado automático, el ajuste de líneas, el minimapa, el cierre automático de corchetes y comillas, si la previsualización de Markdown carga imágenes de internet, y la función rápida, las carpetas y el comportamiento de ocultación al perder el foco del espacio de trabajo flotante.

**FeatherView → Apps por omisión…** permite elegir qué tipos de archivo se abren en FeatherView al hacer doble clic en ellos en Finder; al deseleccionar un tipo, se restaura la aplicación anterior. Instalar FeatherView nunca cambia por sí solo ninguna app por omisión.

**Idioma.** FeatherView está disponible en inglés, chino simplificado, chino tradicional, japonés, coreano, alemán, francés, español, portugués (Brasil), ruso e italiano. En el primer inicio sigue el orden de idiomas de **Ajustes del Sistema → General → Idioma y región**. Para usar otro idioma solo en FeatherView, elígelo en **Ajustes → Idioma** (⌘,) y haz clic en **Reabrir ahora**, o añade FeatherView en **Aplicaciones** en la página Idioma y región del sistema; ambos ajustes se mantienen sincronizados.

## Estructura del proyecto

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

Las decisiones de diseño se describen en [docs/architecture.md](docs/architecture.md). Las convenciones de desarrollo, incluido cómo añadir o modificar textos visibles para el usuario, se encuentran en [CONTRIBUTING.md](CONTRIBUTING.md).

## Preguntas frecuentes

**¿FeatherView es gratuito?**
Sí. Es de código abierto con la Licencia MIT, sin cuenta, suscripción ni compras dentro de la app.

**¿En qué Mac funciona?**
macOS 12 Monterey o posterior. La descarga es un binario universal que se ejecuta de forma nativa en Mac con Apple silicon e Intel.

**¿Envía algún dato?**
No. No hay telemetría, cuenta ni comprobación de actualizaciones. Las únicas solicitudes de red son las imágenes de internet a las que enlaza un archivo Markdown (se pueden desactivar en Ajustes) y lo que cargue por sí misma una página HTML que abras.

**¿En qué se diferencia de Vista rápida o de Vista Previa?**
Vista rápida muestra un solo archivo cada vez y no permite editarlo. FeatherView mantiene abierta una carpeta con un árbol de archivos, pestañas, búsqueda en todos los archivos y un terminal, renderiza Markdown, tablas y JSON, y cambia al código fuente para editarlos.

**¿Sustituye a VS Code o Zed?**
No. Está pensado para leer y hacer ediciones rápidas junto a un IDE completo, con aproximadamente una décima parte de la memoria. No tiene servidores de lenguaje, depurador, integración con Git ni extensiones.

**¿Qué archivos puede abrir?**
Markdown, HTML, CSV, TSV y JSON Lines, JSON, YAML, TOML y listas de propiedades, libros de Excel (con edición), documentos de Word (solo lectura), bases de datos SQLite, archivos comprimidos, imágenes (incluidas SVG y HEIC), PDF y registros grandes, además de resaltado de sintaxis para más de 40 lenguajes de programación. Los demás archivos se abren como texto, en hexadecimal o en Vista rápida.

**¿Por qué macOS muestra un aviso la primera vez que lo abro?**
Las versiones publicadas tienen una firma ad hoc, pero Apple no las ha notarizado. Permite el primer inicio una vez como se explica en [Instalación](#instalación).

**¿Qué idiomas admite?**
Inglés, chino simplificado y tradicional, japonés, coreano, alemán, francés, español, portugués (Brasil), ruso e italiano. Sigue el idioma del sistema o el que elijas en Ajustes.

## Limitaciones

- La aplicación no está notarizada; hay que permitir manualmente el primer inicio (consulta [Instalación](#instalación)).
- No hay compatibilidad con servidores de lenguaje (ir a la definición, autocompletado, diagnósticos) ni integración con Git.
- Los caracteres que superan los 32 KB en una sola línea no se muestran, aunque se conservan y se editan correctamente (solo afecta a código minificado extremo). No se ajustan las líneas de los archivos de más de un millón de líneas o 32 MB.
- `.html` no se puede asignar a FeatherView como app por omisión, porque macOS lo asocia al navegador web por omisión.

## Licencia

FeatherView se publica bajo la [Licencia MIT](LICENSE). Copyright © 2026 BradZhone.
