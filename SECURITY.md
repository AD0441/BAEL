# Seguridad de Bael 0.7.0

Activo principal: correspondencias reversibles, originales, claves y datos restaurados. Fronteras: archivos y texto del usuario, respuestas de IA externas, contenedores ZIP/XML, Keychain y destinos elegidos de exportación.

Controles implementados: AES-256-GCM con metadatos de sobre autenticados; claves aleatorias; llavero no sincronizable; respaldo con clave independiente; App Sandbox sin capacidad de red; parsing acotado en memoria, sin extracción de rutas al disco; rechazo de traversal, symlinks, entradas duplicadas, entidades/DOCTYPE, fórmulas y tipos no soportados; CRC; libro exportado desde seis partes nuevas; IDs/tokens exactos, control de asociación de filas y revisión antes de compartir.

Correspondencias se guardan antes de devolver resultados exportables. Cancelar bloquea interfaz y sesión para evitar desincronización. La bóveda comprueba fingerprint de la copia abierta antes de guardar, y lecturas de archivos comparan metadatos y tamaño antes/después. Estos controles no constituyen una transacción entre procesos adversarios: usar una instancia por bóveda.

No se asegura zeroización, borrado físico, anonimato, ausencia de fallos ni integridad semántica de conclusiones externas. Modelo y límites en docs/PRIVACY.md y docs/LIMITATIONS.md.

Única dependencia: ZIPFoundation 0.9.21, commit fijado en Package.resolved, licencia MIT incluida. SwiftPM instalado no ofrece auditoría nativa de vulnerabilidades de paquetes fuente. Se consultó el [aviso GHSA-c2cc-3569-6jh2](https://github.com/advisories/GHSA-c2cc-3569-6jh2): afecta <=0.9.17 y declara corrección en 0.9.18; la versión fijada es posterior. Además, Bael no utiliza extracción de entradas a rutas. Esta consulta acotada no prueba ausencia de otras vulnerabilidades; se volvió a consultar el 2026-12-05 antes de publicar el código fuente.

La distribución es local y ad hoc. Developer ID, notarización, migración de acceso a Keychain y revisión independiente integral de seguridad siguen pendientes antes de una distribución pública firmada y notarizada.

Para reportar un problema, usa el [canal privado de seguridad](https://github.com/AD0441/BAEL/security/advisories/new) si está habilitado. Nunca publiques archivos reales, correspondencias ni claves en issues. [English](SECURITY.en.md).

Ubicaciones 0.3: archivos elegidos mediante paneles nativos y bookmarks app-scope, con acceso conservado por sesión. La creación es exclusiva (no sobrescribe ni sigue un enlace simbólico de destino), con permisos 0600. El traslado verifica contenido y fingerprint antes de eliminar el origen; no se declara transacción atómica entre volúmenes. Los recientes contienen nombres/rutas visibles y bookmarks, nunca claves o originales.


La inspección y el JSON de 0.5.0 son evidencia técnica descriptiva sin firma. No sustituyen auditoría de seguridad ni evaluación jurídica. La revisión interna de base y sus pendientes están en docs/BASELINE_REVIEW_0.5.md.

Seguridad de sesión 0.6.0 añade autorización nueva del propietario del dispositivo para acciones sensibles, bloqueo por inactividad y olvido confirmado de metadatos de recientes. No cambia cifrado, formato de bóveda ni ACL de Keychain. [Alcance y evidencia](docs/SESSION_SECURITY.md).


## Gestión del proyecto 0.7.0

El contenido cifrado de versión 2 incluye ficha, referencias de archivos, historial limitado y estados de restricción. Antes del primer guardado convertido se crea una copia compatible con la versión anterior usando la clave existente. Es distinta del respaldo portátil con clave independiente. Las apps antiguas rechazan el contenido nuevo en lugar de ignorar sus controles. Recuperar elimina el inventario de archivos originales y conserva la procedencia autenticada del proyecto para sus manifiestos.

La autorización nueva del propietario cubre consulta de originales, extractos, decisiones y eliminación. Se revalidan selecciones exactas, se exige confirmación del alcance compartido y se rechazan ambigüedades sobre registros completos. Texto, tablas y Word impiden restaurar referencias restringidas. El borrado comprueba contenido e identidad, con descriptores sin seguimiento de enlaces y directorio padre abierto; el resultado de archivos y llavero distingue fallos parciales. No es una transacción frente a procesos adversarios ni garantía de borrado físico.

[ZIPFoundation 0.9.21](https://github.com/weichsel/ZIPFoundation/releases/tag/0.9.21), consultada el 2026-12-11, corrige fallos/bucles con contenedores malformados y un uso de memoria liberada en buffers del consumidor, además de enlaces. Se fija la revisión y se incluye su licencia MIT actual. La consulta acotada de código/avisos no demuestra ausencia de vulnerabilidades. VALIDATION registra pruebas nuevas y comprobaciones nativas pendientes; no se declara auditoría independiente integral.
