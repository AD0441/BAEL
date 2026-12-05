# Restauración por lotes de informes · propuesta

[English](BATCH_REPORTS.en.md)

Estado: diseño de un módulo posterior. Bael 0.3.0 restaura XLSX y texto UTF-8; todavía no importa carpetas DOCX ni modifica PDF.

## Flujo previsto

1. Proteger una base con una misma bóveda. Tokenizar nombre, RUT, NRC u otros identificadores necesarios; conservar las cantidades requeridas para los cálculos. Retirar una columna la excluye del contenido externo: para que un informe cite su dato mediante un token, debe tokenizarse.
2. Adaptar el generador de informes a un perfil explícito que relacione sus campos esperados con los alias de columnas protegidas. Agrupar por el token estable del identificador de persona y periodo; un ID de fila como `_SAFE_ID` no representa una persona que ocupa varias filas.
3. Crear todos los Word con tokens intactos, con un manifiesto por informe. El manifiesto compartible vincula un identificador de informe con sus tokens y su archivo, sin incluir originales ni claves. Usar nombres opacos seguros para el lote, o conservar el token completo; no eliminar sus delimitadores al sanitizar nombres.
4. En Bael: elegir la misma bóveda, la carpeta completa de Word y una carpeta de salida nueva. Revisar cantidades, correspondencia entre informe y persona, y referencias desconocidas. Restaurar localmente los documentos y sus nombres de archivo.
5. Generar los PDF desde los Word restaurados con un conversor local disponible, conservando la estructura de carpetas. No sustituir cadenas directamente dentro de un PDF ya compuesto: los identificadores pueden cambiar longitud y afectar composición.
6. Entregar el lote final con un registro local de completados, incidencias y fallos. No sobrescribir entradas ni mezclar silenciosamente informes de otras bóvedas.

## Condiciones de integridad

- El Excel original por sí solo no reconstruye tokens aleatorios. La asociación token → original está en la bóveda que los creó; su clave permanece local.
- Los tokens de un mismo valor deben ser estables en el perfil de columnas utilizado. En la versión actual el alcance incluye posición y encabezado de columna: no asumir que libros de distinto esquema o proyectos diferentes producen el mismo token. Las referencias históricas requieren normalizar/validar el perfil antes de proteger ambas bases.
- Word puede dividir un token entre segmentos de texto. El adaptador debe restaurarlo en cuerpo, tablas, encabezados y pies sin romper el documento ni sus estilos. No basta una sustitución sobre XML bruto.
- La identidad declarada en el manifiesto y la cabecera de cada informe debe coincidir. Una sustitución exacta no detecta por sí sola una conclusión atribuida semánticamente a otra persona.
- Conservar tokens desconocidos como incidencias; fallar ante identidad ambigua, conflicto de nombres o archivo no soportado. No adivinar originales.
- Los documentos finales y el registro con originales son sensibles. No se incluyen en Git ni se envían a servicios externos.

## Adaptación del generador

El generador existente debe conservar el token de RUT en agrupaciones, admitir el perfil de encabezados, evitar que la sanitización de archivos altere tokens y separar la generación DOCX de la conversión PDF. Primero se validará el ciclo con un lote pequeño completamente sintético, incluida la presencia de tokens fragmentados en Word, personas homónimas, subcarpetas, archivos incompletos y salida que no sobrescribe entradas.

Este documento define el recorrido y sus requisitos; no anuncia soporte DOCX/PDF por lotes ya disponible.
