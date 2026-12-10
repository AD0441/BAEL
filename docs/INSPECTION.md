# Inspección e informe técnico

[English](INSPECTION.en.md)

Desde Bael 0.5.0, **Proteger** inspecciona la salida completa de texto y Excel tras guardar las correspondencias en la bóveda. La vista previa sigue siendo una muestra; el inspector revisa todos los valores exportables, incluidos encabezados conservados.

1. Prepara la protección como siempre. Debajo de la vista previa encontrarás **Inspección antes de compartir**.
2. Revisa los posibles correos, RUT con separadores y móviles chilenos que continúan visibles. Son coincidencias de patrones: no se valida que existan ni el dígito verificador del RUT. Nombres, datos sensibles e identificadores indirectos requieren tu revisión.
3. En Excel revisa registros, valores con token, retirados y tratamientos por número de columna. Los conteos de valores no vacíos no incluyen blancos o texto vacío; un texto vacío tokenizado sí cuenta como token emitido. El ID generado no se trata como dato original para la búsqueda.
4. Si necesitas corregir, cambia los tratamientos o reglas y vuelve a preparar la protección. Eso elimina la revisión y evidencia anterior. Cero coincidencias no garantiza anonimato.
5. Confirma la revisión y guarda o copia. Después aparecerá **Guardar informe técnico…**, que genera JSON en la ubicación elegida. No se guarda un historial automático.

La exportación XLSX crea una hoja nueva de valores aprobados, sin copiar comentarios, objetos, propiedades personales ni otras hojas del ZIP original. No es un limpiador general de documentos ni una auditoría de cada metadato original. Fórmulas, errores y otros tipos incompatibles mantienen su rechazo previo.

## Qué documenta el JSON

Versión de esquema y app, UUID aleatorio de operación, fecha UTC de entrega, tipo de salida, conteos, tratamientos por número, hallazgos, alcance declarado, bytes y SHA-256 de la salida. Los códigos de campo son estables en ambos idiomas. No incorpora celdas, nombres de persona/proyecto/archivo/columna, rutas, tokens, ID de bóveda ni claves. Sus cantidades y hash siguen siendo metadatos: decide con quién compartirlos.

`verifiedFile` significa que la app escribió y volvió a leer los mismos bytes antes de emitir el registro. `clipboardUTF8` identifica los bytes UTF-8 del texto entregado al portapapeles; no verifica un archivo o lo que otra aplicación pegue después. Cambios posteriores de un archivo no actualizan el informe.

La evidencia es descriptiva y **no está firmada**. El hash permite comparar un archivo con una referencia confiable, pero alguien puede modificar ambos. No demuestra inalterabilidad, anonimización, autorización institucional ni cumplimiento legal. Los registros restaurados por lotes siguen teniendo su resumen separado.

## Alcance del incremento

Sin nuevas llamadas a red, IA, cambios al formato de bóveda o claves. No incluye riesgo estadístico, generalización irreversible, Touch ID, bloqueo por inactividad ni borrado automático. Esos controles requieren ciclos propios. Pruebas y límites en VALIDATION.md y LIMITATIONS.md.
