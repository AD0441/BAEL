# Bael 0.4.0 · revisión de diseño de informes por lotes

Extensión ordinaria del espacio de trabajo nativo de macOS. Este pase documental sigue `impeccable/reference/document.md` y el contrato de documentador de `reference/degraded/documenter.md`; registra la implementación y la evidencia recibida sin redefinir el sistema visual.

## Veredicto y alcance

**Disposición atribuida al revisor fresco: ship, limitada a la lista de correcciones revisada.** Según el handoff, el hallazgo inicial fue la incoherencia de los fixtures sintéticos: un manifiesto de un informe frente a dos resultados y un estado de lote cargado que permanecía en el resumen terminado. Tras recapturar, el mismo revisor consideró ese hallazgo resuelto. Su revisión inicial también encontró continuidad de tipografía nativa, material, acento petróleo, superficies semánticas y navegación.

La inspección documental de las tres imágenes actuales confirma el lote de dos informes, el resumen de dos resultados con estado terminado y el estado vacío inglés con mensaje neutral. Esto respalda el cierre de ese hallazgo en esa muestra; no amplía el veredicto a toda la aplicación ni constituye una segunda auditoría integral. No se ejecutó un detector de navegador.

## Herencia del sistema

- **Paleta:** acento petróleo adaptativo heredado de `Brand.accent`, con fondos y texto semánticos de macOS; no se añaden colores de marca.
- **Tipografía:** sistema macOS, título de trabajo semibold de 26 pt, `.headline` para el recuento, `.title2.bold()` para el resumen y `.caption` para avisos y mensajes por documento.
- **Composición:** `NavigationSplitView` y sidebar nativa compartida; una columna desplazable, margen de 24 pt, separación principal de 20 pt y ancho máximo declarado de 900 pt en `ReportBatchView`.
- **Material y forma:** botones, toggles y `GroupBox` nativos, divisores y agrupación espacial; no se introducen radios, sombras ni animaciones propias.
- **Regla heredada:** «The Native Surface Rule» conserva el acento como marca, sin sustituir fondos, selección, texto o estados semánticos. Sello, autoría literal y Ko-fi permanecen en el pie compartido.

La superficie identifica el proyecto, explica el manifiesto requerido y el recorrido previo, y ofrece elegir carpeta antes de mostrar opciones y consentimiento. La restauración se presenta como acción destacada condicionada al consentimiento. El resumen separa recuentos, acceso a la carpeta de resultados e incidencias por archivo mediante texto y símbolos. El código conserva la barra de estado compartida y sitúa Cancelar fuera de la vista de trabajo deshabilitada durante el procesamiento; esto es constatación de fuente, sin prueba manual del recorrido de teclado o cancelación.

## Evidencia inspeccionada

Se leyeron `PRODUCT.md`, `DESIGN.md`, `.impeccable/design.json`, `.impeccable/surfaces/sources-baelapp-reportbatchview-swift.md` y `Sources/BaelApp/ReportBatchView.swift`; se contrastaron las secciones asociadas de `AppModel.swift` y `WorkspaceView.swift`. Se consultó además el cierre previo `docs/PROJECT_LOCATIONS_DESIGN_REVIEW.md` para distinguir el drift heredado.

| Captura sintética | Observación directa |
| --- | --- |
| [Lote ES/claro](evidence/batch-0.4/reports-es-light.png) | Proyecto ficticio, manifiesto de dos informes, opción PDF marcada, consentimiento sin marcar y acción de restaurar deshabilitada. La barra indica lote cargado. |
| [Resumen ES/claro](evidence/batch-0.4/reports-summary-es-light.png) | Un Word restaurado, un PDF, un documento sin correspondencia y cero errores; aparecen dos filas y el token desconocido sintético. La barra indica lote terminado. El encuadre desplazado muestra el resumen. |
| [Vacío EN/oscuro mínimo](evidence/batch-0.4/reports-en-minimum-dark.png) | Explicación y acción de elegir carpeta en inglés, sin opciones de lote ni resultados; mensaje neutral de procesamiento local. El nombre del proyecto ficticio permanece en español como dato. |

Son capturas del contenido de la ventana con datos sintéticos. Las dos claras y la oscura aportada como mínima muestran estados diferentes; no prueban todas las combinaciones de tamaño, idioma, apariencia o longitud de contenido. El scroll se constata en el código, no mediante un recorrido interactivo en este pase. No se inspeccionaron paneles de archivo, menús ni barra de título.

## Drift previo y preservación

`DESIGN.md` y el sidecar siguen describiendo una extracción 0.1.0 y seis capturas antiguas. La descripción de navegación y su snippet ilustrativo enumeran cuatro destinos, mientras que el workspace actual incluye también Informes y Opciones. No recogen esta superficie, sus estados ni su evidencia; el cierre 0.3 ya había registrado desfases de Opciones, ubicaciones y tamaños de Settings. Se conserva esta diferencia documental sin convertirla en una nueva regla visual ni repararla sin encargo. Los snippets HTML/CSS del sidecar siguen siendo ilustraciones para el panel, no evidencia de controles SwiftUI.

El cierre previo 0.3 describe DOCX/PDF por lotes como propuesta no implementada; esa frase corresponde a su alcance histórico. `PRODUCT.md` y las fuentes actuales ya incorporan la extensión 0.4. Este pase no reescribe aquel cierre.

`DESIGN.md` y `.impeccable/design.json` se conservan byte a byte. No se modifican fuentes, tokens, recursos de marca ni otras guías. Único archivo escrito por este encargo: `docs/BATCH_DESIGN_REVIEW.md`.

## Límites de la revisión

Este documentador no ejecutó la app, builds, pruebas funcionales ni procesamiento de archivos. No acredita backend, integridad criptográfica, seguridad, accesibilidad completa, VoiceOver, contraste medido, foco o teclado. Las condiciones de consentimiento, progreso y bloqueo descritas proceden del código muestreado. Los mensajes de comprobación de bóveda, identidad e integridad son parte de la interfaz, sin validación funcional independiente en este pase.

No se inspeccionó un DOCX o PDF generado ni su contenido, imágenes, paginación o composición. La advertencia visible sobre diferencias del motor PDF de macOS se mantiene como límite del producto; no se afirma fidelidad de composición con Office. El ship atribuido cubre la corrección de coherencia de fixtures y la muestra visual revisada, sin certificación de distribución ni de todos los estados del flujo.
