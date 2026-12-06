# Revisión de diseño · Word de IA · 0.4.1

Fecha: 6 de diciembre de 2026. Modalidad: extensión ordinaria de una superficie SwiftUI nativa existente, sin nueva dirección visual.

## Dictamen

**SHIP para los cuatro estados y tamaños observados.** La revisión visual y de texto no detecta defectos bloqueantes en esas capturas. El recorrido principal explica qué compartir con la IA, qué conservar localmente y cómo volver a la misma bóveda. Este dictamen acotado no es una aprobación integral de la aplicación ni de todos sus estados.

El flujo corregido es: Excel original → archivo `.bael` local y Excel protegido → cualquier IA externa que genere Word conservando los tokens completos → abrir la misma bóveda en Bael y elegir la carpeta Word, incluidas sus subcarpetas → revisar y restaurar en una carpeta nueva. La bóveda y sus claves permanecen locales. El modo general no exige manifiesto, perfil docente, RUT, NRC ni periodo. El manifiesto sigue siendo opcional; cuando existe, sus controles de bóveda, integridad e identidad permanecen estrictos y un manifiesto inválido no debe convertirse silenciosamente en modo general. Estos últimos son requisitos del contrato funcional documentado, no una certificación derivada de imágenes.

## Evidencia y procedencia

Se leyeron `PRODUCT.md`, `DESIGN.md`, `.impeccable/surfaces/sources-baelapp-reportbatchview-swift.md`, `docs/AI_WORD_BATCH_FIX.md`, `Sources/BaelApp/ReportBatchView.swift`, `Sources/BaelApp/WorkspaceView.swift` y `Sources/BaelApp/UICapture.swift`. Se aplicó la referencia local de documentación de Impeccable (`/Users/sebastian/.codex/skills/impeccable/reference/document.md`) dentro del límite autorizado: escribir este informe y conservar el sistema global.

Se inspeccionaron visualmente los cuatro PNG existentes de `docs/evidence/ai-word-0.4.1/`. `UICapture` describe capturas del contenido real de ventana mediante AppKit, con datos sintéticos y estados de lote/resumen preparados directamente en el modelo. No son maquetas web ni demuestran por sí solas ejecución del motor de restauración. Esta revisión no volvió a ejecutar la captura, no compiló la aplicación y no abrió documentos privados.

| Captura | Estado observado | Dimensión física | Dimensión lógica observada |
| --- | --- | --- | --- |
| [reports-es-light.png](evidence/ai-word-0.4.1/reports-es-light.png) | Español, claro, lote general de tres Word cargado | 2560 × 1700 px | 1280 × 850 pt, escala 2× |
| [reports-summary-es-light.png](evidence/ai-word-0.4.1/reports-summary-es-light.png) | Español, claro, resumen mixto sintético | 2560 × 1700 px | 1280 × 850 pt, escala 2× |
| [reports-loaded-en-minimum-dark.png](evidence/ai-word-0.4.1/reports-loaded-en-minimum-dark.png) | Inglés, oscuro, lote general cargado | 1880 × 1384 px | 940 × 692 pt, escala 2× |
| [reports-en-minimum-dark.png](evidence/ai-word-0.4.1/reports-en-minimum-dark.png) | Inglés, oscuro, sin carpeta seleccionada | 1880 × 1384 px | 940 × 692 pt, escala 2× |

El código solicita un tamaño mínimo de 940 × 640 pt, pero las dos imágenes inglesas registran un mínimo efectivo observado de 940 × 692 pt. Sus nombres no prueban una captura exacta a 940 × 640 pt. Las imágenes cubren contenido de ventana; no certifican barra de título, menús, selectores de carpetas o Finder.

Huellas SHA-256 de la evidencia inspeccionada:

```text
reports-es-light.png
30d47bf3f08ffaa10abaa5957a741c6a210b6464a1827bf5336ae0734947a926
reports-summary-es-light.png
4f618ccce07a5138b60a049ac70e89293762bc81f6c11436accbc942c2ce2e09
reports-loaded-en-minimum-dark.png
9cbefaf06b3daff6fdcafcb19fd8c8fd68ec64fdaa31798bcc083a0a71d5d6e5
reports-en-minimum-dark.png
6f2eea9bf9ed6d8a8051b8218394ebefdeb7fa29cb4fbd0b5b839143e90c2e3d
```

## Comparación con el sistema ordinario

| Sistema heredado | Extensión observada | Evaluación |
| --- | --- | --- |
| `NavigationSplitView`, sidebar nativa, superficies semánticas, acento petróleo y SF Symbols monocromos | Informes usa la misma navegación, selección y familia visual en claro y oscuro | Continuidad del sistema; no se introduce una identidad paralela |
| Tipografía del sistema, título de trabajo de 26 pt, contenido alineado y margen de trabajo de 24 pt | Título, proyecto abierto, explicación y pasos preceden a la selección de carpeta | Jerarquía comprensible y coherente con Proteger/Restaurar |
| Botones y controles SwiftUI nativos; acción principal prominente y estados deshabilitados | Carpeta como entrada; PDF opcional, confirmación de datos restaurados y restauración en carpeta nueva dentro de un `GroupBox` | La condición previa a la entrega se entiende mediante texto y estado del control |
| Columna de trabajo desplazable y barra de estado fuera del scroll | Instrucciones y resumen comparten un `ScrollView`; el estado local permanece al pie | La extensión conserva el comportamiento nativo en una ventana reducida |
| Marca y autoría al pie de la sidebar | Sello, BAEL, autoría literal y Ko-fi continúan presentes | Identidad conservada sin aumentar la decoración |

La revisión se basó en SwiftUI/AppKit, código y capturas nativas; no se aplicó un detector web ni se inventaron tokens CSS, radios o valores de contraste a partir de los PNG.

## Lectura de los cuatro estados

En el lote español claro, el proyecto abierto, los tres pasos y la acción de carpeta son legibles. El recuento de tres informes y la frase «Sin manifiesto» hacen explícito el modo general. El aviso separa la coincidencia exacta de la revisión humana de atribución; la opción PDF explica posibles diferencias de composición. El consentimiento pendiente y el botón deshabilitado expresan la condición para continuar.

El resumen español distingue un Word restaurado, un PDF, una incidencia sin correspondencia y un Word sin tokens no exportado. Muestra el acceso a la carpeta de resultados y el primer documento completado. La fila con incidencia comienza en el borde inferior; su detalle y las filas restantes continúan en el scroll nativo. No se afirma que todos los resultados quepan o hayan sido inspeccionados visualmente completos en ese primer viewport. `ReportBatchView` declara la lista completa mediante `ForEach` dentro del mismo `ScrollView`.

En el lote inglés oscuro, el texto se adapta al ancho observado sin superposición ni recorte bloqueante. La explicación de la bóveda, la ausencia de manifiesto, PDF y consentimiento se mantienen legibles. El proyecto y el nombre de carpeta siguen en español porque son datos sintéticos del usuario, no etiquetas de interfaz pendientes de traducción; la autoría literal también se conserva por el contrato de marca.

En el estado inglés oscuro sin selección, permanecen el proyecto, el recorrido y la acción para elegir carpeta; el panel del lote no aparece hasta tener entrada. La nota sobre originales y tokens desconocidos anticipa el alcance. Las capturas muestran estados estáticos; no constituyen un recorrido manual completo de las acciones.

## Deriva documental preexistente

`DESIGN.md` y `.impeccable/design.json` siguen describiendo la extracción preliminar 0.1.0. Su navegación y el ejemplo del sidecar incluyen Proyecto, Proteger, Restaurar y Bóveda, mientras la implementación y las capturas actuales también tienen Informes y Opciones. Sus seis capturas históricas tampoco abarcan esta extensión. Se registra esta diferencia sin modificar los archivos globales ni reinterpretar el mínimo configurado histórico como medición de las nuevas capturas.

Las huellas previas y posteriores de ambos archivos coinciden; se conservan byte a byte:

| Archivo | SHA-256 antes y después |
| --- | --- |
| `DESIGN.md` | `4834f5044b79d1402fc85188bec43dac5be7e25d2b4f1a77145b1f6796a65220` |
| `.impeccable/design.json` | `941744de084a9a264e22034fc4419ad5c189b8c15e313e010e04b13c8220b19c` |

## Límites del cierre

El dictamen SHIP se limita a jerarquía, continuidad visual, comprensión del texto y composición en los cuatro estados observados. No certifica procesamiento o sustitución exacta de tokens, controles de manifiesto, seguridad, privacidad integral, cancelación, rendimiento, accesibilidad, contraste medido, teclado, VoiceOver ni fidelidad de composición con Microsoft Office. El resumen sintético no demuestra restauración real y la interfaz no puede verificar que la IA atribuya correctamente cada conclusión. Las pruebas funcionales y sus resultados deben consultarse por separado; este informe no los sustituye.
