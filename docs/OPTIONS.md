# Opciones de Bael

[English](OPTIONS.en.md)

Abre **Opciones** en la barra lateral o **Bael → Ajustes…** con `⌘,`. Ambas entradas comparten las mismas preferencias.

- **Idioma:** Español o English. Cambia los controles, mensajes, errores y ayuda de Bael inmediatamente y se conserva al volver a abrir la app. Los paneles y menús del sistema pueden seguir el idioma de macOS.
- **Apariencia:** Sistema, Claro u Oscuro. Sistema sigue la preferencia del Mac.
- **Capacidad:** valores informativos, derivados del mismo límite que usa el motor: 200.000 posiciones de entrada, 128 columnas y 20.000 filas, incluidos encabezados. Se cuentan celdas vacías dentro del rectángulo de datos. La salida reserva espacio adicional para `_SAFE_ID`. También aplican límites de bytes, tiempo y bóveda; no son controles para desactivarlos.
- **Privacidad:** procesamiento local y portapapeles por acción explícita. Los respaldos se crean en Bóveda y necesitan su clave independiente para recuperarse.
- **Acerca de:** versión, filosofía, autoría y apoyo voluntario Ko-fi.

Cambiar idioma no traduce nombres de proyectos, celdas, texto introducido ni archivos existentes. Los tokens, `_SAFE_ID` y los alias como `Campo 1 · Persona` conservan su forma para poder restaurarse con cualquier idioma de interfaz. No renombres esos alias en una respuesta externa.

Abrir Opciones conserva el trabajo del modo de procesamiento actual. Cambiar entre Proteger y Restaurar invalida la vista previa anterior para evitar entregar un resultado con el propósito equivocado. Un contenido largo se alcanza mediante desplazamiento, también en la ventana mínima.

![Opciones en español, apariencia clara](evidence/design-a-0.6/options-es-light.png)

## Proyectos y bóvedas
Elige la carpeta predeterminada que usarán Crear proyecto y Abrir bóveda, ábrela en Finder y consulta los proyectos anteriores. Si hay una bóveda abierta, puedes mostrar su archivo o cambiar su nombre y ubicación. La carpeta preferida no mueve archivos por sí sola. [Guía de proyectos y claves](PROJECTS.md).

## Apartados y ayuda · 0.6.0

General reúne idioma/apariencia; Proyectos, carpetas y accesos; Seguridad, bloqueo y autorización del sistema; Conservación, revisión de recientes e historial; Acerca de, versión, capacidad, privacidad, autoría y Ko-fi. Los iconos «?» abren explicaciones nativas, con activación por teclado y cierre. [Guía de sesión](SESSION_SECURITY.md).
