# Restaurar Word de cualquier IA · corrección 0.4.1

Flujo confirmado por el usuario: Excel original → bóveda local TEST.bael y Excel protegido → IA externa que conserva los tokens → carpeta Word → restaurar originales con esa misma bóveda. El manifiesto docente no es un requisito del recorrido general.

- Aceptar una carpeta y subcarpetas DOCX sin manifiesto; inventariar/hacer hash local para detectar cambios entre selección y restauración. Hasta 1.000 Word, 256 MB de entrada y búsqueda acotada. Omitir temporales de Word y no seguir enlaces simbólicos.
- Restaurar tokens exactos conocidos en texto Word y nombres de archivo. No exigir RUT, NRC, periodo o identidad docente para documentos generales.
- Conservar controles ZIP/XML, originales intactos, carpeta de salida privada nueva, resumen, cancelación y PDF posterior. No exportar documentos con tokens desconocidos ni presentar un documento sin tokens como restaurado.
- Si hay manifiesto, conservar íntegros sus controles de bóveda, hash e identidad; un manifiesto inválido no activa una degradación silenciosa al modo general.
- Mostrar el alcance: sin manifiesto se comprueban correspondencias exactas, no atribución semántica de conclusiones. La IA recibe el Excel, nunca necesita la bóveda o sus claves.
- Pruebas exclusivamente sintéticas: varios documentos/subcarpetas, persona sin RUT/NRC, tokens fragmentados, nombres tokenizados, desconocidos, cero tokens, archivos alterados, manifiesto inválido y recorrido completo sin manifiesto.
