# Cambios

[English](CHANGELOG.en.md)

## 0.7.0 · 2026-12-11 · build 11 · entrega local

### Añadido
- Gestión por proyecto: ficha cifrada, fecha de revisión, inventario de archivos y eliminación controlada, consulta/extractos y decisiones verificadas sobre datos, historial técnico limitado.
- Advertencias visibles de reidentificación por contexto y revisión humana de informes; español e inglés y ayuda nativa.
- Copia cifrada compatible antes de convertir una bóveda anterior; procedencia de manifiestos preservada al recuperar respaldos.

### Corregido
- Actualización privada mediante el directorio de reemplazo de macOS: permisos 0600, rechazo de enlaces/carpetas y guardado probado con permiso limitado al archivo.
- Permiso explícito de la carpeta de bóvedas anteriores para conservar la copia de compatibilidad. Cancelar o elegir otra carpeta cierra la nueva sesión y limpia la vista previa anterior; trasladar una bóveda anterior conserva primero su copia compatible.
- Contenido nativo restablecido y controles de revisión/guardado visibles al tamaño mínimo, conservando la composición A.
- Borrar el archivo de bóveda conserva la clave por defecto. Revocarla es una elección global aparte, deshabilitada en formato anterior; la confirmación explica el efecto sobre todas las copias dependientes.
- Los vacíos y las referencias ya suprimidas no vinculan registros independientes; desbloquear recupera la autorización de carpeta necesaria.
- Restauración disponible con advertencia si solo falla guardar el historial, incluso al límite de capacidad o con almacenamiento de solo lectura; restricciones y cambios externos siguen bloqueando.

### Seguridad y distribución
- Restricciones aplicadas a texto, tablas y Word; autenticación nueva para acciones sensibles, revalidación de selecciones y rechazo de cambios ambiguos sobre referencias compartidas.
- Identidad y hash de archivos antes de eliminar, fallos parciales y borrado de clave comprobado; retirar del inventario no elimina archivos.
- ZIPFoundation fijado en 0.9.21. Firma configurable y licencia propia incluida en el paquete; Developer ID/notarización y venta aplazados.
- La aceptación nativa final y la entrega se registran en STATUS/VALIDATION; no es certificación legal ni auditoría independiente integral.

## 0.6.0 · 2026-12-10 · preliminar

- Implementar el mockup A elegido: documento/tabla central, inspector derecho y barra fija de revisión y guardado.
- Incidencias en rojo, precauciones amarillas y comprobaciones concretas en verde, con texto y símbolos.
- Ayudas «?» nativas para tratamientos, tokens, _SAFE_ID, inspección, revisión, bóvedas, respaldos y opciones.
- Opciones por categorías, conservando español/inglés y Claro/Oscuro/Sistema.
- Bloqueo por inactividad (1/5/15/30 minutos), autorización nueva de macOS para acciones sensibles y una por lote Word.
- Recordatorio de recientes para revisar y olvido confirmado del historial sin borrar archivos, claves ni respaldos.
- 76 pruebas Swift en 20 suites; formato de bóveda y criptografía conservados.

## 0.5.0 · 2026-12-10 · preliminar

- Inspección de salida completa TXT/XLSX: patrones residuales de correo, RUT y móvil chileno, con alcance visible.
- Conteos de registros, tokens, valores retirados y tratamientos por columna.
- Informe técnico JSON opcional después de guardar/verificar archivo o entregar texto al portapapeles, con hash y sin originales o claves.
- Salida inspeccionada congelada; cambios invalidan revisión y evidencia. No se declara evaluación estadística de riesgo ni cumplimiento legal.

## 0.4.1 · 2026-12-06 · preliminar

### Corregido
- Restaurar carpetas Word de cualquier IA usando la misma bóveda, sin exigir `bael-manifest.json`, RUT, NRC o generador docente.
- Restaurar también tokens en nombres de archivo y conservar subcarpetas con salidas nuevas.
- Informar Word sin tokens por separado y bloquear documentos con referencias desconocidas.
- Instrucciones y ayuda ES/EN explican Excel protegido → IA → Word → restauración y PDF posterior.
- Conservar la validación estricta cuando sí existe manifiesto; pruebas sintéticas de ambos recorridos.

## 0.4.0 · 2026-12-06 · preliminar

- Exportar perfiles de encabezados para generar informes desde el Excel protegido sin revelar valores originales ni claves.
- Adaptar el generador docente: tokens intactos, homónimos separados por RUT, nombres opacos y manifiesto de integridad e identidad.
- Restaurar carpetas Word con la misma bóveda, incluidos tokens fragmentados entre runs, tablas, encabezados y pies.
- Crear PDF local después de restaurar, con imágenes en línea y comprobación de texto; composición sujeta a los límites del motor de macOS.
- Mostrar resumen de completados, referencias desconocidas y errores; conservar originales y resultados terminados al cancelar.
- Apartado Informes en español/inglés y guía completa del recorrido. Compatible con bóvedas anteriores.

## 0.3.0 · 2026-12-05 · preliminar

- Crear proyectos con nombre legible de bóveda y ubicación elegida en un panel de macOS.
- Configurar carpeta predeterminada en Opciones y encontrarla directamente en los paneles y Finder.
- Abrir recientes y consultar nombres de proyectos de versiones anteriores por acción explícita.
- Cambiar nombre/ubicación de la bóveda sin perder su clave ni correspondencias; no se mueven archivos automáticamente.
- Conservar permisos de archivos elegidos mediante bookmarks y abrir el archivo seleccionado sin copia oculta adicional.
- Presentación GitHub de familia con portadas promocionales ES/EN y capturas reales de datos ficticios.
- 45 pruebas Swift, tres del instalador y un ciclo sandbox de dos lanzamientos con carpeta externa verificados.
- Documentar el flujo futuro DOCX/PDF por lotes; todavía no implementado.

## 0.2.0 · 2026-12-05 · preliminar

- Instalador explícito para Aplicaciones con verificación y retención de dos versiones locales de respaldo.
- Opciones en la barra lateral y Ajustes nativos de macOS con idioma y apariencia compartidos y persistentes.
- Interfaz, ayuda, avisos y errores en español e inglés; datos, tokens e identificadores persistidos estables.
- Capacidad XLSX ampliada a 200.000 posiciones de entrada y 220.000 de salida para IDs; se mantienen los demás límites de bytes, tiempo y bóveda.
- Errores separados para encabezados repetidos, IDs reservados y exceso de capacidad, indicando su causa real.
- Validación sintética de 5.566 × 21 posiciones y máximo de texto corto, incluidos exportación, lectura y restauración.
- Presentación de familia, guías bilingües, licencia AGPL-3.0 y financiación Ko-fi para el repositorio.
- 41 pruebas en 13 suites pasan en Debug y Release. Paquete local ad hoc, sin notarización.

## 0.1.0 · 2026-12-04 · preliminar local

### Añadido
- Protección y restauración exacta/selectiva de texto con tokens por proyecto.
- Importación XLSX, tratamientos por columna, IDs persistentes y exportación limpia de una hoja.
- Restauración tabular tras reordenar/filtrar y añadir análisis, con bloqueo de asociaciones ambiguas.
- Bóveda AES-256-GCM, Keychain, reapertura, bloqueo y respaldo portable con clave independiente.
- Interfaz SwiftUI nativa en español, Claro/Oscuro/Sistema, atajos y marca geométrica propia.
- Scripts de pruebas, construcción, iconos, acción Run y ejemplo Excel sintético independiente.

### Corregido durante la implementación
- Índice de restauración reutilizado en lugar de reconstruirlo por celda.
- Layout del editor acotado y scroll exterior en ventanas pequeñas.
- Límites compatibles entre exportación y lectura, expansión de texto y colisiones de cabeceras.
- Bloqueo conjunto de interfaz/bóveda al cancelar y conservación exacta de variantes Unicode.

Paquete local; no publicación ni instalación sobre otras aplicaciones. Alcance de verificación en docs/VALIDATION.md.
