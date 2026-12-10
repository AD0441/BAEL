# Inspección y evidencia de protección · 0.5.0

Incremento autorizado el 2026-12-10. Proteger → salida completa inspeccionada → revisar → guardar/copiar → informe técnico JSON opcional. Sin motor jurídico, evaluación estadística, anonimización irreversible ni cambios criptográficos.

- Inspección local de todos los valores exportables (también encabezados conservados), excluyendo tokens completos y los IDs generados. Patrones de correo, RUT con separadores y móvil chileno; no valida existencia ni clasifica nombres, datos sensibles o identificadores indirectos. Cero hallazgos no certifica anonimato.
- Conteos de registros, columnas conservadas/tokenizadas/retiradas, valores sustituidos y retirados; los vacíos se cuentan por separado de datos efectivos. Tratamientos por número de columna sin guardar encabezados en el informe.
- TXT y XLSX protegidos quedan congelados en memoria con su inspección tras confirmar la bóveda. Guardar utiliza esos mismos bytes; informa hash de los bytes verificados tras escritura. Portapapeles documenta UTF-8 entregado, sin afirmar existencia de archivo.
- Evidencia opcional JSON ES/EN mediante códigos estables, versión, UUID aleatorio de operación, fecha, cantidades, hallazgos, alcance y SHA-256 de salida. Sin nombres/rutas/celdas/tokens/ID de bóveda o claves. Registro local sin firma ni certificación legal; no garantiza inalterabilidad ni controla la copia posterior.
- Cambiar entrada, reglas, hoja, modo o proyecto invalida inspección, revisión y recibo. No se registra como completada una escritura fallida. No se exporta informe antes de entregar el resultado.
- Pruebas sintéticas: patrones residuales, repetidos, tokens omitidos, encabezados, columnas retiradas/vacías, completitud, cancelación, hash exacto, formato JSON sin datos privados e invalidación del modelo.
