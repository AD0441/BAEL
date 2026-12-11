# Bael · tareas de cierre

Plan: [plan.md](plan.md). Fecha objetivo de trabajo: 12 de diciembre de 2026.
Ejecución iniciada el 11 de diciembre de 2026. El orden es secuencial por dependencias. El usuario autorizó comenzar la implementación del plan.
Las casillas completadas acreditan implementación y las verificaciones automatizadas descritas; la aceptación nativa pendiente se concentra en T9/T10/T13 y no se da por satisfecha con ellas.

Los archivos son orientativos; dividir un lote que termine abarcando más de unos cinco archivos de lógica independiente. Traducir las cadenas nuevas de cada lote antes de considerarlo aceptado.

## T0 · Confirmar el punto de partida y el alcance

- [x] Registrar versión/commit, estado local y resultado de CI remoto; distinguir verificaciones nuevas de evidencia histórica.
- [x] Revisar la matriz de responsabilidades del plan y congelar los seis frentes y dos alertas. Identificar riesgos de cambio de datos antes del código.
- [x] Conservar un punto recuperable de código y probar exclusivamente con proyectos sintéticos; no tocar datos reales.

Verificación: git status, metadata del bundle, evidencia existente y comandos reproducibles. Dependencias: ninguna. Alcance: pequeño; docs/STATUS.md, docs/VALIDATION.md y tasks/.

## T1 · Persistencia compatible y privada

- [x] Definir campos versionados para ficha, conservación, referencias de archivos e historial, con límites de tamaño y valores predeterminados al leer bóvedas antiguas.
- [x] Abrir y migrar una copia antigua, reabrir y recuperar desde respaldo sin cambiar tokens; rechazo claro del formato cuando corresponda. Ninguna migración silenciosa destructiva.
- [x] Datos de gestión y rutas privadas permanecen cifrados y fuera de exportaciones compartibles.

Verificación: pruebas de compatibilidad, round-trip cifrado, respaldo y ausencia de datos privados en salida. Dependencias: T0. Alcance: medio; Models.swift, VaultStore.swift y pruebas de persistencia; separar nuevas estructuras si crece.

## T2 · Ficha y conservación del proyecto

- [x] Pantalla nativa sencilla para responsable/contacto, finalidad, fundamento declarado, destinatarios y plazo/fecha; edición persistente, ES/EN y ayudas.
- [x] Vencimiento basado en la fecha del proyecto, separado del recordatorio por última apertura; aviso claro y ninguna eliminación automática.
- [x] Mostrar falta de información sin elegir un fundamento legal por el usuario ni presentar la ficha como certificación.

Verificación: guardar/reabrir, límites de campos, fecha vencida/futura y teclado. Dependencias: T1. Alcance: medio; vista específica, AppModel, servicio de proyecto y prueba dedicada; catálogos del lote.

## T3 · Inventario de archivos conocidos

- [x] Asociar explícitamente bóveda, respaldos y salidas creadas por Bael; no indexar el disco ni incorporar rutas al Excel protegido.
- [x] Distinguir referencia encontrada, movida, cambiada o inaccesible; comprobar identidad/fingerprint antes de una acción irreversible.
- [x] La lista indica que puede haber copias externas no registradas; fuentes originales no son destinos eliminables por defecto.

Verificación: fixtures con archivo cambiado, enlace simbólico, acceso perdido y destino fuera del proyecto. Dependencias: T1. Alcance: medio; servicio de referencias, ScopedFileAccess, integración de entrega y prueba; dividir por adaptador si se supera el lote.

## T4 · Eliminación controlada

- [ ] Vista previa y confirmación autenticada de los elementos seleccionados; separación inequívoca de «Olvidar recientes» y de eliminar la clave.
- [ ] Comprobar resultado de borrado/llavero y mostrar fallos parciales sin afirmar eliminación total; no seguir enlaces ni borrar archivos sustituidos.
- [ ] Avisar de la pérdida de restauración y de los respaldos/copias externas; cierre lógico de sesión y tratamiento consistente de cancelación.

Verificación: éxito, cancelación/rechazo, fallo de permisos/llavero y archivo cambiado, todo sobre datos sintéticos. Dependencias: T2 y T3. Alcance: medio; servicio de ciclo de vida, KeychainStore, vista de confirmación y pruebas dedicadas.

## Punto de comprobación 1

- [ ] Compatibilidad, recuperación e inventario/eliminación pasan sus pruebas; app compila y el flujo previo sigue operativo.
- [ ] Revisar cualquier riesgo de pérdida de datos antes de ampliar la interfaz. No continuar sobre una migración o eliminación inconsistente.

## T5 · Revisión antes de compartir y advertencias

- [x] Integrar columnas conservadas y revisión manual de texto libre/combinaciones identificables en la inspección existente, sin inventar detección semántica.
- [x] Mostrar alerta de reidentificación antes de compartir y alerta de revisión humana al terminar restauración y en resumen de lote. Ambas ES/EN, amarillo con texto/símbolo y ayuda «?».
- [x] Cambiar datos invalida la revisión; los errores de tokens siguen bloqueando cuando corresponda. El aviso humano explica que Word/PDF ya contienen datos reales.

Verificación: estados con/sin hallazgos, cambio de entrada, exportación y lote; revisión visual nativa en claro/oscuro y teclado. Dependencias: T1. Alcance: medio; ProtectionInspectionView, ReportBatchView, ContextHelp y estado de revisión; dividir la parte de lote si excede el lote.

## T6 · Consulta y extracto limitado por proyecto

- [x] Localizar registros y correspondencias de la bóveda abierta mediante criterios exactos y asociaciones verificadas; homónimos y tokens compartidos no se fusionan como una persona.
- [x] Mostrar alcance y permitir un extracto seleccionado para apoyar una respuesta; autenticación y tratamiento como salida sensible, sin datos de terceros innecesarios.
- [x] Sin índice global entre proyectos ni envío de solicitudes; la organización valida identidad y procedencia de la petición.

Verificación: dos homónimos, tokens compartidos, selección parcial y ausencia de correspondencias ajenas en extracto. Dependencias: T1. Alcance: medio; servicio de consulta, vista dedicada, AppModel y pruebas.

## T7a · Rectificación controlada

- [x] Preparar modificación con vista previa de registros, correspondencias y salidas futuras afectadas; no hacer sustituciones globales por nombre.
- [x] Conservar coherencia de IDs/tokens y comprobar conflictos; salidas anteriores no se presentan como corregidas y se generan versiones nuevas cuando haga falta.
- [x] Guardado atómico, autorización fresca y cancelación sin modificación parcial presentada como éxito.

Verificación: conflicto, token compartido, corrección válida y reapertura/restauración. Dependencias: T6. Alcance: medio; motor de modificación, Workspace y pruebas de core/integración; UI separada si hace falta.

## T7b · Bloqueo y supresión dentro del proyecto

- [x] Aplicar decisiones explícitas a selecciones verificadas; el estado persistido se respeta en protección y restauración, incluidas las rutas por lotes.
- [x] Advertir consecuencias y bloquear operaciones ambiguas que afecten registros no seleccionados; no borrar datos ajenos por compartir un token.
- [x] Mostrar referencias revocadas/sin correspondencia y copias externas pendientes; bloqueo, supresión y eliminación del proyecto son acciones diferentes.

Verificación: homónimos, categorías compartidas, reapertura, respaldo y lote con referencias afectadas. Dependencias: T7a. Alcance: medio por ruta; separar core, tabla y lote si supera cinco archivos, comprobando cada corte antes del siguiente.

## T8 · Historial técnico mínimo protegido

- [x] Registrar acciones efectivamente realizadas con fecha, resultado, cantidades y versión; sin originales, tokens, claves ni rutas en eventos.
- [x] Persistencia cifrada, límites explícitos y errores de registro visibles; distinguirlo del JSON técnico y de recientes. No afirmar resistencia forense o firma independiente.
- [x] Consulta/exportación explícita y sensible; explicar qué historial desaparece al eliminar el proyecto y permitir constancia final mínima cuando corresponda.

Verificación: ausencia de datos privados, límite de eventos, fallo de persistencia y coherencia entre acción real y resultado registrado. Dependencias: T1, T4, T7b. Alcance: medio; estructura/servicio de eventos, llamadas centralizadas y pruebas; vista separada si hace falta.

## Punto de comprobación 2

- [ ] Los seis frentes y las dos alertas funcionan en una bóveda sintética nueva y en otra migrada.
- [ ] Revisión de código de los cambios de seguridad/integridad y ausencia de rutas de salida que omitan estados o autorizaciones.

## T9 · Verificación de seguridad y recuperación

- [ ] Revisar claves/cifrado, permisos, entradas ZIP/XML, información en logs/recibos, temporales DOCX/PDF y limpieza en errores controlados; corregir hallazgos.
- [x] Ejecutar rechazo y cancelación de autorización, bloqueo por inactividad, éxito tardío, clave incorrecta, archivo alterado y recuperación independiente con datos sintéticos.
- [ ] Verificar escritura fallida/cancelación y no sobrescritura de fuentes; registrar límites sobre memoria, cierres forzosos, snapshots y borrado físico.

Verificación: pruebas dirigidas según hallazgos y comprobaciones del bundle sandbox, sin relajar seguridad para obtener un aprobado. Dependencias: punto de comprobación 2. Alcance: lotes pequeños en los archivos afectados, con evidencia específica; sin fingir auditoría externa.

## T10 · Recorrido completo y calidad de uso

- [x] Excel genérico sintético → protegido → Word tokenizado sin perfil académico; generador docente como integración opcional → restauración Word → PDF; misma bóveda tras cerrar/reabrir y tras recuperar respaldo. Con y sin manifiesto.
- [x] Resumen distingue restaurados, desconocidos, documentos sin tokens, bloqueos y errores; originales intactos y salidas anteriores claramente diferenciadas.
- [ ] Comprobar ES/EN, claro/oscuro, ayudas, foco, teclado y VoiceOver en controles nuevos y rutas críticas; medir rendimiento sobre corpus representativo y documentar equipos/sistemas realmente comprobados.

Verificación: pruebas E2E e interacción nativa; añadir pruebas solo donde comprueben comportamiento/riesgos reales. Dependencias: T9. Alcance: pruebas existentes, protocolo y evidencia sintética.

## T11 · Documentación y alcance del producto

- [x] Guía ES/EN de los seis frentes, claves/respaldo, advertencias y responsabilidades del usuario/organización; diseño A e iconos conservados.
- [x] Actualizar estado, límites y validación al resultado ejecutado; dejar pendientes comerciales separados. No usar «cumplimiento garantizado», «anonimización» o «auditado» sin sustento.
- [x] Preparar ficha técnica institucional, matriz de controles y limitaciones. Mantener AGPL-3.0 actual; licencia/condiciones comerciales finales se decidirán después.

Verificación: lectura contra la app/artefacto final, enlaces y equivalencia ES/EN. Dependencias: T10. Alcance: lotes documentales separados; no más de unas cinco piezas por corte.

## T12 · Paquete local preparado para firma posterior

- [x] Preparar identidad de firma configurable sin certificados en Git, conservando salida ad hoc funcional mientras no haya Apple Developer.
- [ ] Pruebas Debug/Release, E2E habilitado, perfil Python e instalador pertinentes, catálogos y CI del commit final comprobados; construir y reextraer ZIP, firma y recursos verificados.
- [x] Versión/build coherentes y nota de cambios; actualizar referencias de CI al nombre real del artefacto. Plan de recuperación de app y datos ante actualización fallida.

Verificación orientativa: python3 script/check_localizations.py; ./script/test.sh; ./script/test.sh -c release; python3 Tests/InstallerTests.py; pruebas del perfil con el Python del generador; RELEASE=1 ./script/build_and_run.sh --build-only. Habilitar E2E con BAEL_E2E_PYTHON y BAEL_E2E_GENERATOR. Dependencias: T11. Alcance: script de empaquetado, CI, prueba de empaquetado y evidencia; documentos de versión por separado.

## T13 · Entrega y cierre técnico

- [ ] Instalar/abrir la candidata final en Aplicaciones con el instalador existente cuando no haya sesión de usuario activa; verificar versión y recorrido básico.
- [ ] Conservar las dos últimas versiones de aplicación y ZIP comprobados; retirar solo temporales/artefactos obsoletos identificados, sin tocar documentos, bóvedas o claves del usuario.
- [ ] Dejar commit/tag y remoto coherentes con la entrega, guía breve y lista cerrada de pendientes comerciales. Afirmar cierre técnico solo si los criterios del plan están satisfechos.

Verificación: instalador, hashes, firma, apertura normal, git status y CI remoto del commit entregado. Dependencias: T12. Alcance: artefactos de entrega y evidencia, sin publicar una versión comercial notarizada inexistente.

## Después · distribución y venta (aplazado expresamente)

- [ ] Apple Developer y certificados, Developer ID, notarización/stapling, Gatekeeper y actualización en Mac limpio.
- [ ] Repetir migración/acceso a llavero, respaldo/recuperación y compatibilidad al cambiar identidad de firma.
- [ ] Modelo de licencia y condiciones comerciales, soporte/actualizaciones y revisión jurídica de las afirmaciones del producto.
- [ ] Piloto institucional y revisión independiente de seguridad según alcance previsto; resolver hallazgos antes de anunciar dichas garantías.

Estos pendientes no se dan por completados con la compilación local ni con las alertas. No solicitar hoy cuenta Apple, claves, certificados ni publicación comercial.

## Pendientes concretos de la candidata del 11 de diciembre

- **P0: corregir la ventana vacía confirmada con sesión desbloqueada.** Las capturas vacías actuales son evidencia del defecto; no acreditan aceptación. Un primer contraste de identidad no lo resolvió y se retiró.
- T4/T9: comprobar permisos de archivo único, staging atómico, copia de compatibilidad y operaciones de inventario/eliminación dentro del sandbox mediante paneles reales; revisar fallos parciales.
- T10: capturas finales, teclado/foco/VoiceOver y revisión visual fresca conforme a Impeccable.
- T12: registrar el paquete verificado y CI del último commit.
- T13: instalar/abrir, comprobar versión, retener únicamente app actual y anterior, cerrar Git/tag y estado.

No se han tocado documentos, bóvedas ni claves reales durante las pruebas.

## Comprobación de la ventana · 2026-12-11

- [x] Aislar la ventana vacía y restablecer el contenido con Label nativo.
- [x] Ajustar las columnas al espacio disponible y comprobar título, aviso, revisión y guardado al mínimo.
- [x] Corregir el staging de guardado y repetir 94 pruebas/25 suites en Debug y Release.
- [x] Cerrar la evidencia visual fresca: ship acotado a R1/R2/R3; no aceptación funcional.
- [ ] Repetir el ciclo nativo de permiso de archivo único, bóveda antigua, reapertura/bookmarks y eliminación. Prueba del Llavero cancelada por el usuario; no insistir ni contar aprobación.
- [x] Comprobar cinco atajos nativos sobre UI sintética (Cmd+N, Escape, Cmd+O, Escape, Cmd+Shift+L), sin abrir archivos ni solicitar contraseña.
- [ ] Completar foco/VoiceOver y entrega: CI del nuevo head, paquete Release9, instalación y dos respaldos.

Conservar 0.6.0/build7 instalada hasta completar esos controles.
