# Instalación y respaldos

[English](INSTALL.en.md)

La construcción genera un paquete local. Para instalarlo de forma explícita, cierra Bael y ejecuta:

```sh
RELEASE=1 ./script/build_and_run.sh --build-only
python3 script/install_app.py dist/Bael.app /Applications/Bael.app
```

El instalador comprueba identidad y firma, prepara una copia en el destino y permite recuperar la app anterior si falla el reemplazo. Rechaza un destino con otra identidad y no cierra una sesión de Bael en uso. Puede requerir permisos de escritura para Aplicaciones.

Los respaldos locales quedan en `Respaldos/Bael-VERSION.zip` con SHA-256 y una carpeta interna `Bael.app`. Se conservan las **dos versiones más recientes**; en una actualización normal corresponden a la instalada y la anterior. Una nueva compilación de la misma versión actualiza su respaldo; las versiones anteriores a las dos retenidas se eliminan solo después de una instalación verificada. La carpeta Respaldos está excluida de Git.

Para volver atrás, cierra Bael, extrae el ZIP elegido y usa el mismo instalador con ese `Bael.app`. Estos ZIP contienen la aplicación, no tus proyectos ni claves. Los respaldos de bóveda se crean aparte, desde Bóveda, y requieren su clave independiente. Una actualización ad hoc puede pedir autorización de Keychain para volver a acceder a una bóveda; conserva su respaldo cifrado y clave.

La versión de desarrollo se firma ad hoc, sin Developer ID ni notarización.

## Firma y compatibilidad 0.7

`VERSION` y `BUILD_NUMBER` definen la versión del paquete. `BAEL_SIGNING_IDENTITY` permite seleccionar una identidad disponible en Keychain; el valor predeterminado `-` mantiene firma ad hoc. No se incluyen certificados ni credenciales y el script no notariza ni instala por sí solo. Una firma Developer ID requiere las verificaciones posteriores descritas en [preparación institucional](INSTITUTIONAL_READINESS.md).

Al guardar por primera vez una bóveda antigua, 0.7 conserva una copia cifrada visible con el contenido anterior, junto al archivo elegido. Usa la misma clave de Keychain y permite volver a la app anterior. Una app anterior no abre el contenido nuevo de versión 2. Antes de actualizar, conserva además un respaldo portátil y su clave independiente. Los ZIP de la aplicación no sustituyen ese respaldo. Ver [compatibilidad y recuperación](PROJECT_MANAGEMENT.md#compatibilidad-y-recuperación).
