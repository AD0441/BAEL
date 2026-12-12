# Revisión de diseño del cierre · Bael 0.7.0

Actualizado el 2026-12-12 · capturas Debug 0.7.0/build 11 · [English](CLOSURE_DESIGN_REVIEW.en.md).

La revisión fresca de acabado devuelve **`disposition: ship` acotado a R1/R2/R3 y a los dos estados adicionales de clave compartida e historial no guardado**. El dictamen es visual. El ciclo funcional nativo de Debug 10 ya pasó y se documenta por separado; las capturas no lo sustituyen.

## Alcance y resultado

Bael es una herramienta local, general y offline de seudonimización reversible. Clientes, personal, investigación y docencia son ejemplos de uso; el generador docente sigue siendo una integración externa opcional. La ampliación continúa la composición A aprobada, definida en [DESIGN.md](../DESIGN.md): documento central, inspector derecho y entrega persistente. Conserva la familia, el sello, el icono propio, SF Symbols y los controles nativos, ES/EN, Claro/Oscuro/Sistema, la autoría literal «Creado por Sebastián Pastén F.» y [Ko-fi](https://ko-fi.com/C0C51WQ1T0).

| Hallazgo o estado | Corrección y resultado acotado |
| --- | --- |
| R1 · ventana vacía | El aviso rígido se sustituye por `Label` nativo en `StatusMessage`. El contenido vuelve a mostrarse; el fallo confirmado ocurrió el 2026-12-11 con la sesión desbloqueada. |
| R2 · contenido fuera del área | Las columnas de `NavigationSplitView` y el `Group` de detalle admiten `minHeight: 0`. El pie explícito de entrega mantiene advertencia, revisión y guardado fuera del scroll. Las escenas de trabajo muestran contenido y avisos completos, incluidas las capturadas al mínimo de 940×640 pt de layout (940×692 pt con chrome). La ayuda resulta legible. |
| R3 · alcance de la evidencia | El registro reconoce el defecto real y separa su reparación visual, el ciclo funcional nativo completado y los límites que esas comprobaciones no cubren. |
| Clave compartida de formato v1 | La [captura ES/claro](evidence/closure-0.7/native/legacy-key-guard-es-light.png) muestra deshabilitada la inclusión de bóveda y clave compartida en la eliminación. Ambos avisos son legibles: la copia anterior puede compartir la clave con la bóveda actual y eliminar esa clave impide restaurar todas las bóvedas y copias que la usen, incluso las no seleccionadas. Los respaldos de clave independiente y documentos externos pueden permanecer. |
| Restauración con historial no guardado | La [captura EN/oscuro al mínimo](evidence/closure-0.7/native/history-warning-en-minimum-dark.png) muestra el resultado y la advertencia de que el historial no pudo guardarse y la bóveda sigue intacta. La cautela de revisión humana, la casilla de revisión y «Save result…» permanecen completos; el guardado está deshabilitado mientras la revisión no está marcada. |

Los avisos conservan texto, símbolo y alcance: riesgo de identificación por contexto antes de compartir y revisión humana de datos e informes restaurados. Un estado verde solo confirma la comprobación indicada. Los dos estados nuevos mantienen esa jerarquía y no muestran nuevas regresiones visuales en el alcance revisado. El pie explícito materializa la regla de entrega persistente del sistema; no introduce otra dirección visual. `DESIGN.md` y `.impeccable/design.json` permanecen intactos.

## Procedencia visual

El pase previo inspeccionó once estados: seis de gestión, protección ES/claro y EN/oscuro al mínimo, restauración EN/oscuro, lote ES al mínimo y ayuda. La revisión final añadió la inspección de los dos estados enlazados arriba. Este pase documental leyó PRODUCT, DESIGN, BRIEF, las cabeceras de STATUS/VALIDATION, el registro nativo y los registros funcionales, e inspeccionó esos dos PNG nuevos; no ejecutó la app ni produjo capturas.

Las trece capturas vigentes están en la carpeta versionada de [evidencia nativa](evidence/closure-0.7/native/README.md). [capture-run.json](evidence/closure-0.7/native/capture-run.json) identifica un único Debug 0.7.0/build 11 por SHA-256 `dfdd65eec1cf5e4fadc6933169696fa0f8464d8641001163b76c1f714229fd69`: doce capturas WindowServer y un bitmap AppKit de ayuda de 660×470 px del mismo pase. Son datos y estados sintéticos; `functionalAcceptance: false` describe este pase visual. La captura histórica de la ventana vacía queda fuera de esas trece imágenes.

## Evidencia funcional completada y límites

El usuario retomó expresamente el ciclo nativo y completó la autorización real después de la primera cancelación. En Debug 10, [creación](evidence/closure-0.7/native/lifecycle-create.json) comprueba el permiso de archivo único mediante NSSavePanel, guardado/protección con ese permiso, exportación inventariada, bookmark persistido y escritura de un archivo hermano denegada. [Reapertura](evidence/closure-0.7/native/lifecycle-reopen.json) comprueba el bookmark entre procesos, restauración mediante AppModel con autorización real del sistema, un commit posterior, respaldo verificado e inventariado, recuperación con correspondencias conservadas y autoridad de archivos vaciada, y eliminación de los fixtures y claves sintéticos. [Compatibilidad](evidence/closure-0.7/native/lifecycle-legacy.json) comprueba el permiso nativo de carpeta sin modificar los bytes de la bóveda v1, copia exacta, correspondencias restaurables y limpieza del fixture, su copia y su clave.

Es evidencia funcional específica, distinta de las capturas preparadas. No documenta cada prompt físico de todas las acciones ni convierte las guardas finales en una nueva prueba manual de cada ruta. La cobertura de pruebas y de las guardas se registra en [VALIDATION.md](VALIDATION.md); este pase no las repitió ni aprueba por sí mismo la revisión final de código.

Las cinco comprobaciones de [teclado nativo](evidence/closure-0.7/native/keyboard.json) pasan sobre UI sintética. No acreditan un recorrido completo de foco o VoiceOver. El agente principal registra paquete, CI e instalación en [STATUS.md](STATUS.md) y [VALIDATION.md](VALIDATION.md); este dictamen no acredita esos hitos, una fusión o una etiqueta final. Apple Developer, Developer ID, notarización y comercialización están aplazados. El dictamen no certifica anonimato, seguridad integral, cumplimiento jurídico ni distribución.
