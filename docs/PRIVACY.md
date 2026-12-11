# Privacidad

Bael no envía archivos, texto, tokens, correspondencias, rutas o metadatos a la red. No contiene IA, cuentas, servicios remotos, telemetría ni comprobación de actualizaciones. Su sandbox no solicita capacidad de cliente/servidor de red. Ko-fi solo se abre por acción explícita del usuario.

Bóvedas en la ubicación elegida por el usuario, con nombre de archivo legible. El directorio privado Application Support/Bael/Vaults sigue disponible como destino predeterminado y conserva las bóvedas de versiones anteriores. Originales, correspondencias, cabeceras, registros y nombre interno del proyecto quedan cifrados con AES-256-GCM. El nombre del archivo es visible en Finder; los nombres, rutas y fechas de proyectos recientes se guardan como metadatos locales junto a bookmarks de acceso, sin claves ni contenido de documentos. El sobre expone UUID, versión y formato. Claves en generic passwords del llavero login de macOS, servicio cl.sebastian.Bael.vault.v1 y cuenta UUID, no sincronizables. No se escribe contenido privado en logs propios del producto.

El portapapeles se lee o escribe solo al pulsar Pegar/Copiar. Bael no lo vigila ni garantiza borrar copias gestionadas por macOS u otras aplicaciones. Las vistas originales y restauradas contienen datos sensibles; revisar antes de compartir.

Un respaldo usa una clave aleatoria independiente mostrada al crearlo. Guardar esa clave en un gestor de contraseñas, separada del archivo. Recuperar crea otra bóveda local con los mismos tokens y una clave nueva en Keychain. No existe recuperación sin clave del respaldo si se pierde el llavero original.

Las ubicaciones de bóveda elegidas conservan bookmarks de acceso; se guardan también idioma, apariencia y metadatos de recientes. Las bóvedas persisten hasta que el usuario las elimina; Gestión permite fijar una fecha de revisión y eliminar selecciones comprobadas de archivos y clave, sin borrado automático. Antes de eliminar un archivo o una clave del llavero, comprobar que se dispone de un respaldo recuperable y tener presentes las otras copias o backups del sistema. El borrado seguro físico no se promete.

Los originales se abren solo para leer. La app bloquea la sustitución directa del archivo de entrada al exportar y la escritura usa un archivo nuevo/guardado atómico. El cifrado de bóveda no cifra automáticamente el archivo restaurado exportado.

Fixtures, capturas y benchmarks del repositorio son exclusivamente sintéticos. La salida seudonimizada sigue pudiendo contener datos identificables por contexto; Bael no declara anonimización certificada.

[English](PRIVACY.en.md)

La carpeta elegida se recuerda mediante un bookmark con permiso de macOS. Cada sesión conserva su acceso al archivo hasta bloquearse/cerrarse. Abrir una bóveda no crea una copia oculta adicional. La búsqueda de proyectos anteriores consulta nombres mediante Llavero solo por acción explícita; muestra el nombre de archivo si no puede desbloquearlo. Cambiar la carpeta predeterminada no traslada archivos. Mover una bóveda es otra acción explícita que verifica el destino antes de retirar el origen.


## Informes por lotes

El perfil compartible contiene encabezados originales, alias, tratamientos e ID de bóveda, sin valores de celdas originales ni claves. El manifiesto contiene tokens, nombres opacos y hashes de los Word. Las carpetas de informes se eligen para la operación; no se añaden como proyectos recientes. Los Word/PDF restaurados, sus nombres y el resumen JSON de resultados contienen datos sensibles y no se cifran automáticamente. Bael crea una carpeta privada nueva y no sobrescribe los Word de entrada. Cancelar conserva los documentos ya completados y su resumen. La conversión PDF se realiza localmente con macOS, sin Office, LibreOffice o un servicio remoto. El generador docente es una herramienta separada.


En carpetas Word sin manifiesto, Bael calcula en memoria una lista de rutas relativas y hashes para detectar cambios antes de restaurar. No necesita enviar la bóveda ni sus claves a la IA; solo compartes el Excel protegido por decisión propia. La salida y su resumen contienen datos restaurados y permanecen en el destino que eliges.


La inspección 0.5.0 cuenta patrones sobre la salida completa localmente. El informe técnico JSON es opcional, se guarda donde el usuario elige y contiene fecha/versión/cantidades/tratamientos numerados y hash de salida. No contiene celdas, originales, nombres de archivo/proyecto/columna, rutas, tokens, ID de bóveda o claves. Las cantidades y el hash son metadatos; no constituyen un informe anónimo certificado. No se conserva un historial automático de operaciones. La evidencia en memoria se elimina al invalidar o bloquear el resultado.

Seguridad de sesión 0.6.0 observa solo tiempos de actividad local, nunca contenido de teclas ni actividad de otras apps. macOS gestiona la autenticación; Bael no recibe la contraseña. La revisión de recientes usa hasta diez fechas de última apertura, no edad de datos; olvidar historial elimina solo sus metadatos. Archivos, claves y respaldos permanecen. Bloquear no borra copias exportadas. Ver [seguridad de sesión](SESSION_SECURITY.md).


0.7.0 cifra ficha, referencias de archivos e historial técnico limitado dentro de la bóveda. Los extractos de datos y los historiales exportados son sensibles y quedan fuera del cifrado. Las copias de compatibilidad comparten la clave del llavero y son distintas de respaldos portátiles. Retirar referencias del inventario no elimina archivos. [Gestión y límites](PROJECT_MANAGEMENT.md).
