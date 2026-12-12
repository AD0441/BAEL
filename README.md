<div align="center">
  <img src="Resources/Brand/icon-256.png" width="112" alt="Icono de Bael">
  <h1>BAEL</h1>
  <p><strong>Protege los datos. Recupera su contexto.</strong></p>
  <p>Seudonimización reversible de Excel y texto en tu Mac.</p>
  <p>
    <img alt="macOS 14 o posterior" src="https://img.shields.io/badge/macOS-14%2B-183B4A?style=flat-square&amp;logo=apple&amp;logoColor=white">
    <img alt="Apple Silicon" src="https://img.shields.io/badge/Apple_Silicon-arm64-365D72?style=flat-square">
    <img alt="Código 0.7.0" src="https://img.shields.io/badge/c%C3%B3digo-0.7.0-58616B?style=flat-square">
    <img alt="Licencia AGPL-3.0" src="https://img.shields.io/badge/license-AGPL--3.0-58616B?style=flat-square">
  </p>
  <p><strong>Español</strong> · <a href="README.en.md">English</a> · <a href="#empezar">Empezar</a> · <a href="docs/OPTIONS.md">Opciones</a> · <a href="https://ko-fi.com/C0C51WQ1T0">Apoyar</a></p>
</div>

![Bael: privacidad reversible de Excel y texto en tu Mac](docs/assets/promo/photographic-cover.png)

*Composición promocional generada con IA a partir de la identidad y una captura sintética de Bael. [Procedencia](docs/assets/promo/photographic-cover.md). Las capturas de «En uso» muestran la app real.*

**Bael** prepara archivos Excel y textos para analizarlos con herramientas externas. Sustituye identificadores por tokens, guarda sus correspondencias en una bóveda cifrada local y permite restaurarlos después. Los tokens de una tabla también se pueden recuperar dentro de un informe narrativo.

**Creado por Sebastián Pastén F.** Aplicación nativa, procesamiento local y apoyo voluntario, siguiendo la identidad de la familia [METATRON](https://github.com/AD0441/METATRON), [NABERIUS](https://github.com/AD0441/NABERIUS), [PAIMON](https://github.com/AD0441/PAIMON), [VAPULA](https://github.com/AD0441/VAPULA), [RAZIEL](https://github.com/AD0441/RAZIEL) y [ASTAROTH](https://github.com/AD0441/ASTAROTH).

**0.7.0 · build 11 · entrega local.** Ficha cifrada, revisión de conservación, inventario de salidas y eliminación comprobada. Consulta por proyecto, extractos seleccionados, rectificación, bloqueo y supresión, con historial técnico limitado. Advertencias de identificación por contexto y revisión humana distinguen los controles de Bael de las decisiones de la organización. Ciclo nativo completado, 103 pruebas Debug/Release e instalación verificada en Aplicaciones; [evidencia y límites](docs/VALIDATION.md). Mantiene TXT/XLSX, restauración Word/PDF, español/inglés y el diseño A aprobado. Código AGPL-3.0; paquete local ad hoc. Apple Developer, Developer ID, notarización y publicación comercial aplazados. Comprobado en M1/macOS 27.3; macOS 14 sigue como mínimo de despliegue sin verificación directa.

## Simplicidad con impacto

**Concéntrate en lo que vale la pena.** Elige qué proteger, revisa una copia y recupera su contexto con tu bóveda. Bael funciona sin cuentas, conexión, telemetría ni servicios de IA. El análisis externo lo decides y realizas tú fuera de la aplicación.

## Qué permite

| Tarea | Resultado y alcance |
| --- | --- |
| Proteger texto | Fragmentos exactos; sugerencias locales de correo, RUT y móvil chileno. Los nombres requieren selección manual. |
| Proteger Excel | Conservar, sustituir por token o retirar y guardar columnas. Un `_SAFE_ID` mantiene la identidad de cada registro. |
| Restaurar tablas | Admite filas reordenadas/filtradas y columnas nuevas de análisis. Rechaza IDs ambiguos, cabeceras alteradas o tokens intercambiados entre registros. |
| Restaurar informes | Texto con tokens y carpetas DOCX creadas por IA, sin manifiesto obligatorio. PDF local después de restaurar, con incidencias visibles y originales intactos. |
| Conservar correspondencias | Bóveda AES-256-GCM, clave en Keychain, reapertura y respaldo con clave independiente. |
| Elegir tu espacio | Opciones con español/inglés y Sistema/Claro/Oscuro, iconos propios y controles nativos de macOS. |

## Empezar

1. Construye y abre Bael con los comandos siguientes. El ZIP local queda en `dist/Bael-0.7.0.zip`.
2. Crea un proyecto y elige el nombre y la ubicación de su archivo `.bael`. La carpeta predeterminada se configura en Opciones y la clave se guarda en el Llavero.
3. En **Proteger**, pega texto y añade fragmentos exactos, o abre un XLSX y elige tratamientos por columna.
4. Pulsa **Revisar protección**, revisa y confirma antes de copiar o guardar. Las instrucciones para la IA ayudan a conservar los tokens.
5. En **Restaurar**, abre la respuesta con la misma bóveda y selecciona las categorías. Para Word, entra en **Informes** y elige la carpeta completa; no necesitas manifiesto.
6. En **Bóveda**, crea un respaldo cifrado y guarda su clave de recuperación por separado.
7. En **Opciones**, elige idioma y apariencia. Las preferencias se guardan; datos, tokens e identificadores conservan su contenido.

Prueba primero con el [Excel completamente sintético](Tests/BaelTests/Fixtures/Registro-sintetico.xlsx): tokeniza Nombre, retira RUT y conserva Promedio/Asistencia. Su [generador independiente](script/make_examples.py) no usa el escritor XLSX de Bael. El botón Ejemplo ficticio ofrece otro caso de texto. Todas las capturas y fixtures públicos utilizan datos ficticios.

## En uso

Ejemplo comercial completamente ficticio: **Bruma Comercial**, con clientes como **Clara Modelo** y **Tomás Ejemplo**. Las imágenes no contienen datos de clientes reales.

![Propuesta A implementada: tabla e inspector con estados](docs/evidence/design-a-0.6/excel-es-light.png)

![Crear un proyecto y elegir su ubicación](docs/assets/screenshots/clients-0.4/new-project-es.png)

## Opciones

![Opciones de Bael en español](docs/evidence/design-a-0.6/options-es-light.png)

El mismo apartado está disponible en la barra lateral y en **Bael → Ajustes…** (`⌘,`). Se organiza en General, Proyectos, Seguridad, Conservación y Acerca de. Incluye bloqueo por inactividad, autorización del sistema y ayudas «?» en contexto. [Guía de Opciones](docs/OPTIONS.md) · [Proyectos, bóvedas y claves](docs/PROJECTS.md).

## Límites que debes conocer

La seudonimización es reversible y no garantiza anonimato. Los datos conservados y su contexto pueden identificar personas. Bael no verifica las conclusiones de una IA ni la atribución semántica de un token válido en un informe. Revisa antes de compartir.

XLSX sin contraseña, una hoja por exportación y primera fila como encabezados únicos. Se crea un libro nuevo de datos; no se conserva el diseño completo. Se rechazan fórmulas, errores, filas/columnas ocultas y formatos personalizados ambiguos de fecha; las hojas ocultas se omiten con aviso. No se ejecuta contenido activo.

Texto original hasta 2 MB y 500 reglas; resultados y texto restaurable hasta 4 MB. Excel: hasta 128 columnas, 20.000 filas y 200.000 posiciones de entrada, incluidos encabezados y vacíos. La salida reserva hasta 129 columnas y 220.000 posiciones para `_SAFE_ID`. También se aplican límites de bytes, tiempo y almacenamiento: [alcance completo](docs/LIMITATIONS.md).

## Construir y ejecutar

Necesitas macOS, Swift 6.2 o posterior y un SDK compatible. La primera resolución de ZIPFoundation puede necesitar red durante desarrollo; el producto funciona offline.

```sh
python3 script/check_localizations.py
./script/test.sh
./script/test.sh -c release
RELEASE=1 ./script/build_and_run.sh --build-only
./script/build_and_run.sh
```

El script prepara y verifica la firma fuera del Escritorio sincronizado, crea el ZIP y un enlace `dist/Bael.app`. Si macOS limpia la copia temporal, extrae el ZIP o vuelve a construir. No instala sobre otras apps. Modos adicionales: `--verify`, `--debug`, `--logs` y `--telemetry`; este último muestra el registro local, no envía datos.

En el equipo de desarrollo se usa SDK 26.5 para evitar una macro ausente en otra instalación CLT. `BAEL_SCRATCH_PATH=/private/tmp/bael-swiftpm` permite mantener la caché de compilación fuera de una carpeta sincronizada. `BAEL_SDK` permite elegir un SDK compatible; no se modifica la configuración global.

## Inspeccionar antes de compartir

La salida completa se revisa con patrones de correo, RUT y móvil chileno. Muestra tratamientos, conteos y posibles identificadores que permanecen visibles. Tras guardar o copiar puedes exportar un informe técnico JSON con hash y cantidades, sin originales ni claves. Cero coincidencias no garantiza anonimato. [Guía y alcance](docs/INSPECTION.md).

![Inspección de un Excel ficticio](docs/evidence/design-a-0.6/result-es-light.png)

## Informes por lotes

Entrega solo el Excel protegido a la IA y pide Word conservando los tokens completos. Abre **Informes** con la misma bóveda y elige la carpeta: no necesitas perfil ni manifiesto. Bael restaura las correspondencias exactas, crea los PDF después y guarda un resumen de completados e incidencias. El perfil y manifiesto del generador docente son opcionales. La composición del PDF usa macOS y puede diferir de Office. [Guía completa](docs/BATCH_REPORTS.md).

![Informes por lotes con datos ficticios](docs/evidence/design-a-0.6/reports-summary-es-light.png)

## Instalar y conservar respaldos

La [guía de instalación](docs/INSTALL.md) explica cómo dejar Bael en Aplicaciones y conservar las dos versiones más recientes en `Respaldos/`, con SHA-256. El instalador es una acción explícita y no cierra una sesión en uso. Los respaldos de la aplicación son independientes de los respaldos de bóveda.

## Pruebas y documentación

76 pruebas en 20 suites pasan en Debug y Release. Incluyen cifrado, integridad del original, restauración, Unicode, entradas hostiles, traducciones y tablas sintéticas de 116.886 y 200.000 posiciones. Los controles ejecutados y sus límites están en [Validación](docs/VALIDATION.md).

[Estado](docs/STATUS.md) · [Pruebas](docs/TESTING.md) · [Privacidad](docs/PRIVACY.md) · [Seguridad](SECURITY.md) · [Opciones](docs/OPTIONS.md) · [Arquitectura](docs/ARCHITECTURE.md) · [Diseño](DESIGN.md) · [Marca](docs/BRAND.md) · [Cambios](CHANGELOG.md)

## Código y apoyo

[AGPL-3.0](LICENSE). ZIPFoundation conserva su licencia MIT: [licencias de terceros](THIRD_PARTY_LICENSES.md). Usa únicamente datos sintéticos en issues y contribuciones; no adjuntes originales, bóvedas, respaldos ni claves.

**Creado por Sebastián Pastén F.** · [Apoyar en Ko-fi](https://ko-fi.com/C0C51WQ1T0)

## Seguridad de sesión y ayudas

Opciones permite bloquear por inactividad a los 1/5/15/30 minutos. Restaurar, procesar un lote y crear o importar un respaldo pide autorización de macOS; un lote pide una sola. Los recordatorios de conservación revisan hasta diez recientes, sin borrar archivos. [Guía de seguridad de sesión](docs/SESSION_SECURITY.md).

Los botones «?» explican tratamientos, tokens, `_SAFE_ID`, inspección y recuperación. El verde confirma solo el control indicado: no certifica anonimato. Rojo indica incidencias que revisar o resolver; amarillo, precauciones.


## Gestión del proyecto

Abre **Gestión** para completar la ficha, revisar archivos conocidos, apoyar solicitudes sobre datos seleccionados y consultar el historial técnico. [Guía de uso](docs/PROJECT_MANAGEMENT.md) · [Alcance y preparación institucional](docs/INSTITUTIONAL_READINESS.md).

Bael es de uso general: clientes, proveedores, personal, investigación y docencia son ejemplos. El flujo habitual no requiere RUT, NRC, periodo, perfil académico ni generador externo.
