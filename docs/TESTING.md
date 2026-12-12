# Pruebas y medición

Entradas reproducibles:

```sh
python3 script/check_localizations.py
./script/test.sh
./script/test.sh -c release
RELEASE=1 ./script/build_and_run.sh --build-only
```

Los scripts usan SDK 26.5 instalado y cargan TestingMacros de las CLT. Pueden emplear otro SDK compatible mediante BAEL_SDK. El producto no depende de frameworks de pruebas.

La suite contiene pruebas Swift Testing de coincidencias exactas y scopes, longest match, restauración selectiva/no recursiva, referencias desconocidas, IDs duplicados/ajenos y tokens intercambiados, tipos, cifrado/tampering, archivo atómico, contenedor hostil, fórmulas, entidades, texto CDATA, límites de filas/columnas, expansión, colisiones de cabeceras, cancelación coordinada, integridad del original, variantes Unicode y grafemas, presupuesto de almacenamiento y fixture OOXML independiente.

`script/make_examples.py` crea un XLSX sintético con la biblioteca estándar Python, sin llamar al escritor de Bael: rutas de partes no convencionales resueltas por relaciones, cadenas compartidas, una hoja visible, otra oculta y marcadores privados sintéticos. No son datos de estudiantes ni una muestra de un usuario.

Una mutación temporal invirtió el guard de IDs duplicados: la suite de tablas falló como se esperaba. Se restauró el archivo original y volvieron a ejecutarse las suites completas. Evidencia en evidence/mutation.json.

Comprobación del bundle Debug dentro de App Sandbox: creación de proyecto real sintético con Keychain, protección/restauración, bloqueo y reapertura, respaldo con clave independiente y rechazo de clave incorrecta. Los archivos y entradas Keychain creados por ese control se limpiaron. El fixture visual es una sesión sintética temporal independiente. `integration.json` registra únicamente booleanos, no claves.

Seis capturas de contenido de la ventana real: inicio, texto protegido/restaurado y Excel protegido/restaurado, en apariencia clara/oscura y tamaños de partida/mínimo. Control visual CUA no pudo arrancar por raíz de workspace con symlink; se usaron capturas de contenido AppKit y un control de ventana por screencapture para diagnosticar el primer layout. Capturas inválidas iniciales sustituidas. Las capturas no son una prueba de interacción completa.

System Events con accesibilidad previamente disponible comprobó Cmd+N, Escape y el panel nombrado de Cmd+O. Se envió Cmd+Shift+L, pero el sondeo AXValue no confirmó su resultado: ese atajo no se considera validado. La lógica de bloqueo/cancelación se comprueba por unidad/integración. No se afirma auditoría VoiceOver o navegación completa por teclado.

Benchmark CLI Release:

```sh
SDKROOT=/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk swift build --sdk /Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk -c release --product BaelBench
/usr/bin/time -l .build/out/Products/Release/BaelBench 10000
```

Incluye datos sintéticos, tokens de nombre, RUT retirado, columna de análisis de texto añadida, escritura/lectura XLSX, restauración y cifrado/reapertura. Registra correct=true y tiempos por tramo, no una garantía universal ni un perfil Instruments. Los resultados actuales y su entorno están en VALIDATION.


0.2.0 añade pruebas de capacidad, traducción con argumentos opacos, alias estables entre idiomas y espacios de borde en XLSX. El escritor omite xml:space cuando no hace falta, conservándolo para espacios iniciales/finales; esto reduce XML/atributos en tablas de texto densas sin elevar el presupuesto de bytes.

BaelBench admite `--validate-file /ruta/al/archivo.xlsx` para validación local explícita, sin guardar datos ni claves: usa columnas Nombre/Name y RUT cuando existen y comprueba además conservar todas las columnas. Solo imprime cantidades y booleanos; no nombres, rutas, tokens ni valores. No envíes sus entradas o resultados privados al repositorio.

Instalador: `python3 Tests/InstallerTests.py` comprueba restauración de la app anterior ante fallo después de sustituirla, retención de solo dos versiones tras tres instalaciones y rechazo de actualización con sesión activa. Usa bundles desechables firmados con `/usr/bin/true`, sin abrir apps ni tocar Aplicaciones reales.

0.3 añade ProjectFileTests y ProjectBookmarkTests. La comprobación de permisos persistentes se ejecuta explícitamente con los flags de desarrollo --verify-external-project-create / --verify-external-project-reopen sobre una carpeta elegida y una suite de preferencias sintética; el resultado público contiene solo booleanos. No reutilizar esos flags con proyectos reales.


## Word de IA sin manifiesto · 0.4.1
`AIWordBatchTests` cubre el inventario general, subcarpetas/nombres tokenizados, desconocidos, cero tokens, cambios y manifiestos inválidos sin fallback. El E2E opcional existente repite restauración y PDF tras retirar el manifiesto sintético. `--verify-report-batch` del bundle Debug permite seleccionar el directorio sintético exportado por `BAEL_E2E_EVIDENCE` y comprueba el recorrido real con permisos sandbox. No usar datos ni bóvedas reales para estas pruebas.

Para evitar bloqueos de caché en carpetas sincronizadas, `BAEL_SCRATCH_PATH=/private/tmp/bael-swiftpm` funciona tanto con `script/test.sh` como con `script/build_and_run.sh`. El valor predeterminado sigue siendo `.build`.


## Inspección 0.5.0
`InspectionTests` añade siete casos de cobertura/contadores, límites, snapshots, exportación y privacidad del recibo. `--verify-inspection` solo existe en Debug: usa datos ficticios, solicita destino TXT y JSON con NSSavePanel de producción y guarda comprobaciones en el contenedor de validación. `--capture-inspection` captura cuatro estados sin escribir archivos reales del usuario. Los PNG no prueban accesibilidad integral ni detección semántica.

## Seguridad de sesión y diseño A · 0.6.0

SessionSecurityTests añade diez pruebas significativas: autorización nueva, rechazo/cancelación/sistema no disponible, éxito tardío tras bloqueo, entrada cambiada durante autorización, límite de inactividad y orden del actor, una autorización por lote sin carpeta si se rechaza, respaldo protegido, preferencias persistentes, fecha de reapertura y olvido de metadatos sin borrar el archivo. Total 76 pruebas/20 suites. El generador E2E se habilita mediante BAEL_E2E_PYTHON y BAEL_E2E_GENERATOR.

VisualCapture prepara únicamente datos comerciales ficticios y captura A en claro/oscuro, ancho normal/mínimo, estados de error/precaución/check y ayuda nativa. Es evidencia visual, no automatización exhaustiva de clics, teclado o VoiceOver. El resumen de lote del arnés es un estado sintético tipado; la funcionalidad de restauración se comprueba aparte en las suites.

## Gestión general por proyecto · 0.7.0

`ManagementPersistenceTests`, `DataRightsTests`, `ManagedFilesTests`, `ProjectOperationsTests` y `ManagementAuthorizationTests` verifican lectura/migración de bóvedas, límites cifrados, selección compartida, rectificación/bloqueo/supresión, enlaces o sustitución de archivos, extractos limitados, copia de compatibilidad, respaldo recuperable ante fallo del inventario y autorización fresca. No simulan un borrado físico ni una transacción frente a otros procesos adversarios.

`AIWordBatchTests.generalCustomerWorkbookRestoresWordWithoutAcademicIdentifiersOrManifest` parte de un Excel sintético de clientes, escribe/reabre el Excel protegido, reabre la bóveda cifrada, restaura Word sin manifiesto y genera/verifica PDF. Conserva los bytes del Excel original. No necesita RUT, NRC, periodo ni ejecutar una IA externa. La prueba docente habilitada por variables de entorno es una integración opcional distinta.

Las suites no demuestran permisos obtenidos con selectores nativos ni accesibilidad integral. El arnés Debug `--capture-closure` prepara estados sintéticos de las cinco secciones de Gestión y las dos alertas; capturas con escritorio bloqueado o en blanco no cierran la aceptación nativa. La evidencia vigente y sus pendientes están en [VALIDATION.md](VALIDATION.md).
