# Aceptación visual y controles nativos · Bael 0.7.0

Actualizado el 2026-12-12. El pase visual vigente usa Debug 0.7.0/build 11; el ciclo funcional nativo completado usa Debug 10. Son evidencias distintas con el alcance descrito abajo.

## Corrección y capturas vigentes

El usuario confirmó la ventana vacía el 2026-12-11, con sesión desbloqueada. [Antes](blank-window-before.png) conserva ese defecto histórico; no era una pantalla aprobada ni un fallo atribuible al bloqueo del escritorio.

El aviso usa ahora Label nativo en lugar de HStack con tamaño fijo. Las columnas del split y la zona de trabajo aceptan altura mínima cero dentro de la ventana mínima declarada (940×640 pt de layout; 940×692 pt con chrome). Esto impide que el split conserve una altura de 878,5 pt y desplace título/entrega fuera del área. El documento y el inspector desplazan contenido; revisión y guardado quedan visibles.

Las trece capturas vigentes son de un único Debug 0.7.0/build 11, identificado por SHA-256 `dfdd65eec1cf5e4fadc6933169696fa0f8464d8641001163b76c1f714229fd69` en [capture-run.json](capture-run.json). Los sidecars incluyen captureID, tamaño/estado y geometría nativa. WindowServer obtuvo doce PNG mientras la app mantenía cada estado, confirmado mediante un recibo local por captureID. La ayuda usa el bitmap AppKit del contenido del mismo pase (660×470 px, escala 2×); evita capturar la animación de apertura miniaturizada del popover. La espera fija anterior podía adelantar la navegación y producir capturas mal rotuladas; esas imágenes se descartaron de la aceptación y fueron sustituidas. La imagen histórica de ventana vacía no se cuenta entre las trece vigentes.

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
| Guarda de clave compartida v1 ES/claro | [legacy-key-guard-es-light.png](legacy-key-guard-es-light.png) |
| Restauración con historial no guardado EN/oscuro al mínimo | [history-warning-en-minimum-dark.png](history-warning-en-minimum-dark.png) |

La revisión fresca devuelve `disposition: ship` acotado a R1 (contenido restablecido), R2 (controles/avisos y ayuda completos) y R3 (explicación fiel del defecto), con aprobación visual adicional de los dos últimos estados. La guarda v1 muestra deshabilitada la inclusión de la bóveda y su clave compartida en la eliminación, con avisos legibles sobre el formato anterior y el efecto sobre todas las bóvedas/copias que usan la misma clave. La restauración con historial no guardado mantiene ambas cautelas, la revisión y «Save result…» completos al mínimo oscuro; guardar permanece deshabilitado hasta marcar la revisión. No se observaron nuevas regresiones visuales dentro de ese alcance. Registro bilingüe en [CLOSURE_DESIGN_REVIEW](../../../CLOSURE_DESIGN_REVIEW.md).

La autoría literal «Creado por Sebastián Pastén F.», [Ko-fi](https://ko-fi.com/C0C51WQ1T0), el sello y SF Symbols se conservan con la composición A, ES/EN y Claro/Oscuro/Sistema. `DESIGN.md` y `.impeccable/design.json` permanecen intactos.

[Control local de textos visibles](visible-controls.json): pasan cuatro estados críticos (protección ES normal y EN mínimo, restauración EN y lote ES mínimo). [Control negativo](visible-controls-before.json): las cuatro ventanas defectuosas fallan. Vision se ejecuta localmente sobre datos sintéticos; el script no almacena el texto OCR. Este control acotado detecta controles ausentes, no interacción ni accesibilidad integral; no se presenta como un control OCR de las trece capturas.

Para reproducir: cerrar Bael, construir un bundle Debug firmado con `script/build_and_run.sh --build-only`, ejecutar `python3 script/collect_native_captures.py <bundle.app> <carpeta-de-capturas>` y después `swift script/check_native_captures.swift <carpeta-de-capturas>`. El colector rechaza Release y una app Bael ya abierta; no modifica bundles ni termina sesiones existentes. Requiere permiso de Captura de pantalla. El arnés usa un dominio de preferencias aislado y datos ficticios; no abre documentos ni bóvedas del usuario. `synthetic: true` y `functionalAcceptance: false` en el manifiesto describen ese pase visual.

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
