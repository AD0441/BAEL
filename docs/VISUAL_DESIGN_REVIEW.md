# Revisión visual · Diseño A · 0.6.0

Fecha de la sesión: 2026-12-10 (America/Santiago). Versión de entrega: 0.6.0/build 7. Este documento registra la autoridad, evidencia y cierre visual del diseño A. La documentación se actualizó después de la última corrección; no se ejecutaron nuevos builds o pruebas en esta actualización.

## 1. Autoridad y alcance

El usuario eligió [.impeccable/mocks/bael-visual-proposals/A-inspector.png](../.impeccable/mocks/bael-visual-proposals/A-inspector.png) y pidió mantener su composición añadiendo incidencias rojas, precauciones amarillas, comprobaciones verdes e iconos «?» explicativos. El contrato y la selección constan en la [superficie autorizada](../.impeccable/surfaces/sources-baelapp-workspaceview-swift-modern.md). La decisión preserva sello original, petróleo, tipografía del sistema, controles nativos, ES/EN, autoría y Ko-fi. No establece otra marca.

La revisión de cierre fue realizada en el chat por el agente independiente `/root/bael_a_finish_review`. Su revisión completa, posterior a la recaptura válida de Opciones, comparó topología, materiales, tipografía, colores/ayudas e identidad. Encontró una sola corrección pendiente: el nombre de fuente desaparecía al plegar la entrada. El cierre posterior se limita a comprobar esa corrección en tres recapturas de Excel y no constituye un nuevo aprobado global de toda la app.

Fuentes visuales extraídas: `Brand.swift`, `InterfaceStyle.swift`, `ContextHelp.swift`, `WorkspaceView.swift`, `OptionsView.swift`, `ProtectionInspectionView.swift` y `ReportBatchView.swift`, en `Sources/BaelApp`; dimensiones de ventana en `BaelApp.swift`; sello en `Sources/BaelCore/MarkGeometry.swift` y `script/make_brand.swift`; gramática de tokens en `TokenEngine.swift`. Los tokens observados se encuentran en [DESIGN.md](../DESIGN.md), con sidecar schemaVersion 2 en [.impeccable/design.json](../.impeccable/design.json).

## 2. Evidencia nativa y procedencia

Se inspeccionaron A y las 14 PNG finales de `docs/evidence/design-a-0.6`. Todos los contenidos de ejemplo son sintéticos. La resolución raster es 2×: los 2560 × 1700 px habituales corresponden a 1280 × 850 pt, y 1880 × 1384 px al mínimo obtenido de 940 × 692 pt. El mínimo declarado en SwiftUI es 940 × 640 pt; no se afirma haber capturado ese alto. La ayuda es una vista aislada de 330 × 205 pt.

| Evidencia | Raster | Contenido y alcance |
| --- | --- | --- |
| [project-es-light.png](evidence/design-a-0.6/project-es-light.png) | 2560 × 1700 | Proyecto, paneles, recientes y continuidad de identidad. |
| [input-es-light.png](evidence/design-a-0.6/input-es-light.png) | 2560 × 1700 | Entrada de texto expandida, inspector y preparación en pie fijo. |
| [result-es-light.png](evidence/design-a-0.6/result-es-light.png) | 2560 × 1700 | Texto protegido; correo sintético visible señalado en rojo, precaución amarilla y revisión pendiente. |
| [excel-es-light.png](evidence/design-a-0.6/excel-es-light.png) | 2560 × 1700 | Recaptura final activa: resultado Excel, inspector, estados y «Fuente: Clientes.xlsx». |
| [excel-es-minimum.png](evidence/design-a-0.6/excel-es-minimum.png) | 1880 × 1384 | Recaptura final activa al mínimo; fuente visible, inspector derecho y entrega persistente. La tabla requiere scroll horizontal. |
| [excel-en-dark.png](evidence/design-a-0.6/excel-en-dark.png) | 2560 × 1700 | Recaptura final activa EN/oscuro; «Source: Clientes.xlsx», tabla, tratamientos y estados. |
| [restore-en-dark.png](evidence/design-a-0.6/restore-en-dark.png) | 1880 × 1384 | Restauración, categorías y advertencia sobre datos sensibles. |
| [vault-en-dark.png](evidence/design-a-0.6/vault-en-dark.png) | 1880 × 1384 | Bóveda, respaldo, ayuda y precaución. |
| [reports-en-dark.png](evidence/design-a-0.6/reports-en-dark.png) | 1880 × 1384 | Lote cargado, aviso PDF y consentimiento fijo. |
| [reports-summary-es-light.png](evidence/design-a-0.6/reports-summary-es-light.png) | 2560 × 1700 | Resumen con éxito, token desconocido y fallo PDF; fixture tipado de presentación. |
| [options-es-light.png](evidence/design-a-0.6/options-es-light.png) | 2560 × 1700 | Recaptura con chrome nativo y «Español» seleccionado visible. |
| [security-en-dark.png](evidence/design-a-0.6/security-en-dark.png) | 1880 × 1384 | Categoría Seguridad y ayuda de inactividad. |
| [retention-en-dark.png](evidence/design-a-0.6/retention-en-dark.png) | 1880 × 1384 | Categoría Conservación y alcance de los recientes. |
| [help-tokens-en.png](evidence/design-a-0.6/help-tokens-en.png) | 660 × 410 | Ayuda de tokens/_SAFE_ID; contenido legible y cierre. No acredita por sí sola el anclaje del popover en la ventana. |

Los `.state.json` son parte de la procedencia, no adornos de las capturas. Las tres recapturas finales de Excel declaran `appActive: true` y `windowKey: true`. Las otras diez capturas de contenido/ayuda declaran ambos valores `false`: muestran apariencia de ventana inactiva y no se usan para afirmar estados activos o comportamiento del foco. La captura de Opciones registra su propio método: `screencapture` dirigido únicamente a la ventana de Bael de depuración, con chrome, idioma `es` y valor «Español» visible. Su metadato explica que la ventana se preparó activa y la captura fue asíncrona; no se convierte esto en una comprobación de actividad al instante del raster.

La captura inicial de Opciones obtenida como bitmap omitía el texto seleccionado «Español» y fue reemplazada por esa captura dirigida de macOS. Las primeras tandas también mezclaban ventanas desactivadas; el estado final se informa por archivo, sin presentar las 14 imágenes como una sesión activa uniforme. El resumen de lote es un fixture tipado para representar estados visuales; no es prueba de que el motor produjera ese lote. Las pruebas del motor tienen evidencia independiente en [VALIDATION.md](VALIDATION.md).

## 3. Resultado de la comparación completa

La revisión completa atribuida a `/root/bael_a_finish_review` informó coincidencia de los siguientes aspectos y una única corrección pendiente, registrada en la siguiente sección:

- **Topología y jerarquía:** sidebar, documento/tabla central, inspector derecho, entrada plegable y franja de revisión/entrega conservan A. Al mínimo, inspector y entrega siguen presentes; la tabla mantiene desplazamiento horizontal y el inspector scroll vertical propio.
- **Material y forma:** lienzo claro/carbón, superficies nativas y bordes finos; paneles de 12 pt y editores/tablas de 8 pt. No se añadieron sombras o animaciones decorativas.
- **Tipografía y controles:** San Francisco, títulos de 25 pt, datos de 12 pt y controles nativos. Los selectores de categoría mantienen las reglas existentes de restauración y tratamiento. La adaptación a SwiftUI conserva el carácter de macOS.
- **Color y ayuda:** rojo para incidencia, amarillo para precaución, verde para comprobación concreta, siempre con texto/símbolo; ayudas «?» junto a decisiones. Se ve tanto la incidencia roja del texto como el verde limitado y la precaución del Excel. Cero coincidencias no se presenta como anonimato.
- **Identidad:** sello original, acento petróleo, autoría literal y Ko-fi continúan. Opciones conserva categorías y selector ES/EN; la recaptura válida permite leer «Español».

Adaptaciones nativas aceptadas: chrome real de macOS en lugar de los controles de ventana pintados del mockup; métricas lógicas y controles del sistema; tokenización real con dobles corchetes, prefijos mayúsculos y 32 hexadecimales sin guiones; categorías conservadas por semántica existente; desplazamiento de tabla/inspector al mínimo. El contenido dibujado de A no reemplaza la gramática de producción. La vista previa puede truncar un token a dos líneas y conserva el valor completo para selección/ayuda; no significa modificación de los datos exportados.

## 4. Corrección final y disposición

| Hallazgo de la revisión | Corrección y evidencia | Cierre atribuido |
| --- | --- | --- |
| fix 1: nombre de archivo ausente al plegar Entrada original | `ProcessingView` muestra «Fuente/Source: Clientes.xlsx» en la cabecera de apertura, fuera del disclosure. Visible en las tres recapturas finales de Excel, incluida 940 × 692 pt. | **Resolved**; sin regresión visual observada en esas recapturas. |

El handoff final de `/root/bael_a_finish_review` informó **remainingClear** y disposición **SHIP**, acotadas a su única corrección puntuada. La revisión completa anterior había encontrado solo ese hallazgo; no quedaron otras correcciones abiertas de esa revisión. Este documento no convierte ese cierre puntual en un veredicto amplio de toda la aplicación.

El registro [validation.json](evidence/design-a-0.6/validation.json) informa Debug y Release con 76 pruebas/20 suites, E2E del generador real sobre datos sintéticos, tres pruebas Python del perfil, tres del instalador y 492 mensajes ES/EN. También registra Release 0.6.0/build 7, firma estricta y ZIP reextraído verificados. [install.json](evidence/design-a-0.6/install.json) registra la instalación en `/Applications/Bael.app` y firmas verificadas del paquete y respaldos 0.5/0.6. Son hechos de sus respectivos registros, no comprobaciones repetidas ni criterios visuales puntuados en este documento.

## 5. Herramientas y límites

El [spec de construcción](../.impeccable/build/spec.json) contiene 36 regiones y 0 plates: todas corresponden a UI semántica nativa; no hay raster falso distribuido como control. El tooling no dispone de detector SwiftUI/macOS y su metadato rechaza la plataforma macOS para el recorrido web. La fase automática quedó detenida en el gate de plan/aprobación de assets aun con cero assets; no se fabricó recibo ni se forzó la puerta. No se afirma que las fases web automáticas pasaran. El equivalente de verificación utiliza fuentes SwiftUI y capturas NSWindow, según [NATIVE_EQUIVALENTS.md](../.impeccable/build/NATIVE_EQUIVALENTS.md). La aprobación explícita de A ya autorizaba implementarla y actualizar los valores observados del sistema.

Los snippets HTML/CSS del sidecar y sus rampas son ilustraciones para el panel, no recursos de interfaz, capturas de la app ni comprobaciones funcionales. La extracción conserva la historia de 0.1.0 sin promover sus tamaños obsoletos a normas actuales.

El alcance visual cubre las imágenes y fuentes citadas, la revisión completa atribuida y el cierre puntual de fix 1. No constituye una auditoría integral de seguridad, accesibilidad, VoiceOver, foco/teclado, contraste medido o rendimiento; tampoco valida todas las ventanas, errores, autorizaciones o casos de datos. La firma ad hoc y la instalación local no equivalen a notarización ni certificación de distribución pública. El estado técnico y sus límites continúan en [STATUS.md](STATUS.md) y [VALIDATION.md](VALIDATION.md).
