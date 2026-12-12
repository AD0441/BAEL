# Aceptación visual y controles nativos · Bael 0.7.0

Actualizado el 2026-12-12. Se conservan por separado la base visual anterior de trece capturas y dos suplementos AppKit finales de archivo/clave, ambos de binarios distintos Debug 0.7.0/build 11. El ciclo funcional nativo completado usa Debug 10. Sus procedencias y alcances se describen abajo.

## Corrección y base visual anterior · trece capturas

El usuario confirmó la ventana vacía el 2026-12-11, con sesión desbloqueada. [Antes](blank-window-before.png) conserva ese defecto histórico; no era una pantalla aprobada ni un fallo atribuible al bloqueo del escritorio.

El aviso usa ahora Label nativo en lugar de HStack con tamaño fijo. Las columnas del split y la zona de trabajo aceptan altura mínima cero dentro de la ventana mínima declarada (940×640 pt de layout; 940×692 pt con chrome). Esto impide que el split conserve una altura de 878,5 pt y desplace título/entrega fuera del área. El documento y el inspector desplazan contenido; revisión y guardado quedan visibles.

Las trece capturas de la base anterior son de un único Debug 0.7.0/build 11, identificado por SHA-256 `dfdd65eec1cf5e4fadc6933169696fa0f8464d8641001163b76c1f714229fd69` en [capture-run.json](capture-run.json). Los sidecars incluyen captureID, tamaño/estado y geometría nativa. WindowServer obtuvo doce PNG mientras la app mantenía cada estado, confirmado mediante un recibo local por captureID. La ayuda usa el bitmap AppKit del contenido del mismo pase (660×470 px, escala 2×); evita capturar la animación de apertura miniaturizada del popover. La espera fija anterior podía adelantar la navegación y producir capturas mal rotuladas; esas imágenes se descartaron de la aceptación y fueron sustituidas. La imagen histórica de ventana vacía no se cuenta entre esas trece capturas. Esta base no representa el binario final de los suplementos de archivo/clave.

| Estado | Captura versionada |
| --- | --- |
| Ficha ES/claro | [treatment-es-light.png](treatment-es-light.png) |
| Archivos ES/claro | [files-es-light.png](files-es-light.png) |
| Datos ES/claro | [data-es-light.png](data-es-light.png) |
| Datos EN/oscuro al mínimo | [data-en-minimum-dark.png](data-en-minimum-dark.png) |
| Historial EN/oscuro | [history-en-dark.png](history-en-dark.png) |
| Alcance ES/oscuro al mínimo | [scope-es-minimum-dark.png](scope-es-minimum-dark.png) |
| Protección ES/claro | [context-review-es-light.png](context-review-es-light.png) |
| Protección EN/oscuro al mínimo | [context-review-en-minimum-dark.png](context-review-en-minimum-dark.png) |
| Restauración EN/oscuro | [human-review-en-dark.png](human-review-en-dark.png) |
| Lote ES al mínimo | [batch-human-review-es-minimum.png](batch-human-review-es-minimum.png) |
| Ayuda de gestión ES · AppKit | [management-help-es.png](management-help-es.png) |
| Guarda anterior de clave v1 ES/claro · histórica, sustituida por los suplementos | [legacy-key-guard-es-light.png](legacy-key-guard-es-light.png) |
| Restauración con historial no guardado EN/oscuro al mínimo | [history-warning-en-minimum-dark.png](history-warning-en-minimum-dark.png) |

La revisión de esa base devolvió `disposition: ship` acotado a R1 (contenido restablecido), R2 (controles/avisos y ayuda completos) y R3 (explicación fiel del defecto), además del estado de historial no guardado. La guarda v1 anterior queda como registro histórico y no describe la separación final entre borrar el archivo y revocar la clave. La restauración con historial no guardado mantiene ambas cautelas, la revisión y «Save result…» completos al mínimo oscuro; guardar permanece deshabilitado hasta marcar la revisión. Registro bilingüe en [CLOSURE_DESIGN_REVIEW](../../../CLOSURE_DESIGN_REVIEW.md).

La autoría literal «Creado por Sebastián Pastén F.», [Ko-fi](https://ko-fi.com/C0C51WQ1T0), el sello y SF Symbols se conservan con la composición A, ES/EN y Claro/Oscuro/Sistema. `DESIGN.md` y `.impeccable/design.json` permanecen intactos.

[Control local de textos visibles](visible-controls.json): pasan cuatro estados críticos (protección ES normal y EN mínimo, restauración EN y lote ES mínimo). [Control negativo](visible-controls-before.json): las cuatro ventanas defectuosas fallan. Vision se ejecuta localmente sobre datos sintéticos; el script no almacena el texto OCR. Este control acotado detecta controles ausentes, no interacción ni accesibilidad integral; no se presenta como un control OCR de las trece capturas.

Para reproducir: cerrar Bael, construir un bundle Debug firmado con `script/build_and_run.sh --build-only`, ejecutar `python3 script/collect_native_captures.py <bundle.app> <carpeta-de-capturas>` y después `swift script/check_native_captures.swift <carpeta-de-capturas>`. El colector rechaza Release y una app Bael ya abierta; no modifica bundles ni termina sesiones existentes. Requiere permiso de Captura de pantalla. El arnés usa un dominio de preferencias aislado y datos ficticios; no abre documentos ni bóvedas del usuario. `synthetic: true` y `functionalAcceptance: false` en el manifiesto describen ese pase visual.

## Suplementos finales AppKit · archivo y clave

El revisor de acabado dio `disposition: ship` a estos dos suplementos del código `2035497`, con contenido y avisos legibles y sin nuevas regresiones visuales en ese alcance:

| Estado final ES/claro | Captura y sidecar versionados |
| --- | --- |
| Opciones separadas de archivo/clave | [files-key-choice-es-light.png](files-key-choice-es-light.png) · [estado](files-key-choice-es-light.state.json) |
| Archivo v1 seleccionado; revocación compartida deshabilitada | [legacy-key-choice-es-light.png](legacy-key-choice-es-light.png) · [estado](legacy-key-choice-es-light.state.json) |

Borrar el archivo de bóveda conserva la clave por defecto. La revocación global es una opción aparte, desmarcada por defecto, que afecta a todas las bóvedas/copias que usan esa clave, incluso las no seleccionadas. En v1 el archivo sigue siendo seleccionable para eliminarlo conservando la clave; solo la revocación está deshabilitada. El suplemento v1 muestra «Incluir el archivo de bóveda» marcado y «Revisar eliminación…» disponible. Los avisos mantienen visibles el alcance global de revocar y la posible permanencia de respaldos de clave independiente y documentos externos.

[key-choice-capture-run.json](key-choice-capture-run.json) identifica otro binario Debug 0.7.0/build 11 por SHA-256 `9350aacb241f158df357ac87170176fdf13a28a5ba21a93e5c46ecedce98483e`. Las imágenes son bitmaps de contenido nativo AppKit obtenidos con la sesión de macOS bloqueada; los sidecars declaran `captureMethod: appKitContent` y `appActive: false`. No son capturas WindowServer ni prueban interacción física o chrome. No se incorporan a las trece capturas de `capture-run.json`.

[key-choice-visible-controls.json](key-choice-visible-controls.json) registra cinco estados de procesamiento sin textos esperados ausentes: protección ES/claro y EN/oscuro al mínimo, restauración EN/oscuro, historial no guardado EN/oscuro al mínimo y lote ES al mínimo. No es un control OCR de los dos PNG de archivo/clave ni acredita interacción.

## Ciclo funcional nativo completado · Debug 10

El usuario retomó expresamente el ciclo después de cancelar el primer intento y completó la autorización real con la sesión de macOS desbloqueada. Los tres registros terminan en `step: complete`, `success: true`, con fixtures sintéticos y sin credenciales registradas:

| Registro | Comprobaciones específicas |
| --- | --- |
| [lifecycle-create.json](lifecycle-create.json) | Creación mediante NSSavePanel con permiso de archivo único; protección y commit con ese permiso; exportación guardada e inventariada; bookmark persistido; escritura de un archivo hermano denegada. |
| [lifecycle-reopen.json](lifecycle-reopen.json) | Bookmark reabierto en un proceso nuevo; restauración de AppModel con autorización real del sistema; commit posterior; respaldo portátil verificado e inventariado; recuperación con correspondencias conservadas y autoridad sobre archivos vaciada; eliminación únicamente de archivos y claves sintéticos. |
| [lifecycle-legacy.json](lifecycle-legacy.json) | Permiso nativo de carpeta sin modificar los bytes de la bóveda v1; copia exacta y correspondencias convertidas restaurables; limpieza del fixture, su copia y su clave. |

Este ciclo acredita esas rutas funcionales; no registra cada prompt físico de todas las acciones ni prueba manualmente cada guarda añadida después. Las guardas finales y la cobertura de pruebas se registran en [VALIDATION.md](../../../VALIDATION.md). Las capturas preparadas y el OCR no sustituyen esta evidencia. La primera cancelación permanece como antecedente, no como bloqueo funcional vigente.

## Límites y entrega

[Teclado nativo](keyboard.json): Cmd+N abre la ficha, Escape la cierra; Cmd+O abre el selector y Escape lo cancela; Cmd+Shift+L retira la barra de bóveda abierta. Cinco comprobaciones verdaderas sobre UI sintética preparada, sin abrir archivos ni solicitar contraseña. No equivalen a un recorrido completo de foco o VoiceOver ni prueban por sí solas la persistencia de una bóveda real.

El dictamen visual no acredita seguridad integral, accesibilidad integral ni aprobación final de código. El agente principal registra paquete, CI e instalación en [STATUS.md](../../../STATUS.md) y [VALIDATION.md](../../../VALIDATION.md); este registro no acredita esos hitos, una fusión o una etiqueta final. Apple Developer, Developer ID, notarización y comercialización están aplazados.
