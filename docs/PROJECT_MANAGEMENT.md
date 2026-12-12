# Gestión del proyecto

[English](PROJECT_MANAGEMENT.en.md)

Bael 0.7.0 añade **Gestión** junto a Bóveda y Opciones. Abre un proyecto para usar Ficha, Archivos, Datos, Historial y Alcance. Todo se procesa en este Mac. No se envía información a un proveedor de IA.

## Ficha y conservación

La ficha guarda responsable, contacto, finalidad, fundamento jurídico declarado y destinatarios. Permite fijar una fecha de revisión o conservación. Se cifra dentro de la bóveda, no en el Excel protegido ni en el informe técnico compartible. Los campos admiten hasta 16.000 bytes cada uno.

La organización completa y valida esas declaraciones; Bael no elige un fundamento jurídico. Una ficha completa no acredita por sí sola licitud. La fecha pertenece al proyecto y se comprueba al abrirlo y actualizarlo; no equivale a la última apertura de Recientes ni provoca borrado automático.

## Archivos y eliminación

Bael registra las salidas y respaldos creados durante una sesión persistente: referencias de acceso, ubicación, identidad y hash, dentro del cifrado. No recorre el disco. Las fuentes originales no se registran automáticamente. Las salidas anteriores a esta versión y las copias hechas con otras apps no aparecen por sí solas.

Puedes asociar explícitamente una salida o un respaldo. No selecciones originales. Si el archivo fue modificado o movido, revísalo y vuelve a asociarlo solo cuando corresponda. **Retirar del inventario** elimina únicamente la referencia; el archivo permanece. **Olvidar Recientes** elimina solo metadatos de navegación. Ninguna de esas acciones equivale a borrar datos.

Para eliminar, selecciona los archivos y, si procede, la bóveda y su clave. Bael muestra una confirmación separada y solicita autorización nueva de macOS. Comprueba bytes e identidad y rechaza enlaces simbólicos, archivos sustituidos o destinos inaccesibles. Un archivo asociado tiene un máximo de 128 MB. El inventario admite hasta 5.000 referencias y está sujeto al presupuesto cifrado de gestión de 8 MB y de bóveda de 32 MB.

Si falla una salida seleccionada, se conserva la bóveda. Los elementos ya eliminados no reaparecen. La clave se elimina después de retirar la bóveda y se comprueba el resultado: un fallo parcial no se anuncia como eliminación completa. Puedes guardar un resumen mínimo de cantidades y estado, sin nombres, rutas o valores. El registro no constituye borrado físico garantizado ni una transacción frente a otros procesos adversarios.

Los respaldos, salidas no seleccionadas, copias de otra app, snapshots y copias externas pueden permanecer. Eliminar una clave puede hacer irrecuperables otras copias que dependan de ella. La organización decide los plazos y las excepciones de conservación.

## Datos: apoyo para atender solicitudes

Busca un valor exacto, un token o un `_SAFE_ID` dentro de la bóveda abierta. La consulta solicita autorización de macOS. La bóveda conserva correspondencias y campos retirados: no es una copia completa de todas las columnas originales ni un índice entre proyectos.

Selecciona un resultado y revisa sus registros afectados. Un nombre repetido o un token compartido no prueba que sea la misma persona. Para actuar sobre una referencia compartida hay que confirmar expresamente todos sus usos. Una acción sobre un registro completo se rechaza cuando comparte referencias con otros; selecciona campos concretos para no modificar a terceros.

- **Rectificar** actualiza el valor guardado conservando el token y su tipo. Una colisión con otra correspondencia del mismo campo se rechaza. No se fusionan identidades ni se reescriben informes entregados.
- **Bloquear** impide el procesamiento ordinario de los registros o referencias afectados. Texto, tablas y Word respetan el estado. Una restauración que los contiene falla explícitamente, aunque alguna categoría se haya desactivado. Un campo retirado se bloquea seleccionando su `_SAFE_ID`.
- **Desbloquear** comprueba las dependencias con otros registros bloqueados.
- **Suprimir** retira la correspondencia, el campo retirado o el registro elegido. Los tokens revocados no vuelven a restaurarse desde esta bóveda. No se puede deshacer desde esta copia.
- **Exportar selección** crea un JSON sensible con los valores seleccionados. Un extracto de registro incluye solo sus campos guardados, sin incorporar valores de los otros registros que compartan un token. Revisa el contenido antes de entregarlo.

Las modificaciones solicitan confirmación y autorización nueva del sistema, invalidan resultados preparados y quedan sujetas a revalidación de la selección. La organización comprueba la identidad y la procedencia de la petición, responde y gestiona los documentos o respaldos externos. Recuperar un respaldo anterior puede recuperar también datos o estados anteriores: no supone que una supresión se haya propagado a esa copia.

## Historial y advertencias

El historial cifrado conserva las últimas 1.000 acciones y la pantalla muestra las últimas 100. Registra acción, fecha, resultado, cantidad y versión. No incluye originales, tokens, rutas ni claves. Es un historial local limitado, no un registro forense inalterable o firmado. Al eliminar el proyecto puede desaparecer con él. La exportación es explícita y autorizada.

Antes de compartir aparece el aviso de reidentificación por campos conservados y texto libre. Tras restaurar, Bael recuerda revisar nombres, identificadores, atribuciones y conclusiones: restaura tokens exactos, no verifica lo escrito por una IA. Word, PDF, extractos e historiales exportados están fuera del cifrado de la bóveda.

## Compatibilidad y recuperación

Se mantiene AES-256-GCM y el llavero existente. El contenido de la bóveda pasa a versión 2 para impedir que una app antigua lo guarde ignorando los nuevos controles. Abrir una bóveda antigua no la convierte por sí solo. Antes del primer guardado convertido se conserva una copia cifrada de versión 1 junto al archivo, identificada en el inventario como bóveda anterior a la actualización.

Esa copia usa la misma clave del llavero; permite volver a la aplicación anterior, pero no es un respaldo portátil con clave independiente. Eliminar la clave afecta también a esa copia. Si no se puede conservar la copia de compatibilidad, la conversión no debe considerarse completada.

La recuperación desde respaldo conserva tokens, ficha y estados, reconoce la procedencia de manifiestos del mismo proyecto y crea una identidad/clave nueva. No hereda el inventario del proyecto original: no autoriza eliminar sus archivos. Los manifiestos de proyectos ajenos siguen rechazándose.

Consulta también [privacidad](PRIVACY.md), [límites](LIMITATIONS.md) y [preparación institucional](INSTITUTIONAL_READINESS.md). Las comprobaciones ejecutadas y las pendientes están en [VALIDATION.md](VALIDATION.md).

El uso es general. La integración docente es un ejemplo opcional; no se exige RUT, NRC, periodo ni un esquema académico para usar la herramienta.

Si un respaldo se guarda y verifica pero no se puede registrar su inventario/historial, Bael conserva la copia recuperable, muestra su clave y advierte del resultado parcial. Un fallo de registro no debe dejarte sin una clave recuperable. Reabre el proyecto y revisa el inventario antes de continuar.

Al abrir una bóveda anterior, Bael pide autorizar la carpeta que la contiene para poder conservar la copia cifrada de compatibilidad. Esto no cambia la carpeta predeterminada ni convierte el archivo al abrirlo. Cancelar o elegir otra carpeta cierra la nueva sesión y limpia los datos previamente preparados. Al trasladar una bóveda anterior se conserva su copia compatible antes de convertirla y moverla.

Las bóvedas de formato anterior no pueden eliminar su clave desde esa sesión: puede ser compartida con la bóveda actual. Retira una copia anterior como archivo registrado desde el proyecto actual. La confirmación de eliminación de una clave advierte que afecta a todas las copias que dependan de ella, también las no seleccionadas. Si solo falla guardar el historial por capacidad o permisos, la restauración autorizada permanece disponible con una advertencia; no se ignoran bloqueos, cancelación ni cambios externos del cifrado.
