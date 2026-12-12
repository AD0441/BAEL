# Evidencia vigente · Bael 0.7.0/build 11

Entrega local instalada; código final `2035497fc5693042be4693621f0c2dc612bf72a1`. Los apartados inferiores a la separación histórica no describen esta entrega.

## Pruebas del cierre

103 pruebas/27 suites pasan en Debug (5,301 s) y Release (3,419 s), excluida compilación. Ambas ejecuciones habilitaron `BAEL_E2E_PYTHON` y `BAEL_E2E_GENERATOR`, con el generador docente separado y datos sintéticos. El caso general de clientes escribe/reabre XLSX protegido, reabre el cifrado y verifica Word/PDF restaurados y bytes originales intactos, sin esquema académico ni manifiesto. [Debug](evidence/closure-0.7/tests-debug.txt) · [Release](evidence/closure-0.7/tests-release.txt).

Cobertura dirigida: copia exacta de compatibilidad v1 antes del primer cambio; permisos de carpeta, cancelación y traslado; recuperación de identidad nueva sin autoridad sobre archivos originales; límites de gestión; búsquedas con vacíos y referencias revocadas; homónimos/tokens compartidos; rectificación, bloqueo y supresión; archivos cambiados/enlaces; fallos parciales; autorización rechazada/cancelada/tardía; escritura y restauración con cuota agotada o almacenamiento de solo lectura. La restauración autorizada sigue disponible si falla únicamente el historial y los bytes cifrados permanecen iguales; la interfaz lo advierte. Cancelación o cambio externo no quedan ocultos.

Borrar un archivo conserva la clave por defecto, incluso si la copia v1 ya se convirtió y reabrió como v2. Solo la revocación explícita global elimina la clave, con validación tanto en vista previa como en ejecución. Una prueba reproduce la conversión de la copia, borrado, restauración del principal y revocación final explícita.

Tres pruebas del perfil Python y tres del instalador pasan. Los catálogos validan 678 mensajes por idioma y placeholders equivalentes. [Registro](evidence/closure-0.7/verification.json). La revisión interna fresca aprobó el código final; [alcance y límites](CLOSURE_CODE_REVIEW.md).

## Interfaz y permisos nativos

La ventana vacía era un defecto real con la sesión desbloqueada, confirmado por el usuario. Se reparó el aviso de tamaño rígido con Label nativo y la asignación de altura del split. Título, cautelas, revisión y guardado permanecen completos al mínimo. Revisión visual `ship` sobre las superficies aportadas; [dictamen](CLOSURE_DESIGN_REVIEW.md).

Trece capturas Debug11: doce WindowServer y un bitmap AppKit de ayuda. Se añaden dos suplementos AppKit finales para la separación entre archivo y clave, con manifiesto independiente; no se presentan como capturas físicas ni interacción. Cinco controles locales de textos visibles pasan; cuatro capturas defectuosas fallan como control negativo. Cinco atajos nativos pasan. No acreditan una auditoría completa de foco/VoiceOver. [Procedencia](evidence/closure-0.7/native/README.md).

El ciclo funcional nativo Debug10 terminó satisfactoriamente: creación por NSSavePanel con permiso de archivo único; protección/commit y exportación/inventario; escritura hermana denegada; bookmark reabierto en un proceso nuevo; restauración real mediante AppModel con autorización del sistema; commit posterior; respaldo portátil verificado, recuperación y eliminación de fixtures/claves; permiso de carpeta v1, copia exacta y limpieza. [Creación](evidence/closure-0.7/native/lifecycle-create.json) · [reapertura](evidence/closure-0.7/native/lifecycle-reopen.json) · [compatibilidad](evidence/closure-0.7/native/lifecycle-legacy.json). El usuario reanudó y autorizó tras cancelar el primer intento. No se registraron credenciales ni se accedió a bóvedas reales.

El reemplazo de archivo usa `.itemReplacementDirectory` en el mismo volumen y `replaceItemAt` con metadatos privados. Permiso 0600, rechazo de enlaces/carpetas y conservación ante fallos comprobados. [Evidencia y fuentes Apple](evidence/closure-0.7/file-replacement.json).

## Rendimiento y dependencias

M1 de 8 GB, macOS 27.3, Swift 6.4.2 y SDK 26.5 CLT. Corpus CLI Release 0.7 de 10.000 filas: `correct=true`, protección 75,1 ms, restauración 113,3 ms, XLSX ida/vuelta 403,8 ms, total interno 869,2 ms; proceso 1,69 s y máximo RSS 120,4 MiB. Es una medición del motor, no de GUI, batería, mejora causal o Instruments. Los cambios finales de gestión no justificaron repetirla.

ZIPFoundation 0.9.21 fijado por lockfile, con licencia MIT exacta junto a AGPL-3.0. [Revisión](DEPENDENCIES.md). No se afirma ausencia universal de vulnerabilidades. macOS 14 es el mínimo declarado sin ejecución directa.

## Paquete e instalación

Release 0.7.0/build 11: 1.469.008 bytes, SHA-256 `ece3d2acc44181b681ed21cd960b3b84fee96e993db897eee0a4b3e8cc33ed33`. ZIP reextraído y firma estricta verificada. Sandbox y bookmarks con solo tres entitlements, sin red; ambos catálogos y licencias incluidos; arneses Debug excluidos y bibliotecas dinámicas del sistema. [Paquete](evidence/closure-0.7/package.json).

Instalada en `/Applications/Bael.app`, firma verificada y binario idéntico al paquete; apertura normal ejecutada. Respaldos 0.6.0/build7 y 0.7.0/build11 reextraídos, firma y hash comprobados. Solo se detuvo el proceso de captura sintético identificado; no sesiones de usuario. [Instalación](evidence/closure-0.7/install.json). El archivo de distribución obsoleto 0.5.0 se retiró; código e historial Git se conservan.

El [CI de entrega](https://github.com/AD0441/BAEL/actions/runs/48925695017) pasó para `7ff1d49`, incluido paquete y artefacto; [registro](evidence/closure-0.7/ci.json). La comprobación posterior del cierre exclusivamente documental y la integración se contrastan en los checks de [PR1](https://github.com/AD0441/BAEL/pull/1). El E2E docente opcional está habilitado localmente; CI no dispone de ese generador externo. Firma ad hoc; Developer ID, notarización y preparación comercial aplazados. No certificación jurídica, de seguridad ni anonimato.

---

## Evidencia histórica · Bael 0.1.0 a 0.6.0

Fecha del cliente: 2026-12-04, America/Santiago. Versión 0.1.0, build 1, preliminar local.

## Entorno y construcción

Apple M1, 8 GB; macOS 27.3; Apple Swift 6.4.2 arm64. CLT con SDK 26.5 seleccionado por scripts debido a la macro SwiftUIMacros ausente del SDK 27.2/CLT instalado. No cambios globales al equipo. Despliegue mínimo declarado macOS 14, sin ejecución verificada en ese sistema.

`RELEASE=1 ./script/build_and_run.sh --build-only` pasó. Bundle Release con icono, Info.plist, licencia, App Sandbox y acceso a archivos elegidos. ZIP reextraído en directorio temporal y `codesign --verify --deep --strict` pasó. Entitlements inspeccionados sin capacidad de red. Dependencias dinámicas en rutas del sistema; sin Office/Homebrew o runtime de pruebas. Firma ad hoc, sin notarización.

Paquete: dist/Bael-0.1.0.zip · 667271 bytes. SHA-256: `dd4ff80cc467495e2c6b80ce42fb1e1828194c08906476a5927614f3533ca0c0`. Manifest en [release.json](evidence/release.json).

## Pruebas

Debug: 33 pruebas/11 suites, 1.637 s. Release: 33 pruebas/11 suites, 1.789 s. Estos tiempos son de ejecución de suite y excluyen compilación. [Debug](evidence/tests-debug.txt) · [Release](evidence/tests-release.txt).

La mutación deliberada del guard de IDs duplicados hizo fallar pruebas; se restauró el código y se volvieron a ejecutar las suites. [Control](evidence/mutation.json). Contenido y propósito de pruebas en TESTING.md.

## Integración de bóveda

El bundle Debug firmado dentro del sandbox creó un proyecto sintético real, usó Keychain, protegió/restauró, bloqueó/reabrió y recuperó respaldo con clave independiente. Cinco checks true en [integration.json](evidence/integration.json), incluida clave incorrecta rechazada. Se limpiaron los proyectos/entradas de llavero de ese control. Esta evidencia se limita a ese recorrido sintético, no a todos los escenarios de pérdida de claves o disco.

## Interfaz y marca

Seis capturas de contenido de la ventana real con datos ficticios: [inicio](evidence/welcome-light.png), [texto protegido](evidence/protect-light.png), [texto oscuro mínimo](evidence/protect-minimum-dark.png), [restauración oscura](evidence/restore-minimum-dark.png), [Excel](evidence/excel-protect-light.png) y [Excel restaurado](evidence/excel-restore-minimum-dark.png). El arnés configura 1280×850 y 940×640 pt; los PNG oscuros incluyen una altura de contenido mayor por el chrome/layout nativo. No confundirlos con capturas completas de toda la pantalla.

Las primeras capturas revelaron un editor no acotado; se corrigió y se sustituyeron. Apariencia oscura efectiva e iconos adaptativos confirmados en la revisión independiente. `NSWorkspace.icon(forFile:)` resolvió el [icono del bundle](evidence/system-app-icon.png); PNG 32 y 1024 inspeccionados. No observación directa del Dock/Finder.

CUA no inició por raíz de workspace con symlink. Se usaron AppKit, una captura de la ventana por screencapture y accesibilidad disponible con System Events. Cmd+N abrió sheet, Escape cerró y Cmd+O abrió el panel nombrado. El sondeo AXValue no confirmó el efecto de Cmd+Shift+L, por lo que no se declara verificado. [Registro](evidence/keyboard.json). Sin auditoría completa de foco/VoiceOver/contraste numérico.

## Rendimiento

Corpus sintético CLI Release, 10.000 registros, nombre tokenizado, RUT retirado, columna nueva de texto, XLSX ida/vuelta, restauración y bóveda cifrada reabierta. Resultado correct=true. Protección: 90.3 ms; XLSX ida/vuelta: 467.1 ms; restauración: 122.5 ms; total: 985.5 ms. Máximo RSS  observado por time: 133.1 MiB. [Datos](evidence/benchmark-10000.json) · [time](evidence/benchmark-10000-time.txt).

Muestra de ventana de inicio Release: RSS 11.8 MiB, CPU 0.0% en un instante. [Muestra](evidence/app-memory.json). No es perfil de energía, latencia de arranque ni una medición de GUI cargada con 10.000 filas. Objetivos de partida para futuras regresiones: recorrido 10k<5 s y memoria GUI cargada<512 MiB; solo el recorrido CLI se comprobó aquí.

Exploración durante desarrollo con 2.000 filas: restauración bajó de 8624 ms a 24 ms al reutilizar el índice; otras comprobaciones y optimizaciones se incorporaron después. Archivos before/after conservan esos puntos de desarrollo, no un experimento aislado o una promesa universal. No se capturó Instruments ni consumo sostenido/batería.

## Revisión y alcance

[Revisión independiente](REVIEW.md): cuatro hallazgos iniciales y un caso de grafemas resueltos. Ship acotado a las correcciones y capturas revisadas; la ejecución de pruebas y paquete fue del principal. Documentación de diseño extraída por otro contexto. No detector web por app nativa.

Referencias de familia y texto adjunto se mantuvieron en lectura; sus hashes en REFERENCES.json. El launcher Impeccable falló por permiso en planificación y se usó lectura directa del contexto. No cambios en configuración global del sandbox.

Límites materiales en LIMITATIONS.md: subconjunto XLSX, una hoja, fórmulas/errores/ocultos rechazados, tokens exactos, sin garantía de anonimato, una instancia por bóveda, sin distribución pública ni certificación integral.


## 0.2.0 · 2026-12-05

41 pruebas en 13 suites pasan en Debug (5,550 s de ejecución de pruebas) y Release (3,251 s), después de la ampliación de capacidad. La tabla sintética de 5.566 filas incluyendo encabezados × 21 columnas ocupa 116.886 posiciones; conservarlas y añadir _SAFE_ID produce 122.452 posiciones, que se escriben, vuelven a abrir y restauran exactamente. La prueba de 20.000×10 posiciones de texto corto produce 220.000 posiciones con IDs y también restaura. La frontera de bytes sigue independiente; no se garantiza que cualquier contenido de 200.000 posiciones quepa en 16 MB XML.

Catálogos: 266 claves únicas por idioma y placeholders equivalentes; validador reproducible script/check_localizations.py. Pruebas verifican mensajes en ambos idiomas, argumentos opacos y restauración con alias persistidos estables. Tres capturas adicionales de contenido real: options-es-light, options-en-minimum-dark y welcome-en-light. La revisión independiente devolvió ship solo para estas superficies/estados. Ver OPTIONS_DESIGN_REVIEW.md para alcance y drift documental conservado. No hubo detector HTML/CSS: no aplica a SwiftUI.

El paquete 0.2.0 incluye explícitamente BAEL_BaelCore.bundle con ambos lproj. Firma ad hoc y App Sandbox; sin Developer ID/notarización. Los nuevos registros públicos contienen solo datos sintéticos. Los resultados privados de archivos del usuario permanecen fuera de Git.

ZIP final reextraído y firma estricta verificada. Se abrió la copia portable con idioma inglés por argumento temporal y se inspeccionó una captura directa de su ventana. Un sondeo AX devolvía cero ventanas pese a existir la ventana visible de CoreGraphics; no se interpreta como fallo de arranque. El sondeo AX tampoco confirma el panel Settings independiente. No se cambió el código de la aplicación por ese falso negativo. Hash y metadatos en evidence/release-0.2.json.

Instalación explícita 0.2.0/build2 verificada en Aplicaciones, con apertura de la app instalada y dos respaldos retenidos (0.1.0 y 0.2.0) fuera de Git. Ambos ZIP tienen raíz Bael.app y firmas verificadas al extraer; hashes en evidence/install-0.2.json. La ejecución inicial de [GitHub Actions](https://github.com/AD0441/BAEL/actions/runs/47484178993) pasó catálogos, Debug, Release y empaquetado con Xcode26.5/macOS26. El instalador Python fue ejecutado y comprobado localmente; CI también comprueba su sintaxis.


## 0.3.0 · ubicaciones elegidas y reapertura

45 pruebas en 15 suites pasan en Debug y Release. Se añaden creación exclusiva/no sobrescritura de enlaces o archivos, permisos0600, nombres legibles acotados, persistencia de recientes y reapertura/traslado con correspondencias conservadas. Las claves de las pruebas de Workspace son sintéticas y se limpian al terminar.

Además se ejecutó el bundle Debug real dentro de App Sandbox en dos procesos sucesivos, con una carpeta externa seleccionada por NSOpenPanel. El segundo resolvió el bookmark persistido, restauró texto, guardó nuevas correspondencias, trasladó el archivo y volvió a abrirlo. Cinco resultados verdaderos en evidence/external-project-cycle-0.3.json, sin claves ni rutas privadas. La prueba eliminó sus archivos y entrada Keychain propios. No inspeccionó ni trasladó bóvedas reales del usuario.

Las nuevas capturas de Opciones ES/claro, EN/oscuro mínimo, Inicio con Recientes y las hojas Crear proyecto/Proyectos anteriores muestran datos ficticios y una ruta ilustrativa. Las primeras capturas transparentes de las hojas no sirvieron como evidencia y se sustituyeron tras usar superficie semántica opaca. Las portadas son recreaciones promocionales generadas con IA, separadas de estas capturas. No se afirma validación integral de todos los proveedores de archivos, accesibilidad o sistemas macOS.

Cierre visual: el revisor independiente devolvió ship para cinco capturas, portadas ES/EN, Markdown y código muestreado, sin correcciones materiales. Ver PROJECT_LOCATIONS_DESIGN_REVIEW.md. ZIP Release reextraído y verificado; versión0.3.0/build3 instalada en Aplicaciones y abierta. Retención de respaldos0.2.0/0.3.0 comprobada, con hashes en install-0.3.json. No se publicó un binario notarizado.


## Ampliación de lotes 0.4.0 · 2026-12-06

Pruebas Swift: 54 casos en 17 suites. Las nuevas cubren tokens fragmentados, tablas, encabezados/pies, metadatos de estilo conservados, referencias desconocidas/incompletas, paquetes con entidades/macros/vínculos externos, hashes alterados, identidades intercambiadas o ajenas, rutas con traversal/enlaces simbólicos, no sobrescritura y cancelación antes de crear salida. Perfil compartible comprobado sin valores de celdas originales.

La prueba end-to-end opcional se habilita con `BAEL_E2E_PYTHON` y `BAEL_E2E_GENERATOR` apuntando al entorno Python y al generador docente local. Genera un Excel ficticio de dos docentes homónimos con RUT distintos y dos NRC por persona, protege identificadores, exporta perfil y XLSX, ejecuta el generador real con `--bael-profile`, restaura ambos DOCX y crea ambos PDF. Comprueba Net Score ponderado 70,0, firmas, propuesta, identidades restauradas, dos imágenes en línea por documento, ausencia de tokens y originales intactos. Las variables no son necesarias para las pruebas Swift independientes; sin ellas ese caso se omite. El entorno del generador y sus recursos institucionales no se redistribuyen.

Tres pruebas Python independientes del adaptador verifican preservación de tokens/cantidades, homónimos, identidad original no protegida, cantidades tokenizadas e identidad ambigua. Se ejecutan con el Python habitual del generador. Las tres pruebas existentes del instalador siguen verificando recuperación de la app anterior y retención de dos versiones.

Las capturas sintéticas bajo `docs/evidence/batch-0.4` muestran lote cargado, resumen mixto y estado vacío inglés/oscuro en ventana mínima. Son contenido de ventana real; no prueban por sí solas VoiceOver, navegación completa de teclado o todas las variantes de escala. El alcance de revisión visual se documenta por separado.

PDF revisado localmente a partir de los Word restaurados, incluidas todas sus páginas sintéticas, logotipo, gráfico, tablas, propuesta y firmas. La conversión de macOS puede cambiar colores, anchos y paginación; las cabeceras/pies complejos, imágenes flotantes/VML y funciones Office fuera del subconjunto admitido requieren otro conversor. No equivale a comparación de fidelidad integral con Microsoft Word ni a auditoría de seguridad.

Las pruebas son sintéticas. No se procesaron ni publicaron informes reales, correspondencias o claves del usuario en esta ampliación. El manifiesto comprueba referencias declaradas y hash de archivo, no garantiza la atribución semántica de conclusiones externas.


## Corrección Word de IA 0.4.1 · 2026-12-06

59 pruebas Swift en 18 suites pasan en Debug (5,656 s) y Release (3,317 s), con el generador real habilitado exclusivamente sobre datos sintéticos. El recorrido existente verifica Excel original → protegido → Word/PDF con manifiesto; ahora la misma prueba también elimina el manifiesto antes de seleccionar una carpeta DOCX, restaura los dos Word y genera los dos PDF sin exigir esquema docente. Conserva la comprobación de originales y ausencia de tokens en los documentos finales.

Cinco casos nuevos cubren carpetas y subcarpetas sin RUT/NRC/periodo, tokens en nombre de archivo y fragmentados entre runs, temporales/PDF omitidos, documentos sin tokens o ajenos bloqueados, cambios de hash, enlaces simbólicos y manifiestos inválidos, anidados o rotos sin degradación silenciosa. Tres pruebas Python del perfil y tres del instalador siguen pasando. Validador de catálogos: 387 mensajes ES/EN, placeholders equivalentes.

El bundle Debug real, con App Sandbox y selección mediante paneles nativos, restauró dos Word y dos PDF de una carpeta sin manifiesto, sin incidencias ni errores y con resumen guardado: cinco comprobaciones verdaderas en [sandbox.json](evidence/ai-word-0.4.1/sandbox.json). La prueba usó una bóveda sintética en memoria; eliminó su propia salida. No abrió ni descifró bóvedas reales.

Cuatro capturas nuevas de contenido nativo bajo evidence/ai-word-0.4.1: lote cargado y resumen ES/claro (1280×850 pt), cargado y vacío EN/oscuro (940×692 pt observados, aunque el script solicita 940×640). El cromo y layout nativos imponen la altura efectiva; no se afirma validación visual exacta a 940×640. El resto de filas del resumen continúa mediante scroll. Revisión independiente SHIP acotada a esas superficies; no certifica VoiceOver, contraste medido, seguridad ni fidelidad Office. Los recursos mantienen procedencia embebida y datos comerciales ficticios.

Revisión de código previa a integración: corrección funcional y errores por archivo, legibilidad conforme al estilo existente, separación del inventario genérico en BaelFormats, rutas/ZIP/XML y escrituras exclusivas conservadas, y búsqueda acotada con cancelación. No cambia el formato cifrado de bóveda ni sus claves. El reemplazo exacto no verifica la atribución semántica de los análisis de una IA.


Paquete Release 0.4.1/build5 reextraído, firma estricta y catálogos ES/EN comprobados. Instalado en Aplicaciones y abierto en inicio normal. Dos respaldos 0.4.0/0.4.1 reextraídos, firma y hashes comprobados; evidencia en validation.json e install.json de esta carpeta. Firma ad hoc sin Developer ID/notarización. La caché SwiftPM se mantuvo fuera del Escritorio sincronizado para evitar bloqueos de mmap observados en la caché anterior.


## Inspección y evidencia 0.5.0 · 2026-12-10

66 pruebas en 19 suites pasan en Debug y Release, con E2E sintético del generador habilitado. Siete pruebas nuevas cubren repetición de patrones sin truncar en 500 hallazgos, exclusión de tokens/IDs, encabezados conservados, valores retirados/vacíos, fuente reconocible, límite de texto, hash de bytes TXT/XLSX reales, campos del recibo sin valores privados, fallo de destino e invalidación del modelo. Tres pruebas Python del perfil y tres del instalador siguen pasando. Catálogos ES/EN: 410 mensajes con placeholders equivalentes.

Se ejecutó `--verify-inspection` en el bundle Debug dentro del sandbox. La acción de producción abrió NSSavePanel para el resultado y otro para el JSON; ambos destinos fueron elegidos con controles nativos sobre una carpeta sintética. Tres comprobaciones verdaderas en evidence/inspection-0.5/sandbox.json: entrega verificada, dos patrones residuales y resultado conservado. Además se comparó el hash del JSON guardado desde la UI con los bytes del TXT real. La captura posterior de Excel usa producción para proteger, inspeccionar, exportar y emitir el recibo.

Cuatro PNG de contenido de ventana real con datos ficticios, scrolleados hacia la salida: texto con hallazgos ES/claro, texto sin patrones EN/oscuro, Excel ES/claro e informe disponible EN/oscuro. Dimensiones observadas 1280×850 y 940×692 pt a escala2; no afirmar mínimo exacto940×640. La primera captura de Excel sufrió invalidación por observación de pickers durante la preparación del fixture; se descartó y sustituyó después de esperar la observación nativa. No se alteró la lógica del usuario por ese problema de captura.

Revisor fresco: SHIP acotado a esos estados. Disclosure de columnas colapsado en imágenes; código revisado, sin afirmar captura expandida ni validación completa de teclado/VoiceOver/contraste. Informe en INSPECTION_DESIGN_REVIEW.md. Se conservaron DESIGN.md y su sidecar. La revisión interna de base y sus pendientes se documentan en BASELINE_REVIEW_0.5.md.

Revisión de código del incremento: corrección (snapshot y hash del archivo efectivo), legibilidad (valores tipados), arquitectura (escaneo en Core, entrega/recibo en Formats, UI nativa), seguridad (lista blanca de metadatos y destinos) y rendimiento (patrones compartidos, límites y cancelación). Ninguna afirmación de auditoría integral, anonimato o conformidad legal. No datos reales del usuario ni cambios de claves/bóveda.


Tiempos finales de ejecución: Debug5,226 s y Release3,094 s. Paquete0.5.0/build6 reextraído, firma estricta y catálogos empaquetados comprobados. Instalación en Aplicaciones y apertura normal realizadas; respaldos0.4.1/0.5.0 extraídos y firmas/hashes comprobados. validation.json e install.json registran controles sin datos privados. No Developer ID/notarización.


## Diseño A y seguridad de sesión 0.6.0 · 2026-12-10

Propuesta A generada con imágenes y elegida expresamente por el usuario, con añadidos autorizados de rojo/amarillo/verde y ayudas «?». La implementación mantiene la tabla/documento central, inspector derecho, entrada plegable y confirmación/guardado fijos. Categorías y tokens siguen el formato de producción, conservando funciones existentes aunque el mockup las simplifique. Cabeceras y nombres de archivo de usuario no se traducen.

76 pruebas Swift/20 suites con E2E sintético habilitado; tres pruebas Python del perfil y tres del instalador. Los tiempos/configuraciones finales y paquete se registran en evidence/design-a-0.6/validation.json. Catálogos ES/EN: 492 mensajes. No se añadieron pruebas que solo reflejen el layout.

Diez pruebas nuevas de seguridad cubren autorización nueva, rechazo/cancelación/no disponibilidad, éxito tardío, entrada modificada durante espera, actividad/plazo, orden de bloqueo del actor, respaldo protegido, una autorización por lote sin crear destino cuando se rechaza, preferencias, reapertura y olvido sin borrar archivo. Una restauración sintética fue aprobada por el sistema real (evidence/security-0.6/native-authorization.json); no identifica el método ni acredita cancelación nativa. Timer real con última actividad vencida simulada en native-timer.json; no cinco minutos de espera real.

Catorce imágenes nativas sintéticas en evidence/design-a-0.6: tamaño normal 1280×850 pt, mínimo observado 940×692 pt y popover de ayuda aparte. Los JSON adyacentes registran activación real; la activación varía según el JSON; las tres recapturas Excel del arreglo final registran ventana activa, mientras las otras capturas de contenido están desactivadas. No se afirma una auditoría de foco. El resumen de lote es un estado sintético tipado, no un procesamiento nativo real de ese lote. Los checks de motor y E2E son independientes. No certifica VoiceOver, recorrido integral de teclado, contraste de cada control o fidelidad Office.

Primera inspección agrupada: se corrigió transparencia que dejaba ver contenido bajo la entrega; se añadió fondo nativo al popover y se recompusieron controles al cambiar apariencia. Segunda ronda de confirmación, sin bucle de pulido. El revisor devolvió recapture por el selector de idioma vacío en el bitmap. La captura fiel de la ventana nativa mediante screencapture sobre su ID muestra Español y el control completo; se sustituyó la imagen defectuosa, sin cambiar el selector. Opciones incluye chrome nativo en esta captura, a diferencia de las otras capturas de contenido.

La medición de la composición contiene 36 regiones semánticas y cero placas raster. Las herramientas web de Impeccable no cubren fielmente una app macOS: ranking de Google Fonts no reemplaza San Francisco fijado y el gate automático se detuvo en su revisión de plan sin activos. No se forzó ni se fabricó aprobación. La evidencia nativa y el cierre independiente se documentan por separado, sin afirmar que pasó ese gate web.


Cierre final: 76/20 en Debug 5,016 s y Release 3,070 s con E2E real sobre datos sintéticos, tres pruebas Python de perfil y tres del instalador. Después se corrigió solo la visibilidad del nombre fuente y una traducción de ayuda, se validaron 492 mensajes y se reconstruyó Release. Paquete 0.6.0/build7 reextraído y firmado estrictamente verificado; instalado y abierto en Aplicaciones. Respaldos 0.5.0/0.6.0 con raíz canónica, hash y firma verificados. validation.json e install.json registran evidencia. Revisor: SHIP al puntuar resuelto el único arreglo de nombre fuente, después de la revisión completa. No certificación global.

Revisión de código antes de integrar: corrección de bindings e invalidación y conservación de autorizaciones; componentes compartidos de ayuda/estado para legibilidad; lógica de negocio en Core/Formats y layout en App; popovers sin datos privados y ninguna vía nueva de red; muestras de tabla acotadas a 21×8 celdas y tratamientos con carga perezosa. Las pruebas de seguridad/IO se mantienen; no se afirma fuzzing ni auditoría integral.
