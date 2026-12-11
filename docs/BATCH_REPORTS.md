# Restaurar informes de una IA por lotes

[English](BATCH_REPORTS.en.md)

Bael 0.4.1 acepta una carpeta de Word creados por cualquier IA, sin exigir manifiesto ni generador específico. La bóveda que protegió el Excel contiene las correspondencias para restaurar sus tokens.

## Recorrido habitual

1. Crea un proyecto, por ejemplo TEST, y guarda su bóveda `TEST.bael` donde elijas.
2. Protege el Excel: sustituye por tokens los datos que quieras recuperar después y guarda el Excel nuevo. Retirar una columna no entrega su contenido a la IA.
3. Entrega solo el Excel protegido a la IA y pídele informes Word (.docx) conservando cada token completo, sin traducirlo, acortarlo o asignarlo a otra persona. La bóveda y sus claves se quedan en tu Mac.
4. Abre la misma bóveda en Bael → Informes y elige la carpeta con todos los Word, incluidas sus subcarpetas. No necesitas buscar ni crear `bael-manifest.json`.
5. Elige un destino fuera de la entrada. Bael crea una carpeta privada nueva, restaura las coincidencias exactas y, si lo elegiste, genera PDF desde los Word restaurados. Revisa el resumen y la atribución de datos antes de entregar.

Sin manifiesto, Bael crea su propia lista temporal de archivos y hashes al elegir la carpeta, para detectar cambios antes de restaurar. No presupone RUT, NRC, periodo ni una persona por informe. Un Word con tokens desconocidos o alterados no se exporta; un documento sin tokens se informa por separado y tampoco se presenta como restaurado. Los nombres de archivo con tokens completos se restauran y reciben un sufijo estable para evitar sobrescrituras. Las subcarpetas se conservan.

La sustitución exacta no valida las conclusiones de la IA ni detecta que haya citado un token válido en el contexto de otra persona. Esto requiere tu revisión. Los PDF de entrada se omiten: se generan nuevos PDF después de restaurar los Word.

## Generador docente opcional

El resto de esta guía explica el perfil y manifiesto del generador docente integrado con la skill. Es una opción adicional, no un requisito para los Word de cualquier IA. Si un lote incluye manifiesto, Bael conserva sus controles de bóveda, hash e identidad; un manifiesto inválido no se ignora automáticamente.

## Preparar el Excel

1. Abre la bóveda que vas a conservar para todo el recorrido.
2. En Proteger → Excel, sustituye **Rut Docente** por tokens RUT, **Nombre Docente** por tokens Persona y **NRC** por tokens Valor o Fragmento. No retires esas columnas: el generador necesita sus tokens.
3. Conserva periodo, códigos de pregunta y cantidades para calcular. Decide explícitamente los tratamientos de campus, unidad y curso según el riesgo de identificación por contexto.
4. Procesa, revisa y guarda el Excel protegido. Pulsa **Guardar perfil opcional para el generador docente…** para guardar `bael-profile.json`.

El perfil incluye encabezados originales, alias de intercambio, tratamientos e ID de bóveda. No contiene valores de celdas originales ni claves. Revisa también los encabezados antes de compartirlos.

## Generar los Word con tokens

La skill `generar-informes-docentes-uss` está adaptada para recibir `--bael-profile`. Puedes pedirle: «Genera los informes de este Excel protegido usando este perfil Bael; conserva los tokens y entrega solo Word con su manifiesto».

Entrada de consola del generador, con rutas elegidas por el usuario:

```sh
python scripts/generate_teacher_feedback_reports.py \
  --input protegido.xlsx --sheet 'Datos protegidos' \
  --bael-profile bael-profile.json --output lote-protegido
```

Mantiene los cálculos ponderados del generador. Cada docente/periodo conserva un informe y todos sus NRC; los homónimos se distinguen por RUT. Se rechaza un RUT asociado a varios nombres. Los archivos usan UUID y una carpeta opaca `informes`, evitando que el saneamiento de nombres destruya delimitadores de tokens. `informes_docentes/bael-manifest.json` identifica archivo, hash SHA-256, docente, RUT, NRC y periodo mediante tokens.

En este modo se rechazan `--pdf`, comentarios y correos: primero hay que restaurar los Word. La comparación histórica requiere `--bael-previous-profile`, la misma bóveda, tratamientos y esquema de encabezados; normaliza las bases antes de protegerlas. No se asume que tokens de distintas posiciones/encabezados o proyectos coincidan.

El adaptador reusable y el parche del generador están en `integrations/teacher-reports/`. No es necesario instalar Python, Office ni LibreOffice para **restaurar** y crear PDF en Bael. El generador separado sí usa su entorno Python habitual.

## Restaurar una carpeta del generador docente

1. Abre la misma bóveda y entra en **Informes**.
2. Elige la carpeta `informes_docentes` que contiene el manifiesto y sus subcarpetas Word.
3. Revisa la cantidad de informes, elige si generar PDF y confirma que la salida contendrá datos personales.
4. Elige una carpeta fuera de la entrada. Bael crea dentro una subcarpeta privada `Bael-restaurado-<UUID>`; conserva las subcarpetas y añade el nombre restaurado, periodo e ID de informe a cada archivo.
5. Revisa el resumen y los documentos antes de entregarlos. **Mostrar carpeta de resultados** abre el destino en Finder.

Cada Word se comprueba contra su hash y la bóveda. Nombre/RUT/NRC deben pertenecer a los mismos registros, y los tokens de identidad deben aparecer en su cuerpo. Un archivo alterado o con identidad incompatible se registra como error; las referencias desconocidas se muestran y ese Word no se exporta. Un fallo de un documento permite continuar con los demás. El manifiesto es un control de coherencia, no una firma de un tercero ni una prueba de que las conclusiones del informe estén atribuidas correctamente.

El resumen local `bael-summary.json` contiene estados, cantidades, archivos e incidencias. La salida y su resumen son sensibles. Cancelar detiene el lote entre operaciones, conserva lo ya completado y guarda el resumen; no revierte los documentos terminados. Los originales no se sobrescriben. El ZIP de la aplicación y sus respaldos no son respaldos de estos resultados.

## Word y PDF

La restauración edita nodos de texto OOXML sin reconstruir estilos, tablas, secciones o imágenes. Une tokens divididos entre runs dentro de un párrafo y cubre cuerpo, tablas, encabezados, pies, comentarios y notas con texto Word compatible. No hace OCR ni restaura identificadores dibujados dentro de imágenes.

Los PDF se generan **después** de restaurar el DOCX usando AppKit/TextKit de macOS. Se conservan las imágenes PNG/JPEG en línea del generador y los saltos de página, con comprobación de cobertura textual antes de guardar. Se vuelve legible el texto blanco de cabeceras cuando AppKit omite el sombreado de Word. Los encabezados/pies simples de texto se incluyen como anotaciones PDF; gráficos, campos o variantes complejas de cabecera/pie requieren un conversor Word completo. La composición, colores, anchos y paginación pueden diferir de Microsoft Word/LibreOffice. El DOCX es el documento editable de referencia.

Si el motor no admite una imagen, pierde texto o no puede componer el documento, se conserva el Word restaurado y se registra el fallo de PDF. No se entrega silenciosamente un PDF incompleto. Para una composición idéntica a una plantilla Office, convierte los Word restaurados con Word o LibreOffice y revisa la paginación.

## Límites

Hasta 1.000 Word por carpeta o manifiesto, 256 MB comprimidos en total, 16 MB por DOCX, 1.024 partes ZIP, 64 MB expandidos y 16 MB por parte. XML limitado en profundidad, nodos y tiempo. La búsqueda de carpetas sin manifiesto se limita a 10.000 entradas y 12 niveles; elige una carpeta específica para los Word. Se omiten archivos ocultos y temporales de Word (~$). Imágenes PDF PNG/JPEG en línea en párrafos independientes, hasta 100 por documento y 20 millones de píxeles por imagen. PDF hasta 1.000 páginas. Se rechazan macros, objetos incrustados, firmas digitales que quedarían invalidadas, entidades XML, enlaces externos y rutas o enlaces simbólicos inseguros. Las funciones Office fuera del subconjunto admitido requieren otro conversor local.

La seudonimización no equivale a anonimización. El Excel original por sí solo no reconstruye tokens aleatorios: conserva la bóveda y su respaldo cifrado, con su clave separada.

## Autorización de sesión

Bael 0.6 solicita una autorización de macOS antes de restaurar todo el lote, antes de crear su carpeta de salida. La inactividad puede cancelar operaciones largas y retirar resultados de la interfaz. Documentos completados y resumen permanecen en el destino elegido. [Configuración y alcance](SESSION_SECURITY.md).
