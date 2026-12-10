# Revisión de diseño · Inspección 0.5.0

Fecha: 2026-12-10. Extensión ordinaria de la interfaz nativa macOS de Bael.

## Veredicto y alcance

**SHIP**, limitado a los cuatro estados nativos enumerados abajo. La revisión de cierre no encontró problemas materiales en esos estados; la comprobación documental y visual concuerda con ese alcance. Se conserva como observación no bloqueante la pluralización singular «1 coincidencias» / «1 matches».

El incremento mantiene superficies semánticas de macOS, tipografía del sistema, acento petróleo adaptativo, SF Symbols y pie BAEL con la autoría «Creado por Sebastián Pastén F.» y Ko-fi. No introduce una composición de referencia, un nuevo mundo visual ni un detector HTML. Los snippets web preexistentes del sidecar son ilustraciones del panel, no evidencia de esta interfaz SwiftUI.

La revisión cubre jerarquía, legibilidad visible, continuidad de marca, secuencia de revisión/entrega y límites expresados en los cuatro estados capturados. No constituye una auditoría integral de accesibilidad, teclado, VoiceOver, contraste medido, seguridad, rendimiento, distribución ni cobertura del detector. Este pase documental no compiló ni ejecutó la app y no examinó documentos privados.

## Evidencia nativa observada

Las cuatro imágenes se abrieron e inspeccionaron directamente. Son capturas del contenido de una ventana Debug real mediante `InspectionCapture`, con datos sintéticos de Bruma Comercial y el flujo de protección/inspección de producción. No son imágenes generadas ni composiciones web. El capturador desplaza deliberadamente el scroll exterior hasta la salida; no representan el primer viewport sin desplazamiento ni acreditan barra de título, menús, Dock o Finder.

| Captura | Idioma / apariencia | Dimensión observada | Estado visible |
| --- | --- | --- | --- |
| [text-findings-es-light.png](evidence/inspection-0.5/text-findings-es-light.png) | ES / claro | 2560 × 1700 px; 1280 × 850 pt a 2× | Texto con 1 referencia tokenizada, 2 posibles identificadores visibles y desglose RUT/correo de 1 coincidencia cada uno. Inspector después de la vista previa; revisión desmarcada y entrega deshabilitada. |
| [text-clear-en-dark.png](evidence/inspection-0.5/text-clear-en-dark.png) | EN / oscuro | 1880 × 1384 px; 940 × 692 pt a 2× | Texto con 3 referencias tokenizadas, mensaje de cero coincidencias, advertencia de alcance y revisión desmarcada; copiar/guardar deshabilitados. |
| [excel-inspection-es-light.png](evidence/inspection-0.5/excel-inspection-es-light.png) | ES / claro | 2560 × 1700 px; 1280 × 850 pt a 2× | Muestra de Excel y salida con ID generado, 2 registros, 4 valores con token y 1 valor retirado; detalle por columna cerrado; alcance de hoja nueva, cero coincidencias y revisión desmarcada. |
| [receipt-en-dark.png](evidence/inspection-0.5/receipt-en-dark.png) | EN / oscuro | 1880 × 1384 px; 940 × 692 pt a 2× | Excel con revisión marcada, resultado guardado y verificado y acción «Save technical report…»; explicación del contenido y carácter sin firma del registro. |

Las dos capturas EN se solicitaron en el capturador a 940 × 640 pt, pero la evidencia entregada mide **940 × 692 pt**. El veredicto corresponde a esa medida real; no acredita el incremento a 940 × 640 pt exactos. Los estados ES corresponden a 1280 × 850 pt. El scroll conserva el espacio de trabajo nativo y permite leer la inspección y las acciones inferiores sin exigir que todo quepa en el primer viewport.

La jerarquía observada es consistente: vista previa → título del inspector → cantidades → hallazgos o mensaje de cero coincidencias → límites → revisión manual y entrega. Las limitaciones se leen sin abrir un disclosure. Las cuatro capturas conservan sidebar, pie de marca y barra inferior; los estados pequeños recortan intencionalmente la entrada superior al llegar a la salida. No se observaron solapamientos o recortes materiales del inspector y sus acciones en estos estados.

## Procedencia de los PNG

Se comprobó la presencia de procedencia embebida en los cuatro PNG, mediante metadatos textuales `impeccable:prompt`. El texto identifica la captura nativa Debug 0.5.0 desde `InspectionCapture`, uso de protección/inspección de producción, clientes ficticios de Bruma Comercial, ES/claro o EN/oscuro y desplazamiento hasta la salida; declara ausencia de imagen generativa y datos reales de usuario. La procedencia acompaña a cada raster y no depende solo de su nombre o de este documento.

La implementación de referencia está en [InspectionCapture.swift](../Sources/BaelApp/InspectionCapture.swift). El estado de recibo se prepara con el servicio real `exportProtected` sobre un XLSX sintético y se asigna al modelo antes de capturar. La imagen demuestra la presentación de ese estado; por sí sola no demuestra la interacción con un selector de guardado ni toda la cadena de exportación.

## Comportamiento contrastado con la implementación

[ProtectionInspectionView.swift](../Sources/BaelApp/ProtectionInspectionView.swift) se integra en [WorkspaceView.swift](../Sources/BaelApp/WorkspaceView.swift) únicamente en Proteger cuando existe `protectedExport`, después de la vista previa de texto o Excel y antes de la revisión manual. La vista previa sigue siendo una muestra; el contrato del incremento describe la inspección de todos los valores exportables, incluidos encabezados conservados. La apariencia de cuatro muestras no demuestra por sí sola esa completitud.

El inspector presenta coincidencias de patrones de correo, RUT con separadores y móvil chileno. La copia visible no valida identidades ni clasifica nombres, datos sensibles o identificadores indirectos, y advierte que cero coincidencias no garantiza anonimato. No presenta puntuaciones de riesgo, garantía de anonimización ni certificación legal.

En Excel, las cantidades distinguen registros, valores con token y retirados; el texto explica que se crea una hoja nueva de valores sin trasladar comentarios, objetos, propiedades personales u otras hojas. `DisclosureGroup` ofrece tratamientos por número de columna, categoría y cantidad de valores no vacíos. **El detalle expandido no está capturado**: su existencia y contenido se comprobaron solo en el código. Tampoco se atribuye a las capturas una auditoría completa de metadatos originales.

En [AppModel.swift](../Sources/BaelApp/AppModel.swift), `canDeliver` exige revisión y resultado protegido preparado. `invalidate()` retira salida, inspección, revisión y recibo; un nuevo procesamiento vuelve a desmarcar la revisión. Son controles comprobados por lectura de implementación, sin afirmar una nueva prueba interactiva exhaustiva de cada cambio de entrada, regla, hoja o proyecto.

El informe JSON es opcional y su acción aparece cuando existe `treatmentReceipt`: tras guardado verificado o entrega de texto al portapapeles. El estado de archivo verificado está capturado; la variante `clipboardUTF8`, los selectores de guardado, cancelaciones, errores e invalidaciones se contrastaron en código y documentación, no en estas imágenes. El portapapeles describe bytes UTF-8 entregados y no verifica un archivo ni el pegado posterior en otra app.

La copia visible del recibo enumera fecha, versión, cantidades y hash; excluye originales, claves, nombres de columnas y rutas y lo describe como registro técnico sin firma. Los detalles del contrato JSON y sus límites siguen en [INSPECTION.md](INSPECTION.md) y [EXPORT_INSPECTION.md](EXPORT_INSPECTION.md). El veredicto visual no transforma ese registro en prueba de inalterabilidad, anonimato, autorización institucional o cumplimiento legal.

## Deriva preexistente preservada

`DESIGN.md` y `.impeccable/design.json` conservan el sistema extraído de la implementación 0.1.0 preliminar y la evidencia anterior. La descripción global de navegación menciona Proyecto/Proteger/Restaurar/Bóveda, mientras estas capturas incluyen también Informes y Opciones. El sidecar continúa declarando implementación 0.1.0 y sus listas de evidencia no incluyen el incremento de inspección 0.5.0. La documentación global de Preview & Review tampoco registra este inspector y su recibo posterior a la entrega.

Esa deriva de cobertura y versión es anterior a este pase y queda registrada sin normalizarla. Los valores de ventana predeterminada y mínima de los archivos globales son configuración; no sustituyen la medida real de los PNG actuales. El contrato local del incremento permanece en [.impeccable/surfaces/sources-baelapp-protectioninspectionview-swift.md](../.impeccable/surfaces/sources-baelapp-protectioninspectionview-swift.md), sin promover decisiones locales a reglas globales.

## Comprobación de preservación

El único archivo escrito por este pase es `docs/INSPECTION_DESIGN_REVIEW.md`. Los archivos globales permanecieron byte por byte iguales; sus SHA-256 antes y después coinciden:

| Archivo | SHA-256 antes = después |
| --- | --- |
| `DESIGN.md` | `4834f5044b79d1402fc85188bec43dac5be7e25d2b4f1a77145b1f6796a65220` |
| `.impeccable/design.json` | `941744de084a9a264e22034fc4419ad5c189b8c15e313e010e04b13c8220b19c` |

Referencias leídas: `PRODUCT.md`, `DESIGN.md`, `docs/EXPORT_INSPECTION.md`, `docs/INSPECTION.md`, contrato local de superficie, inspector y su integración nativa, y la guía Impeccable `reference/document.md`. El encargo acota la escritura a este informe: no se regenera el sistema global ni el sidecar.
