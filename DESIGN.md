---
name: Bael
description: Sistema nativo macOS de privacidad reversible; implementación 0.1.0 preliminar.
colors:
  petroleum-light: "rgb(13.7% 29% 37.6%)"
  petroleum-dark: "rgb(51% 71% 77%)"
  brand-tile: "#111B26"
  brand-ivory: "#E8E6D9"
typography:
  display:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "32pt"
    fontWeight: 600
  title:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "26pt"
    fontWeight: 600
  body:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
  table:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "12pt"
  table-header:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "12pt"
    fontWeight: 600
  brand-name:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "14pt"
    fontWeight: 600
    letterSpacing: "1.2pt"
spacing:
  compact: "8pt"
  field-stack: "10pt"
  processing-stack: "16pt"
  footer: "18pt"
  workspace: "24pt"
  sheet: "28pt"
components:
  processing-container:
    padding: "{spacing.workspace}"
  text-input:
    height: "210pt"
  text-input-with-result:
    height: "150pt"
  input-kind:
    width: "170pt"
  sheet-preview:
    height: "160pt"
  sheet-result-preview:
    height: "120pt"
  table-cell:
    typography: "{typography.table}"
    width: "160pt"
    padding: "{spacing.compact}"
  brand-footer:
    padding: "{spacing.footer}"
---

# Design System: Bael

## Overview

**Creative North Star: "Simplicidad con impacto"**

Bael conserva el mundo visual de la familia: superficies semánticas de macOS, tipografía del sistema y un acento petróleo adaptativo. La marca se concentra en SF Symbols monocromos, el sello propio de dos puertas enlazadas y el pie de autoría. La densidad favorece leer, seleccionar tratamientos y revisar resultados en una ventana de trabajo.

El lenguaje de componentes es nativo y contenido. La separación se expresa mediante divisores, superficies de edición y agrupación espacial. El sello representa privacidad reversible como geometría original reproducible, sin atribución histórica.

Estado: sistema extraído de la implementación 0.1.0 preliminar el 2026-12-04. Este archivo sustituye el contrato previo por valores observados en `Sources/BaelApp`, `Sources/BaelCore/MarkGeometry.swift` y `script/make_brand.swift`. La autoridad de familia permanece en las referencias de solo lectura registradas en `docs/BRAND.md`; no se establece una nueva dirección visual. El estado funcional y su evidencia se mantienen en `docs/STATUS.md` y `docs/VALIDATION.md`.

La evidencia visual consultada son las seis capturas sintéticas de `docs/evidence/`: `welcome-light.png`, `protect-light.png`, `protect-minimum-dark.png`, `restore-minimum-dark.png`, `excel-protect-light.png` y `excel-restore-minimum-dark.png`. Las tres claras corresponden a contenido de ventana de 1280 × 850 pt; las tres oscuras, al mínimo configurado de 940 × 640 pt. Son capturas del contenido de la ventana; no prueban por sí solas la barra de título, los menús ni Finder/Dock. El veredicto independiente de cierre cubre cuatro correcciones revisadas y estas capturas válidas, sin certificación global. Este documento no ejecuta ni certifica una auditoría integral, recorrido de teclado, VoiceOver, contraste medido, rendimiento o distribución.

**Key Characteristics:**

- Superficies y controles nativos de macOS.
- Acento petróleo adaptativo y SF Symbols monocromos.
- Revisión explícita antes de copiar o guardar.
- Sello original compartido entre interfaz y recursos de marca.

## Colors

El acento petróleo cambia con la apariencia; las superficies mantienen la semántica del sistema. Los valores del frontmatter son normativos; el acento conserva los componentes sRGB exactos de `Brand.swift` en lugar de redondearlos a hexadecimales.

### Primary

- **Petróleo profundo** (`petroleum-light`): acento de `Brand.accent` en Aqua para símbolos de navegación, sello y tint de controles.
- **Petróleo luminoso** (`petroleum-dark`): variante de `Brand.accent` en Dark Aqua; conserva la jerarquía sobre fondos oscuros.

### Neutral

- **Azul profundo de baldosa** (`brand-tile`): recurso del icono generado; no es el fondo de la ventana.
- **Marfil del sello** (`brand-ivory`): tinta del icono y del vector oscuro exportado. El sello de la interfaz utiliza `Brand.accent`.
- **Superficies nativas**: `NSColor.windowBackgroundColor` en el detalle; `controlBackgroundColor` en encabezados de tabla; `textBackgroundColor` en datos, resultados y clave de respaldo; `separatorColor` en bordes de editores y vistas previas. Texto primario, `.secondary`, selección, foco, controles deshabilitados y enlaces pertenecen al sistema. No se congelan sus valores claros/oscuros en hexadecimales.
- **Incidencias**: `.orange` semántico en el grupo desplegable de referencias sin restaurar; se acompaña de cantidad y texto accionable.

**The Native Surface Rule.** El acento de marca no sustituye fondos, selección, texto ni estados semánticos de macOS.

## Typography

**Display Font:** sistema macOS (SwiftUI `.system`).
**Body Font:** sistema macOS y estilos semánticos de SwiftUI.
**Label/Mono Font:** sistema monoespaciado solo en la clave de recuperación; los textos y tokens de las vistas previas usan el cuerpo del sistema.

El frontmatter traduce la familia a la pila CSS de Apple para lectores del formato; el código SwiftUI es la autoridad nativa. No hay una fuente descargada, escala modular propia ni altura de línea fijada.

### Hierarchy

- **Display**: mensaje inicial, semibold; rol `display`.
- **Title**: títulos de Proteger, Restaurar y Bóveda, semibold; rol `title`.
- **Headline**: etiquetas de entrada, filas del recorrido y cabecera del resultado usan `.headline`.
- **Body**: contenido y TextEditor usan `.body` o la tipografía heredada del sistema. El código no fija un tamaño global de 13 pt.
- **Table**: celdas de datos con peso regular y encabezados semibold; roles `table` y `table-header`.
- **Label**: avisos y barra de estado usan `.caption`; títulos de hojas modales usan `.title2.bold()`.
- **Marca**: BAEL usa el rol `brand-name`; autoría a 10 pt y enlace Ko-fi a 11 pt en `BrandFooter`.

## Layout

`NavigationSplitView` divide sidebar y detalle. Sidebar con límites 195–290 pt e ideal 225 pt, `List` con estilo `.sidebar`, divisores y pie fijo debajo. El detalle utiliza una columna de trabajo y una barra de estado inferior fuera del scroll, con márgenes horizontales de 20 pt y verticales de 10 pt. La ventana usa tamaño inicial 1280 × 850 pt y mínimo 940 × 640 pt. Todas las medidas de la app son puntos lógicos; las capturas pueden tener resolución física distinta.

Proteger/Restaurar se construyen en un `ScrollView` exterior, un `VStack` con espaciado `processing-stack` y margen `workspace`. El editor de entrada mide `text-input` antes de disponer de salida y `text-input-with-result` cuando hay resultado. Las reglas están en otro scroll con máximo 104 pt. La salida de texto permite scroll interno entre 70 y 130 pt. Por ello un resultado o su confirmación pueden quedar fuera del primer viewport mínimo y alcanzarse mediante scroll exterior; no se exige comprimir todos los controles en ese viewport.

El selector segmentado Texto/Excel usa `input-kind`; el selector de categoría, 125 pt. En Excel, el selector de hoja admite hasta 380 pt; tratamiento usa 180 pt. La lista de columnas tiene altura entre 110 y 180 pt. La muestra de entrada usa `sheet-preview`; la de salida, `sheet-result-preview`. Las celdas tienen el ancho y margen de `table-cell`, dos líneas como máximo, y scroll horizontal/vertical. La muestra incluye el encabezado y hasta 20 filas de datos y 8 columnas; no representa el libro completo.

Proyecto utiliza ancho máximo 780 pt, margen 40 pt y separación principal 26 pt. Bóveda usa máximo 760 pt y margen 32 pt. Las hojas de creación, recuperación y clave de respaldo usan margen `sheet` y anchos de 450, 480 y 540 pt respectivamente; Ajustes usa 480 pt y margen `workspace`. No existe un inspector lateral implementado ni un breakpoint móvil.

## Elevation & Depth

La app no define sombras propias. La profundidad procede de superficies nativas, divisores y las elevaciones que macOS resuelve para botones, campos, toolbar, hojas y alertas. No se extrae una sombra CSS a partir de una captura. No hay animaciones explícitas, duraciones ni curvas propias en la interfaz actual; las transiciones de controles siguen al sistema.

## Shapes

Controles, radios, foco y selección son nativos; no existe una escala propia de redondeo. Editores y vistas previas utilizan bordes rectangulares con `separatorColor`. La geometría exclusiva es el sello: dos puertas enlazadas y terminales emparejados, definido una sola vez en `MarkGeometry` y compartido por `BaelMark` y el generador de recursos.

En Proyecto el sello tiene marco 82 × 82 pt y trazo 2 pt; en el pie, 30 × 30 pt y trazo 1,3 pt, con extremos y uniones redondos. El recurso vectorial usa coordenadas normalizadas 100 × 100. El generador construye el maestro sobre 1024 × 1024 y ajusta el trazo raster para tamaños pequeños. Estas medidas pertenecen al recurso de marca, no a los controles. La geometría es original; no se atribuye una procedencia histórica.

## Components

### Buttons

Acciones del sistema, concretas y contenidas. `Button` nativo; `.borderedProminent` para crear, desbloquear, preparar/revisar y respaldar según el contexto. Las acciones secundarias mantienen el estilo nativo por defecto. Copiar instrucciones usa `.link`; quitar regla usa `.plain` con símbolo y ayuda. Radios, hover, foco y estados pressed/disabled los resuelve macOS, sin medidas inventadas.

Preparar/Revisar requiere una entrada válida. Copiar y Guardar resultado permanecen deshabilitados hasta marcar la revisión. Procesando deshabilita los controles de trabajo y muestra progreso y Cancelar en la barra inferior; Cancelar permanece fuera del contenedor deshabilitado. Estas son condiciones del código, no prueba de un recorrido manual exhaustivo.

### Inputs / Fields

`TextField` y `SecureField` con `.roundedBorder`, `TextEditor` nativo con borde semántico y altura acotada. El editor declara la etiqueta accesible «Texto de entrada». No se sustituyen los anillos de foco. Los valores de reglas se añaden por acción explícita; Detectar informa que los nombres requieren selección manual. Los cambios de entrada o selección invalidan el resultado previo.

### Navigation

Proyecto, Proteger, Restaurar y Bóveda, con símbolos `folder`, `shield.lefthalf.filled`, `arrow.uturn.backward` y `lock`. Los SF Symbols de la sidebar tienen representación monocroma y `Brand.accent`; la selección la pinta el `List` nativo. Toolbar de editor con crear, abrir y bloqueo cuando procede. Ajustes ofrece Sistema/Claro/Oscuro; la preferencia se aplica a la ventana de trabajo mediante `.preferredColorScheme`. No hay navegación móvil ni un panel Acerca de independiente en esta implementación.

El código registra ⌘N para nuevo proyecto, ⌘O para abrir y ⇧⌘L para bloquear. Las hojas de creación y recuperación usan Escape para cancelar; la creación admite acción por defecto. Son atajos declarados, sin afirmar una validación completa del foco o teclado.

### Preview & Review

`SheetPreview` es un `Grid` acotado, con cabeceras de superficie de control y datos de superficie de texto; no un `Table` editable. `OutputView` separa resultado mediante divisor, muestra «Bóveda guardada» o «Contiene datos restaurados», permite seleccionar texto y reúne incidencias en un `DisclosureGroup`. La confirmación «He revisado el resultado y las incidencias» controla la entrega. Un aviso independiente indica alcance de exportación y riesgo de identificación por contexto.

### Vault & Native Sheets

Estados desbloqueada/bloqueada con texto y símbolo, ubicación privada bajo disclosure, respaldo y recuperación mediante selectores nativos. La clave de recuperación se muestra monoespaciada; el cierre queda bloqueado hasta confirmar que se guardó por separado. El bloqueo retira datos de la vista; la propia app advierte que no garantiza borrado físico de memoria u otras copias. Los errores usan alerta nativa «No se pudo completar» con mensaje accionable. Las seis capturas no cubren estas hojas ni todos los errores.

### Brand Footer

Sello propio y BAEL, autoría literal «Creado por Sebastián Pastén F.» y enlace «Apoyar en Ko-fi» a https://ko-fi.com/C0C51WQ1T0. Pila alineada a la izquierda con separación 9 pt y margen `footer`; está presente al pie de la sidebar y en Ajustes.

El sidecar `.impeccable/design.json` usa schemaVersion 2. Sus snippets HTML/CSS son traducciones ilustrativas para el panel Impeccable: no ejecutan SwiftUI, no reproducen píxel a píxel controles de AppKit y no constituyen evidencia funcional. Las superficies y estados nativos siguen siendo la autoridad. Sus rampas tonales se sintetizan para la ficha del panel y no añaden colores usados por la app.

## Do's and Don'ts

### Do:

- **Do** conservar los colores semánticos de macOS para fondos, datos, texto y divisores.
- **Do** usar Brand.accent y SF Symbols monocromos en la navegación.
- **Do** mantener el editor acotado y el scroll exterior para alcanzar el resultado en ventanas pequeñas.
- **Do** conservar la autoría literal y el enlace Ko-fi en el pie.
- **Do** indicar el alcance de la muestra y distinguir datos protegidos de restaurados.

### Don't:

- **Don't** sustituir controles nativos por imitaciones web ni fijar sus radios o estados del sistema.
- **Don't** atribuir antigüedad, tradición o procedencia histórica al sello original.
- **Don't** presentar seudonimización como anonimización ni datos restaurados como protegidos.
- **Don't** convertir estas capturas en una certificación integral de accesibilidad, seguridad o distribución.
