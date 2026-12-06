# Lotes docentes · contrato de implementación

2026-12-06. Ampliación 0.4.0, compatible con las bóvedas existentes.

- Exportar desde una tabla protegida un perfil JSON sin originales ni claves: alias explícitos, ID de bóveda y tratamientos. El generador debe exigir RUT, nombre y NRC tokenizados, y conservar cantidades/preguntas/periodos para calcular.
- El adaptador del generador conserva sus cálculos y formato institucional; crea solo DOCX con nombres opacos y un manifiesto SHA-256 por documento, persona y periodo. Rechaza identidad ambigua. El perfil no contiene correspondencias.
- Restaurar una carpeta con manifiesto de esa bóveda; comprobar hashes, identidad RUT/nombre y NRC contra registros de la bóveda, y tokens completos en el cuerpo. Estos controles verifican referencias declaradas, no la veracidad semántica de un análisis externo.
- Procesar OOXML sin rehacer el documento: cuerpo, tablas, encabezados, pies, notas y tokens divididos entre runs. Rechazar paquetes con macros, objetos incrustados, relaciones externas, entidades o estructuras fuera de límites.
- Elegir entrada y salida mediante paneles nativos. Crear una subcarpeta privada nueva; nunca sobrescribir entradas. Incidencias por documento, cancelación cooperativa y resumen local. No exportar documentos con referencias desconocidas.
- PDF local desde DOCX ya restaurado. Verificar soporte del motor y registrar sus límites de composición. No modificar cadenas de PDF.
- Pruebas sintéticas: ciclo Excel→generador→DOCX→restauración→PDF, homónimos, varias filas/persona, tokens fragmentados, cuerpo/tablas/encabezados/pies, bóveda incorrecta, hash alterado, desconocidos, rutas inseguras y cancelación.
- Interfaz española/inglesa, controles nativos, estilo de familia. Actualizar instalada y conservar solo 0.4.0/0.3.0 tras validar; autorización de instalación persistente del usuario.
