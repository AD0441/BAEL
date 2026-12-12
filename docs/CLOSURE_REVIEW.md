# Revisión histórica de la candidata 0.7.0

Superada por la [revisión interna final aprobada](CLOSURE_CODE_REVIEW.md) y la [aceptación nativa completada](VALIDATION.md). Los pendientes de este documento describen el punto anterior, no el estado vigente.

11 de diciembre de 2026. Revisión del principal sobre los cambios desde `9b6cddf`; no es una auditoría externa ni una aceptación visual independiente. Resultado: **mantener candidata; aceptación nativa requerida antes de integrar/instalar/etiquetar como cerrada**.

| Eje | Revisión y evidencia |
| --- | --- |
| Corrección | Pruebas antes de revisar servicios: migración 1→2 con copia verificable, tokens estables, recuperación y procedencia de manifiestos; decisiones compartidas/obsoletas/conflictos; eliminación parcial y respaldo verificable aunque falle su inventario. 94 pruebas/25 suites en ambas configuraciones, con recorrido general XLSX→Word/PDF y generador docente opcional. |
| Legibilidad | Gestión se separa en modelo, vista, vista de datos, operaciones de proyecto y modelos de dominio. Cada archivo nuevo de lógica tiene aproximadamente 67–155 líneas; tipos explícitos para entrega parcial, vista previa y resultado de eliminación. Comentarios describen los límites y las decisiones de seguridad. |
| Arquitectura | Core mantiene datos/reglas; Formats maneja persistencia y archivos; App coordina autorización/paneles/presentación. Mantiene actor Workspace, permisos de sesión, salida inspeccionada y diseño A. Sin IA/red, nueva base de datos ni dependencia de Python en el producto. |
| Seguridad | Gestión cifrada, presupuestos acotados, eventos sin valores/tokens/rutas/claves, autorización fresca y revisión de éxito tardío, aperturas sin seguir enlaces, verificación de hash/inodo y borrado de clave comprobado. Lectura de versión y compatibilidad protegen controles nuevos. ZIPFoundation 0.9.21 fijado y licencia exacta incluida. Paquete sandboxed/ad hoc reextraído y verificado. |
| Rendimiento | Huella SHA-256 por bloques de 64 KiB y archivos limitados a 128 MB; inventario máximo 5.000 referencias y 8 MB; historial 1.000/100 mostrados; consulta máxima 200 resultados y vistas de lista diferidas. Benchmark CLI 10.000 filas correcto, 869,2 ms internos y 120,4 MiB RSS; no perfil completo de GUI o energía. |

## Hallazgos atendidos

- **Alta · Compatibilidad:** se versiona el contenido y se conserva una copia cifrada anterior antes de la primera conversión. Evita que clientes antiguos guarden descartando controles nuevos. La copia comparte Keychain y no se anuncia como respaldo portátil.
- **Alta · Alcance de acciones:** se rechaza la operación de registro completo con referencias compartidas; las acciones de campo compartido exigen confirmación explícita. Texto, tabla y Word respetan bloqueo/supresión.
- **Alta · Fallos parciales:** los errores de inventario no se anuncian como entrega completa; un respaldo verificado entrega su clave aunque falle el registro. El resultado de eliminación conserva cantidades y fallos, incluida la clave.
- **Alta · Recuperación:** una identidad recuperada conserva procedencia de manifiestos, pero no el inventario/autoridad sobre archivos del proyecto original.
- **Media · Uso general:** demostración, revisión de contexto y alerta humana usan datos e identificadores generales; la prueba no académica cubre Excel, Word y PDF sin manifiesto.

## Requerido antes del cierre

- **Alta · Permisos nativos sin verificar:** comprobar con el bundle sandboxed el guardado concedido para un solo archivo, staging atómico, copia de compatibilidad junto a una bóveda antigua, reapertura por bookmark y eliminación seleccionada. Las suites sin sandbox no prueban el alcance real del permiso. No hay evidencia de fallo confirmado ni fundamento para darlo por resuelto.
- **Media · Aceptación visual y accesibilidad:** escritorio bloqueado; recapturar los estados actuales y revisar teclado/foco/VoiceOver, con revisión fresca conforme a Impeccable. No se conservan borradores como sustitutos de ese control.
- **Entrega:** CI de candidata, instalación/versión, retención de dos versiones, commit/tag/remoto y evidencia deben concordar. No sustituir la copia instalada verificada hasta resolver las comprobaciones anteriores.

Sin promesa de cero fallos, borrado físico, transacción multiproceso, verificación semántica de una IA ni certificación jurídica. Developer ID/notarización, soporte comercial, piloto y revisión externa siguen en la etapa expresamente aplazada.
