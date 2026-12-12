# Bael · cierre técnico local 0.7.0

0.7.0/build 11 instalada y abierta desde Aplicaciones. Se conservaron y comprobaron los respaldos 0.6.0/build 7 y 0.7.0/build 11. El código final revisado es `2035497fc5693042be4693621f0c2dc612bf72a1`; la integración y etiqueta de entrega se registran en [PR1](https://github.com/AD0441/BAEL/pull/1) y [v0.7.0](https://github.com/AD0441/BAEL/tree/v0.7.0).

## Resultado

Bael es de uso general: clientes, proveedores, personal, investigación y docencia son ejemplos. La restauración de una carpeta Word no requiere RUT, NRC, periodo ni manifiesto. El generador docente es una integración externa opcional.

Los seis frentes están implementados: ficha cifrada y conservación; inventario y eliminación comprobada; revisión antes de compartir y después de restaurar; consulta exacta, extractos, rectificación, bloqueo y supresión por proyecto; historial técnico cifrado y acotado; compatibilidad y recuperación. Conserva diseño A, identidad, Ko-fi, ES/EN y Claro/Oscuro/Sistema. [Guía de gestión](PROJECT_MANAGEMENT.md) · [alcance institucional](INSTITUTIONAL_READINESS.md).

La eliminación del archivo de bóveda conserva su clave por defecto. Revocar la clave compartida es otra elección explícita que afecta a todas las copias dependientes; permanece deshabilitada para formato v1. Las copias convertidas tampoco revocan la clave por defecto. Los respaldos portátiles de clave independiente se tratan por separado.

## Comprobaciones completadas

103 pruebas en 27 suites pasan en Debug y Release, incluido el generador docente real opcional con datos sintéticos. El recorrido general comprueba Excel original → Excel protegido guardado/reabierto → bóveda cifrada reabierta → Word y PDF restaurados, con el original intacto. Catálogos: 678 mensajes ES/EN y placeholders equivalentes. [Evidencia](VALIDATION.md).

La ventana vacía confirmada por el usuario quedó reparada: Label nativo para avisos y columnas que ceden altura. El ciclo nativo sintético pasó con paneles reales, permiso de archivo único, reapertura entre procesos, restauración autorizada por el sistema, respaldo/recuperación, eliminación y copia de compatibilidad antigua. La cancelación inicial fue seguida por reanudación y autorización expresas; no es un bloqueo vigente.

La revisión visual fresca aprobó los estados aportados y los dos suplementos de selección archivo/clave. La revisión interna de código aprobó el commit indicado. Ninguna de ellas constituye auditoría independiente integral. [Dictamen visual](CLOSURE_DESIGN_REVIEW.md) · [revisión de código](CLOSURE_CODE_REVIEW.md).

El [CI de entrega](https://github.com/AD0441/BAEL/actions/runs/48925695017) pasó catálogos/instalador, Debug, Release y paquete; el [registro](evidence/closure-0.7/ci.json) fija el commit comprobado. Los checks de PR1 reflejan la comprobación posterior de su cierre documental.

## Límites y etapa comercial

El recorrido completo de foco/VoiceOver y la ejecución directa en macOS 14 no están acreditados. Se comprobó M1/macOS 27.3. Los suplementos finales de archivo/clave son bitmaps AppKit de contenido, distintos de las capturas WindowServer previas; no prueban interacción física.

Apple Developer, Developer ID, notarización/stapling, validación en otro Mac y condiciones de venta siguen aplazados por decisión del usuario. Bael ayuda a gestionar controles como herramienta; no certifica cumplimiento jurídico, anonimato ni las decisiones de la organización. [Límites](LIMITATIONS.md).

---

## Registro histórico de 0.6.0 y anteriores

2026-12-10 · build 7 · preliminar. Estado vigente en el apartado 0.6.0; las cifras de apartados anteriores son históricas.

## Implementado

Proyecto independiente en BAEL/. Motor texto/XLSX, tokens por proyecto, IDs de registro, campos retirados, restauración selectiva y narrativa, detección acotada, vista previa y confirmación antes de compartir. Bóveda AES-256-GCM, Keychain, reapertura, bloqueo y respaldo con clave independiente. UI SwiftUI, Opciones compartidas con Ajustes, español/inglés, Claro/Oscuro/Sistema, icono/sello propios reproducibles y controles nativos.

Scripts de prueba/build/ejecución, acción Run por proyecto, benchmark CLI y fixture XLSX independiente. Bundle Release arm64 firmado ad hoc con App Sandbox; ZIP reextraído y firma verificada. App abierta en su inicio normal. Repositorio público [AD0441/BAEL](https://github.com/AD0441/BAEL); instalación local en Aplicaciones autorizada por el usuario el 2026-12-05.

## Cobertura comprobada

45 pruebas en 15 suites pasan en Debug y Release. Cinco comprobaciones reales del bundle Debug dentro del sandbox pasan. Nueve capturas de contenido de ventana, controles básicos de teclado e icono resuelto por macOS. Benchmark final de 10.000 registros: 0.99 s totales, correct=true. Evidencia y límites en VALIDATION.md.

## Aceptación y límites

| Criterio | Estado y evidencia |
| --- | --- |
| B-01 | Comprobado en fixture: bytes/hash del original sin cambios al importar y exportar nuevos archivos. |
| B-02 | Tokens opacos, scopes y registro separados, con estabilidad y colisiones comprobadas. Entidad multarchivo automática aplazada. |
| B-03 | Exportación de seis partes nuevas; fixture independiente con hoja oculta y marcadores no presentes en salida. |
| B-04 | Reordenamiento, columnas nuevas/ordenadas e IDs/token incompatibles comprobados. Subconjunto soportado y límites en LIMITATIONS. |
| B-05 | Tokens de tabla recuperados en texto narrativo; no recupera asociaciones eliminadas o inventadas semánticamente. |
| B-06 | Restauración selectiva probada en tabla y texto. |
| B-07 | Desconocidos, delimitadores, expansiones, Unicode y no recursión comprobados en pruebas sintéticas. |
| B-08 | Cifrado, tampering, clave incorrecta, reapertura y respaldo probados; sin auditoría criptográfica integral. |
| B-09 | Guardado atómico y cancelación coordinada probados; sin inyección exhaustiva de fallos de disco ni transacción multiproceso. |
| B-10 | Controles de contenedor/XML y entradas hostiles sintéticas; no fuzzing exhaustivo ni garantía de ausencia de fallos. |
| B-11 | Bundle, icono, claro/oscuro y pantallas verificadas. Cmd+N/Cmd+O/Escape comprobados; efecto del atajo de bloqueo no confirmado por el sondeo AX. VoiceOver/teclado integral pendientes. |
| B-12 | Evidencia de pruebas, build, firma, capturas y medición registrada. No certifica producción, notarización o Mac App Store. |

## Siguientes etapas propuestas

Validación con una selección más amplia de libros sintéticos creados en Excel/Numbers, pruebas integrales de accesibilidad/teclado, recuperación y fallos de IO, revisión de seguridad independiente completa y ciclo Developer ID/notarización antes de distribución pública. CSV/JSON, entidades entre archivos y detección semántica siguen pendientes. DOCX/PDF se incorporó posteriormente en 0.4.x, con los límites documentados.

## Ampliación 0.2.0
Entrada de 200.000 posiciones; salida de 220.000 para IDs, 128/129 columnas y 20.000 filas. Prueba de 5.566×21 posiciones y frontera de 200.000 con texto corto; otros presupuestos de bytes/tiempo/bóveda siguen vigentes. Mensajes y controles en catálogos ES/EN (266 claves), argumentos de usuario opacos y alias de intercambio estables. Revisión visual de Opciones: ship acotado a tres capturas; ver OPTIONS_DESIGN_REVIEW.md. Documentación principal y guías de uso, privacidad, seguridad y límites bilingües.

Instalador explícito con verificación de identidad/firma, staging, recuperación de app anterior ante fallo y retención local de dos versiones de la aplicación. No sustituye los respaldos de bóveda. Guía en INSTALL.md / INSTALL.en.md.

## Proyectos y ubicación 0.3.0
Creación con nombre de archivo legible y destino elegido; carpeta predeterminada en Opciones; recientes persistentes, consulta explícita de bóvedas anteriores y cambio de nombre/ubicación. Abrir trabaja sobre el archivo elegido, sin copia privada oculta. Bookmarks app-scope y acceso durante sesión. No migración automática de bóvedas reales.

Prueba sandbox real en dos lanzamientos con carpeta externa elegida mediante panel nativo: creación, resolución de bookmarks, restauración, nueva protección/guardado y cambio de nombre/reapertura; cinco controles verdaderos en external-project-cycle-0.3.json. Se limpiaron exclusivamente archivos y clave sintéticos de esa comprobación. Tres pruebas del instalador siguen pasando. Portadas promocionales ES/EN, cinco capturas nuevas y guía de proyectos/claves. DOCX/PDF por lotes es propuesta documentada en BATCH_REPORTS, no soporte implementado.


## Informes docentes por lotes 0.4.0

Perfil de esquema sin valores originales ni claves, adaptación explícita del generador docente separado y manifiesto por informe. Nuevo apartado Informes, elección de carpetas, validación de bóveda/hash/identidad contra registros, restauración de DOCX con tokens divididos entre runs, subcarpetas, nombres legibles con UUID y originales intactos. Incidencias desconocidas bloquean ese documento y los errores individuales permiten continuar. Resumen local sensible y cancelación que conserva los completados.

PDF posterior local con AppKit/TextKit y contenedores paginados, PNG/JPEG en párrafos independientes, verificación textual y aviso de composición distinta de Office. No OCR ni garantía de fidelidad integral Office. Word sigue siendo la referencia editable. Detalle en BATCH_REPORTS.md / BATCH_REPORTS.en.md.

54 pruebas Swift en 17 suites, incluidos dos docentes homónimos, dos NRC por docente y cálculo ponderado 70,0 en el generador real con datos sintéticos. Tres pruebas del adaptador Python y tres del instalador. Evidencia final y cobertura de cada configuración en VALIDATION.md y docs/evidence/batch-0.4. Los bloques de cobertura de 0.3.0 anteriores son históricos; DOCX/PDF dejó de ser propuesta al añadirse este módulo.


## Word de cualquier IA · corrección 0.4.1

El recorrido general acepta carpeta y subcarpetas DOCX sin manifiesto, RUT, NRC ni periodo. La misma bóveda restaura tokens exactos en contenido y nombres; un inventario local detecta cambios, conserva originales y crea salida privada nueva. Tokens desconocidos y documentos sin tokens no se exportan; el resumen diferencia ambos casos. Si hay manifiesto, sus controles siguen vigentes y un manifiesto inválido no se ignora. Copiar instrucciones y la interfaz ES/EN explican el flujo. Guía actual: BATCH_REPORTS.md.

59 pruebas Swift en 18 suites pasan en Debug, incluido el recorrido completo con y sin manifiesto usando Excel, generador, Word y PDF sintéticos. Cinco comprobaciones sandbox reales de la carpeta sin manifiesto pasan. Tres pruebas Python de perfil y tres del instalador pasan. Evidencia final Release y cierre visual en VALIDATION.md.


Release 0.4.1/build5 y ZIP verificados, instalado y abierto en Aplicaciones. Respaldos 0.4.0 y 0.4.1 comprobados. Release también pasa las 59 pruebas/18 suites con E2E habilitado. Revisión visual SHIP acotada a cuatro estados en AI_WORD_DESIGN_REVIEW.md; no certificación integral.


## Inspección y evidencia 0.5.0

Inspección completa tras protección, salida congelada y conteos de patrones residuales, tokens, registros y tratamientos. Entrega de archivo verificada por relectura o texto al portapapeles; informe técnico JSON opcional. Revisión, salida y evidencia se invalidan juntas. Interfaz ES/EN nativa heredada. Guía en INSPECTION.md / INSPECTION.en.md; contrato en EXPORT_INSPECTION.md.

No implica auditoría independiente completa, prueba con archivos reales del usuario, clasificación semántica, anonimización irreversible o certificación legal. La ampliación 0.6.0 posterior incorpora bloqueo por inactividad, autorización del sistema y revisión de recientes; ver su alcance abajo.


66 pruebas/19 suites pasan en Debug y Release, tres pruebas del perfil y tres del instalador. Bundle Release 0.5.0/build6 firmado ad hoc, ZIP reextraído y verificado; instalado y abierto en Aplicaciones. Respaldos 0.4.1/0.5.0 comprobados. Revisión visual SHIP acotada a cuatro estados; no auditoría integral. Evidencia en evidence/inspection-0.5/.

## Diseño A y seguridad de sesión 0.6.0

Propuesta A elegida por el usuario, implementada como tabla/documento central e inspector derecho. Rojo para incidencias, amarillo para precauciones y verde para controles concretos; siempre con texto y símbolos. Ayudas «?» nativas accesibles por teclado y popovers ES/EN. Opciones por categorías. Firma y entrega final se registran en VALIDATION y evidence/design-a-0.6.

Bloqueo de sesión tras inactividad, autorización nueva del sistema antes de restaurar, restaurar un lote y crear/importar respaldo. Un lote solicita una autorización. Revisión de hasta diez recientes y olvido confirmado de sus metadatos, sin eliminación de archivos. Formato de bóveda y ACL de Keychain conservados. El timeout puede cancelar trabajos largos; lo ya guardado permanece en disco.

76 pruebas/20 suites, catálogos ES/EN de 492 mensajes. Evidencia de autorización real sintética y temporizador real con plazo simulado en evidence/security-0.6; no identifica método biométrico ni acredita cinco minutos de espera real. Guía bilingüe SESSION_SECURITY. Capturas de interfaz sintéticas y revisión independiente posterior no constituyen auditoría integral de accesibilidad o seguridad.


Release0.6.0/build7 instalado y abierto en Aplicaciones; respaldos0.5.0/0.6.0 verificados. Revisión visual completa seguida de SHIP sobre el único arreglo solicitado (nombre fuente visible en tres recapturas). Guía de diseño actualizada por documentador independiente. Estado de CI remoto se comprueba aparte.
