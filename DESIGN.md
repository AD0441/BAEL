---
name: Bael
description: Sistema visual nativo macOS observado en 0.6.0, con la composición A aprobada.
colors:
  petroleum-light: "rgb(13.7% 29% 37.6%)"
  petroleum-dark: "rgb(51% 71% 77%)"
  canvas-light: "rgb(96.5% 97% 97.8%)"
  canvas-dark: "rgb(7.5% 8.5% 10%)"
  secondary-light: "rgb(36% 39% 43%)"
  secondary-dark: "rgb(68% 72% 77%)"
  critical-light: "rgb(70% 14% 10%)"
  critical-dark: "rgb(100% 55% 52%)"
  caution-light: "rgb(52% 34% 2%)"
  caution-dark: "rgb(100% 82% 39%)"
  success-light: "rgb(9% 42% 22%)"
  success-dark: "rgb(46% 85% 61%)"
  brand-tile: "#111B26"
  brand-ivory: "#E8E6D9"
typography:
  page-title:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "25pt"
    fontWeight: 600
    letterSpacing: "-0.4pt"
  body:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
  table:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "12pt"
    fontWeight: 400
  table-header:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "12pt"
    fontWeight: 600
  brand-name:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "14pt"
    fontWeight: 600
    letterSpacing: "1.2pt"
  credit:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "10pt"
  support:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "11pt"
  help-glyph:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "13pt"
rounded:
  panel: "12pt"
  editor: "8pt"
spacing:
  compact: "8pt"
  field-stack: "10pt"
  section: "12pt"
  group: "14pt"
  inspector-stack: "16pt"
  panel: "18pt"
  document: "20pt"
  processing-edge: "22pt"
  page: "28pt"
  project: "32pt"
components:
  page-heading:
    typography: "{typography.page-title}"
  work-panel:
    rounded: "{rounded.panel}"
    padding: "{spacing.panel}"
  text-input:
    typography: "{typography.body}"
    rounded: "{rounded.editor}"
    height: "180pt"
  input-kind:
    width: "148pt"
  table-cell:
    typography: "{typography.table}"
    width: "150pt"
    height: "46pt"
    padding: "0pt 10pt"
  table-header:
    typography: "{typography.table-header}"
    width: "150pt"
    height: "34pt"
    padding: "0pt 10pt"
  sheet-preview:
    rounded: "{rounded.editor}"
  status-message:
    rounded: "{rounded.editor}"
    padding: "10pt"
  help-button:
    typography: "{typography.help-glyph}"
    width: "22pt"
    height: "22pt"
  delivery-bar:
    padding: "13pt 22pt"
  brand-footer:
    padding: "{spacing.panel}"
---

# Design System: Bael

## Overview

**Creative North Star: "Simplicidad con impacto"**

Bael conserva el mundo visual de la familia METATRON/NABERIUS/PAIMON/VAPULA/RAZIEL y la continuidad con ASTAROTH: controles de macOS, tipografía del sistema, acento petróleo adaptativo y sello original de dos puertas enlazadas. El lienzo casi blanco o carbón permite distinguir superficies de trabajo, datos y navegación sin competir con la lectura. La autoría y el apoyo voluntario permanecen visibles.

La composición A elegida por el usuario concentra el trabajo en un documento central, un inspector derecho y una franja persistente de revisión y entrega. La entrada se pliega al preparar el resultado; el nombre del archivo sigue visible en la cabecera. Rojo, amarillo y verde comunican incidencias, precauciones y comprobaciones concretas mediante texto y símbolos. Las ayudas «?» explican las decisiones junto al control correspondiente. La densidad es de una herramienta de escritorio nativa, con divisores finos y agrupaciones contenidas.

Actualización autorizada del sistema observado en 0.6.0, el 2026-12-10 (America/Santiago). Autoridad: [propuesta A](.impeccable/mocks/bael-visual-proposals/A-inspector.png), selección y adiciones del usuario registradas en la [superficie](.impeccable/surfaces/sources-baelapp-workspaceview-swift-modern.md), fuentes SwiftUI y las 14 capturas de [design-a-0.6](docs/evidence/design-a-0.6/). La procedencia de familia continúa en [BRAND.md](docs/BRAND.md). La extracción previa de 0.1.0 y sus seis capturas se conservan como historia; sus tamaños de título, sidebar, editores y ausencia de inspector ya no describen el sistema actual. El cierre visual y sus límites se registran en [VISUAL_DESIGN_REVIEW.md](docs/VISUAL_DESIGN_REVIEW.md).

**Key Characteristics:**

- Controles nativos y San Francisco del sistema, con español e inglés.
- Petróleo adaptativo, lienzo claro/carbón y superficies semánticas de macOS.
- Documento central, inspector derecho y revisión/entrega persistente en el procesamiento.
- Estados rojo/amarillo/verde acompañados de texto y símbolo; ayuda contextual «?».
- Sello original, autoría literal y Ko-fi de la familia.

## Colors

El petróleo conserva sus valores originales; lienzo, texto secundario y estados tienen pares Aqua/Dark Aqua extraídos de `Brand.swift` y `ContextHelp.swift`. El frontmatter conserva los componentes sRGB exactos como porcentajes, sin redondearlos a otro color.

### Primary

- **Petróleo profundo / luminoso** (`petroleum-light`, `petroleum-dark`): `Brand.accent` en marca, SF Symbols monocromos de navegación, tint de controles y borde de foco del editor.

### Secondary

- **Incidencia roja** (`critical-light`, `critical-dark`): identificadores potencialmente visibles, referencias desconocidas, errores de lote y estado de error. Símbolo `exclamationmark.octagon.fill`.
- **Precaución amarilla** (`caution-light`, `caution-dark`): límites de inspección, datos restaurados sensibles, composición PDF y cuidado de la clave de respaldo. Símbolo `exclamationmark.triangle.fill`.
- **Comprobación verde** (`success-light`, `success-dark`): comprobación indicada, bóveda guardada, entrega verificada o documento restaurado. Símbolo `checkmark.circle.fill` en mensajes; otras etiquetas conservan sus símbolos de contexto.

Los mensajes `StatusMessage` usan el color de estado en el símbolo y un fondo al 8 %; el texto conserva el color primario nativo. Rojo y amarillo no son un segundo acento de marca. El verde puede convivir con una precaución: ausencia de coincidencias en patrones revisados y riesgo por contexto son afirmaciones distintas.

### Neutral

- **Lienzo claro / carbón** (`canvas-light`, `canvas-dark`): `Brand.canvas` en el detalle y alternancia de filas de la muestra.
- **Texto secundario claro / oscuro** (`secondary-light`, `secondary-dark`): `Brand.secondary` en subtítulos, avisos, metadatos y ayuda.
- **Azul profundo de baldosa** (`brand-tile`) y **marfil del sello** (`brand-ivory`): icono y recursos de marca; no sustituyen las superficies de ventana.
- **Superficies nativas**: `NSColor.textBackgroundColor` en paneles, editores y datos; `controlBackgroundColor` en encabezados de tabla; `windowBackgroundColor` en entrega, hojas y ayuda; `separatorColor` en divisores y bordes. El inspector superpone superficie de texto al 65 %. Selección, enlaces, texto primario y controles deshabilitados siguen al sistema. Estos roles dinámicos no se congelan en valores tomados de una captura.

**The Scoped Status Rule.** Cada estado describe la comprobación o precaución escrita junto a su símbolo; ningún color certifica anonimato.

**The Native Surface Rule.** El acento de marca convive con las superficies, selección y estados nativos; no los sustituye.

## Typography

**Display Font:** San Francisco del sistema mediante SwiftUI `.system`.
**Body Font:** San Francisco y estilos semánticos de SwiftUI.
**Label/Mono Font:** sistema; diseño monoespaciado solo en la clave de recuperación y dígitos monoespaciados en cantidades de inspección.

La pila CSS del frontmatter es una traducción para lectores de DESIGN.md. La fuente y métricas nativas son la autoridad; no hay fuente descargada, escala modular ni altura de línea global fijada.

### Hierarchy

- **Título de página** (`page-title`): `PageHeading`, incluida la bienvenida; semibold y tracking ligeramente cerrado. Subtítulo separado por 6 pt, en `Brand.secondary` y con crecimiento vertical.
- **Headline**: secciones de documento, inspector y paneles usan `.headline`.
- **Body / Callout**: editor con `.body`; explicaciones, tratamientos y contenido de lotes con `.callout` según la fuente. No se fija un cuerpo global de 13 pt.
- **Table / Table Header**: celdas regulares y cabeceras semibold, dos líneas como máximo, texto seleccionable y valor completo disponible en ayuda al posar el puntero.
- **Caption**: metadatos, instrucciones copiables, alcance, revisión y estado inferior usan `.caption`; los controles del inspector usan `.controlSize(.small)`.
- **Marca / Autoría / Apoyo**: roles `brand-name`, `credit` y `support`. La autoría conserva la cadena «Creado por Sebastián Pastén F.».
- **Ayuda**: glifo `questionmark.circle` en `help-glyph`; título del popover `.headline` y explicación `.callout`.

## Layout

Todas las medidas de fuente son puntos lógicos. `NavigationSplitView` utiliza sidebar mínima 190, ideal 210 y máxima 260 pt. Cabecera de marca con margen horizontal 20 y vertical 18 pt; filas con 4 pt verticales adicionales. El pie compacto de autoría y Ko-fi queda debajo del `List.sidebar`. El detalle tiene `Brand.canvas` y una barra de estado fuera del contenido con margen horizontal 20 y vertical 10 pt. La ventana declara tamaño inicial 1280 × 850 y mínimo 940 × 640 pt; la evidencia mínima obtenida es 940 × 692 pt. No se presenta el mínimo declarado como captura conseguida.

En Proteger/Restaurar, una cabecera persistente tiene márgenes horizontales de 22 y verticales de 18 pt. Reúne `PageHeading`, apertura de archivo, «Fuente/Source: nombre» y selector Texto/Excel (`input-kind`). El bloque de apertura/fuente admite hasta 180 pt; el nombre se trunca por el medio a una línea y ofrece ayuda con el valor completo. Permanece fuera del disclosure de entrada.

El área central divide documento e inspector mediante un divisor. El inspector conserva el lado derecho a todas las anchuras admitidas: ancho `max(260 pt, 30,5 % del área de procesamiento)`, margen 18 pt y scroll vertical independiente. Sus tratamientos por columna tienen otro scroll, máximo 420 pt antes del resultado y 255 pt después. El documento tiene margen 20 pt y separación 18 pt, con scroll propio. La entrada original se pliega al aparecer la salida y se puede expandir para corregir; un cambio invalida el resultado. No hay cambio a un inspector inferior ni breakpoint móvil.

El editor de texto utiliza `text-input`. La muestra Excel de entrada mide al menos 220 pt antes del resultado (`max(220, altura disponible − 185)`) y 160 pt cuando ya existe salida. Resultado de tabla o texto: `max(220, altura disponible − 390)` con entrada expandida, o `max(220, altura disponible − 145)` con entrada plegada. La tabla permite desplazamiento horizontal y vertical; al mínimo no promete mostrar todas las columnas simultáneamente. Muestra hasta 20 filas de datos y 8 columnas, más encabezados. Cada celda tiene un marco de 150 pt y 10 pt de margen horizontal por lado: ocupación de 170 pt. Alturas en `table-cell` y `table-header`; el ancho del selector de hoja admite hasta 340 pt.

La franja de entrega usa `safeAreaInset`, separación 12 pt y `delivery-bar`; conserva confirmación y acciones fuera del scroll. La barra de estado de la app queda debajo. Informes usa la misma técnica con margen horizontal 28 y vertical 14 pt, cuando hay un lote elegido. Proyecto utiliza margen 32 pt y máximo 850 pt; Bóveda y Opciones, margen 28 y máximo 850 pt; Informes, margen 28 y máximo 1050 pt. Opciones mantiene título y selector de cinco categorías fuera del scroll. `SettingLine` separa etiqueta/control con 20 pt y altura mínima 30 pt; idioma tiene 180 pt, apariencia 240 pt y preferencias de seguridad/conservación 120 pt. Settings nativo incorpora `OptionsView` en 560 × 640 pt; la evidencia principal de Opciones pertenece a la ventana de trabajo.

Las hojas de creación, recuperación, clave de respaldo y proyectos anteriores conservan margen 28 pt y anchos 450, 480, 540 y 600 pt. La ayuda tiene ancho 330 pt, margen 20 pt y separación 12 pt; la muestra de ayuda ocupa 330 × 205 pt. Son medidas de la vista, no una promesa sobre la geometría de todas las ventanas del sistema.

**The Persistent Delivery Rule.** La revisión y la acción de entrega permanecen fuera del scroll del documento y del inspector en las vistas de procesamiento.

## Elevation & Depth

La app no define sombras propias. La profundidad procede del lienzo, paneles de superficie nativa, divisores y bordes finos; macOS resuelve elevación, foco, hover y presión de botones, campos, toolbar, hojas, alertas y popovers. `WorkPanel` delimita el contenido con `separatorColor` al 45 % y trazo de 0,5 pt; la tabla usa separador al 50 % y trazo de 0,5 pt. No hay animaciones decorativas, duraciones ni curvas explícitas de la app; la respuesta de los controles pertenece al sistema.

## Shapes

Paneles suavemente redondeados (`panel`) y editores, muestras y avisos con un radio menor (`editor`). Son radios explícitos de contenedores SwiftUI; no se imponen a botones, pickers, anillos de foco ni selección del sistema. El editor marca foco con borde petróleo de 1,5 pt; en reposo usa separador al 60 % y 0,5 pt.

El sello exclusivo representa dos puertas enlazadas y terminales emparejados, con geometría normalizada 100 × 100 en `MarkGeometry`. La cabecera de sidebar usa 28 × 28 pt y trazo 1,5 pt; `BrandFooter` completo usa 30 × 30 pt y trazo 1,3 pt. Extremos y uniones redondos. El generador conserva el maestro de 1024 × 1024 y sus ajustes raster para tamaños pequeños. La geometría es original; no se le atribuye procedencia histórica.

## Components

### Buttons

Acciones nativas, concretas y contenidas. `Button.borderedProminent` en preparar/revisar, guardar, crear, desbloquear y respaldar según el contexto; secundarios con estilo nativo; instrucciones y accesos auxiliares con `.link`; quitar regla y ayuda con `.borderless`. Forma, hover, presión, foco y deshabilitación siguen a macOS. La preparación exige entrada válida; Copiar/Guardar exigen revisión. Durante un trabajo los controles se deshabilitan y la barra de estado mantiene progreso y Cancelar fuera del contenedor deshabilitado.

### Cards / Containers

`WorkPanel` agrupa tareas y preferencias con `work-panel`, fondo de texto nativo y contorno fino, sin sombra propia. Se reutiliza en Proyecto, Bóveda, Opciones e Informes. Las separaciones internas dependen de la jerarquía real (14 o 16 pt habituales); no se convierte cada texto en una tarjeta.

### Inputs / Fields

`TextField` y `SecureField` con `.roundedBorder`; `TextEditor` acotado, con etiqueta accesible «Texto de entrada» y borde de foco explícito. Los pickers y checkbox son nativos. Reglas exactas y tratamientos se añaden o cambian por acción del usuario e invalidan la salida anterior. Detectar recuerda que los nombres requieren selección manual.

### Navigation

Proyecto, Proteger, Restaurar, Informes, Bóveda y Opciones. SF Symbols monocromos en petróleo, selección del `List.sidebar` y separación de Bóveda/Opciones en un segundo grupo. Toolbar nativa de editor para crear, abrir y bloquear cuando corresponde. Sistema/Claro/Oscuro y ES/EN conservan selección persistente; los datos y tokens no se traducen. Las capturas de contenido no acreditan todos los menús ni un recorrido completo de teclado o VoiceOver.

### Document & Inspector

`ProcessingView` preserva el documento central, inspector derecho y pie fijo de A. El resultado domina tras preparar; Entrada original queda accesible bajo disclosure. Los tratamientos conservan también categoría cuando procede. La inspección muestra cantidades y hallazgos, límites y recibo técnico opcional; las incidencias de restauración conservan texto seleccionable. La vista previa es una composición de filas SwiftUI desplazable, no una tabla editable.

Los tokens de producción usan `[[CATEGORIA_32HEXADECIMALES]]`, con categoría `PER`, `RUT`, `EMAIL`, `ORG`, `DIR`, `TEL`, `VAL` o `TXT`, caracteres hexadecimales mayúsculos y sin guiones. `_SAFE_ID` conserva el identificador de registro. El ejemplo pintado en A no sustituye esta gramática. Cortar visualmente un valor a dos líneas no cambia los bytes; la ayuda de la celda permite leerlo completo.

### Status & Context Help

`StatusMessage` conserva símbolo, texto y fondo sutil de estado. La inspección verde afirma solo ausencia de coincidencias con correo, RUT con separadores y móvil chileno en la salida revisada; amarillo recuerda límites y rojo pide revisar hallazgos. Informes distingue restaurado, sin tokens, token desconocido y fallo PDF por texto y símbolo.

`HelpButton` es un botón con área de 22 × 22 pt, etiqueta accesible y popover nativo anclado; la explicación no depende de hover. Cubre tratamientos, tokens/_SAFE_ID, inspección, revisión, restauración, ubicación de bóveda, recuperación, inactividad, recientes e informes. «Entendido/Got it» cierra el popover y admite la acción de cancelación. La fuente declara accesibilidad; estas capturas no certifican todo el recorrido asistido.

### Vault & Native Sheets

Bóveda muestra estado, nombre y cantidades; ubicación privada bajo disclosure, botones de Finder y respaldo/recuperación con paneles nativos. Las precauciones de respaldo conservan amarillo y ayuda. La clave de recuperación se muestra monoespaciada y el cierre exige confirmar su guardado separado. Alertas de error y autorización del sistema conservan interacción de macOS. El conjunto visual revisado no incluye todos los selectores, hojas, errores o avisos de autorización.

### Brand Footer

Autoría literal «Creado por Sebastián Pastén F.» y enlace «Apoyar en Ko-fi» a https://ko-fi.com/C0C51WQ1T0. Pila alineada a la izquierda, separación 9 pt y `brand-footer`. La sidebar usa variante compacta porque el sello/BAEL está en su cabecera; Acerca de usa el pie completo.

El sidecar `.impeccable/design.json` usa schemaVersion 2. Sus snippets HTML/CSS son traducciones ilustrativas autocontenidas para el panel: no ejecutan SwiftUI/AppKit, no son capturas, recursos de interfaz distribuidos ni prueba funcional. Los estados de navegador solo permiten inspeccionar esas ilustraciones. Las rampas OKLCH se sintetizan para las fichas del panel y no incorporan colores nuevos al producto. Fuentes y evidencia nativas mantienen la autoridad.

## Do's and Don'ts

### Do:

- **Do** conservar petróleo, sello original, San Francisco del sistema, autoría literal y Ko-fi.
- **Do** usar lienzo adaptativo y superficies semánticas nativas para separar contenido, datos y navegación.
- **Do** acompañar rojo, amarillo y verde de texto, símbolo y alcance concreto.
- **Do** mantener documento, inspector derecho y entrega persistente en el procesamiento; conservar el nombre de fuente fuera de la entrada plegada.
- **Do** mantener scroll independiente y tabla horizontal al mínimo, sin reducir la legibilidad de los datos.
- **Do** conservar la gramática exacta de tokens, el alcance de la muestra y la distinción entre contenido protegido y restaurado.

### Don't:

- **Don't** sustituir controles nativos por imitaciones web ni imponerles los radios de contenedores.
- **Don't** presentar seudonimización o un estado verde como certificación de anonimato.
- **Don't** atribuir antigüedad, tradición o procedencia histórica al sello original.
- **Don't** añadir stock art, paneles de vidrio, tarjetas de métricas o animaciones decorativas a esta composición aprobada.
- **Don't** convertir ilustraciones del sidecar o capturas sintéticas en certificación integral de accesibilidad, seguridad o distribución.
