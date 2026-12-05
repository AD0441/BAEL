# Privacidad

Bael no envía archivos, texto, tokens, correspondencias, rutas o metadatos a la red. No contiene IA, cuentas, servicios remotos, telemetría ni comprobación de actualizaciones. Su sandbox no solicita capacidad de cliente/servidor de red. Ko-fi solo se abre por acción explícita del usuario.

Bóvedas en el directorio privado Application Support/Bael/Vaults del contenedor de la app, con UUID como nombre de archivo. Nombre de proyecto, originales, correspondencias, cabeceras y registros quedan cifrados con AES-256-GCM. El sobre expone UUID, versión y formato. Claves en generic passwords del llavero login de macOS, servicio cl.sebastian.Bael.vault.v1 y cuenta UUID, no sincronizables. No se escribe contenido privado en logs propios del producto.

El portapapeles se lee o escribe solo al pulsar Pegar/Copiar. Bael no lo vigila ni garantiza borrar copias gestionadas por macOS u otras aplicaciones. Las vistas originales y restauradas contienen datos sensibles; revisar antes de compartir.

Un respaldo usa una clave aleatoria independiente mostrada al crearlo. Guardar esa clave en un gestor de contraseñas, separada del archivo. Recuperar crea otra bóveda local con los mismos tokens y una clave nueva en Keychain. No existe recuperación sin clave del respaldo si se pierde el llavero original.

La selección de archivos no conserva bookmarks entre sesiones en esta versión. Solo se guarda la preferencia de apariencia. Las bóvedas persisten hasta que el usuario las elimina; no hay política automática de vencimiento o eliminación desde la UI. Antes de eliminar un archivo o una clave del llavero, comprobar que se dispone de un respaldo recuperable y tener presentes las otras copias o backups del sistema. El borrado seguro físico no se promete.

Los originales se abren solo para leer. La app bloquea la sustitución directa del archivo de entrada al exportar y la escritura usa un archivo nuevo/guardado atómico. El cifrado de bóveda no cifra automáticamente el archivo restaurado exportado.

Fixtures, capturas y benchmarks del repositorio son exclusivamente sintéticos. La salida seudonimizada sigue pudiendo contener datos identificables por contexto; Bael no declara anonimización certificada.

[English](PRIVACY.en.md)
