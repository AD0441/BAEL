# Bael · plan de cierre del desarrollo

Preparado: 11 de diciembre de 2026, America/Santiago.
Jornada de trabajo prevista: 12 de diciembre de 2026.
Estado: implementación autorizada e iniciada el 11 de diciembre de 2026. El avance verificado se registra en todo.md; los elementos sin marcar siguen pendientes.
Base: 0.6.0/build 7, commit 9b6cddf; ver PRODUCT.md, DESIGN.md, docs/BRIEF.md, docs/STATUS.md y docs/VALIDATION.md.
Tareas y comprobaciones: [todo.md](todo.md).

## Objetivo acordado

Aclaración del usuario, 2026-12-11: Bael es de uso general. Docencia es un ejemplo/integración opcional; el flujo principal y los controles de gestión no dependen de un esquema académico.

Cerrar el desarrollo de Bael como herramienta local de seudonimización reversible, preparada para una futura distribución a instituciones. Implementar controles que la herramienta sí puede ejecutar y explicar las decisiones que corresponden al responsable de los datos. El cierre técnico no declara cumplimiento jurídico de todos los usos ni certificación independiente.

El usuario ha pedido dejar para después la cuenta Apple Developer, firma Developer ID, notarización y publicación/venta. Esas dependencias no impiden preparar y verificar la versión local. Deben seguir visibles como pendientes comerciales; no describir un paquete ad hoc como distribución institucional notarizada.

## Alcance de los seis puntos

| Frente | Lo que debe facilitar o ejecutar Bael | Lo que decide y atiende la organización |
| --- | --- | --- |
| Ficha de tratamiento | Ficha sencilla cifrada por proyecto: responsable/contacto, finalidad, fundamento declarado, destinatarios y conservación. Mostrar campos sin completar sin inventar respuestas. | Determinar y acreditar el fundamento jurídico, la finalidad legítima y las autorizaciones que correspondan. Una ficha rellenada no acredita por sí sola licitud. |
| Conservación y eliminación | Fecha de revisión/conservación propia del proyecto; inventario de archivos conocidos; acciones explícitas para eliminar elementos seleccionados y su clave, con autenticación, comprobación y resultado por elemento. Distinguir de olvidar recientes. | Fijar el plazo, resolver obligaciones de conservación y decidir qué eliminar. Gestionar copias externas que Bael no conoce ni controla. |
| Revisión antes de IA | Inspección existente, columnas conservadas visibles, lista de revisión de texto libre y combinaciones identificables, instrucciones de tokens y aviso de contexto antes de compartir. | Elegir los datos necesarios y el proveedor; validar contratos, destinatarios y transferencias aplicables. |
| Apoyo a derechos | Localizar datos dentro del proyecto abierto, preparar un extracto limitado y facilitar rectificación, bloqueo o supresión controlados cuando la identidad y las dependencias sean inequívocas. Informar consecuencias sobre tokens ya emitidos. | Comprobar identidad del solicitante y procedencia de su petición, decidir excepciones, responder y actuar sobre datos/informes existentes fuera de Bael. |
| Historial mínimo | Registro local protegido por proyecto de acción, fecha, resultado, cantidades y versión. Sin claves, valores originales, tokens o rutas en el registro. Separarlo del recibo técnico y de recientes. | Política de conservación de evidencias y auditoría institucional. El registro local no se presenta como inalterable ni como certificado. |
| Seguridad y recuperación | Verificar cifrado, claves, autorización, bloqueo, compatibilidad, respaldos, consistencia y fallos; permisos y temporales de TXT/XLSX/DOCX/PDF. | Proteger equipos, cuentas, carpetas compartidas y documentos restaurados; gestionar incidentes y accesos dentro de su institución. |

El apoyo a derechos es por proyecto, no un índice global de personas. No atribuir identidad por coincidencia de nombre. Si un token es compartido por varios registros, la app debe advertirlo y no aplicar una acción ambigua a terceros. La supresión local no revoca archivos ya entregados, respaldos externos ni copias de otra aplicación.

## Advertencias expresamente solicitadas

Antes de compartir, junto a la revisión existente:

> El archivo está seudonimizado. Los campos conservados y el texto libre pueden permitir identificar a una persona por contexto. Revisa qué información necesitas compartir. La inspección no detecta todos los datos personales.

Al terminar la restauración y en el resumen del lote, sin ocultarse al hacer scroll:

> Revisa los informes antes de usarlos o distribuirlos. Comprueba nombres, identificadores, atribuciones y conclusiones. Bael restaura tokens; no verifica la exactitud de lo generado por una IA. Los documentos restaurados contienen datos personales.

Preparar equivalentes claros en inglés. Usar el amarillo, texto, símbolo y ayuda «?» de la composición A. Los errores de asociación o tokens desconocidos conservan sus bloqueos actuales. Las advertencias no sustituyen esos controles ni introducen un sello de conformidad legal. Mantener una revisión vinculada al resultado concreto; cualquier cambio la invalida.

## Decisiones técnicas para implementar

- Conservar el motor offline, sin cuentas, llamadas a IA ni telemetría, y el diseño A, marca, icono, autoría y Ko-fi aprobados.
- Guardar ficha, inventario sensible e historial dentro de almacenamiento cifrado. Los datos de gestión no deben llegar al Excel compartible ni al JSON técnico público.
- Versionar los cambios persistidos, abrir y migrar copias sintéticas de bóvedas antiguas y conservar tokens/identidad. No cambiar algoritmo de cifrado ni ACL del llavero sin una necesidad verificada. No dejar que una versión antigua reescriba silenciosamente un formato nuevo perdiendo controles.
- Registrar únicamente destinos que la app haya creado o que el usuario asocie explícitamente; referencias con permisos/bookmarks y comprobación de identidad/contenido. Ningún rastreo general del disco.
- La eliminación es una operación irreversible y separada de recientes: vista previa, autorización del sistema, selección y confirmación. No seguir symlinks ni eliminar archivos sustituidos o fuentes originales. Los fallos parciales deben conservarse como fallos parciales, sin éxito global ficticio. No borrar automáticamente al llegar una fecha.
- No reescribir de forma invisible tokens o archivos ya entregados al corregir o suprimir datos. Mostrar las dependencias, bloquear acciones ambiguas y regenerar salidas nuevas cuando proceda.
- El historial es limitado en tamaño y protegido junto al proyecto. Al eliminar el proyecto puede desaparecer con él; ofrecer un resumen final mínimo si se necesita conservar constancia fuera de la bóveda, sin copiar el contenido sensible del historial.
- Probar primero las operaciones con riesgo de pérdida de acceso o datos. No abrir, migrar, eliminar ni incluir bóvedas o documentos reales del usuario en fixtures.

## Orden de la jornada

1. **Inicio:** confirmar base, alcance y compatibilidad. Priorizar el modelo persistido, recuperación y garantías de eliminación; detectar pronto cualquier impedimento.
2. **Primer bloque funcional:** ficha, conservación, inventario y eliminación, con sus pruebas antes de continuar.
3. **Segundo bloque funcional:** revisión de exportación, advertencias, apoyo por proyecto a derechos e historial mínimo. Conservar la interfaz sencilla.
4. **Último bloque:** recorrido completo, errores, seguridad, teclado, idioma/apariencia, documentación y paquete local. Corregir únicamente defectos que impidan los criterios acordados.

Los seis frentes incluyen funciones nuevas, no solamente cambios de texto. La meta es concluir la jornada con una candidata de cierre; si aparece un defecto de integridad, acceso o confidencialidad, corregirlo antes de declararla terminada. No ocultar pendientes por llegar a una fecha ni ampliar el alcance a otros formatos o servicios.

## Criterios de cierre técnico

- Los seis frentes tienen implementación y evidencia de su alcance; las responsabilidades externas se explican sin delegarlas ficticiamente al programa.
- Excel original intacto → Excel protegido → informes sintéticos con tokens → Word/PDF restaurados. Probar el recorrido general sin manifiesto y el perfil docente con manifiesto cuando se use el generador.
- Abrir de nuevo el proyecto y recuperar desde respaldo mantiene las correspondencias; una clave incorrecta, rechazo de autorización o archivo alterado falla de forma explícita y sin salida parcial presentada como válida.
- Corrección, bloqueo, supresión y eliminación no afectan personas o proyectos no seleccionados; homónimos y tokens compartidos están cubiertos. Las salidas previas y copias externas no se dan por modificadas o borradas.
- Las acciones de archivo respetan permisos y fuentes; los temporales se retiran en éxito y errores controlados. No prometer borrado físico de SSD, memoria, snapshots ni residuos tras un cierre forzoso sin evidencia.
- Pruebas Debug/Release, E2E disponible, pruebas Python pertinentes y catálogos ES/EN pasan para el commit final. CI remoto comprobado expresamente; no asumir que pasó por los resultados locales.
- Avisos de contexto y revisión humana visibles, teclado operativo, ayuda accesible, estados con texto/símbolos y revisión de Claro/Oscuro y tamaño mínimo. Documentar plataformas realmente comprobadas.
- Guías ES/EN, límites, cambios y versión corresponden al artefacto final. Nada se anuncia como certificado legalmente, anónimo o auditado integralmente sin esa evidencia.
- Copia final en Aplicaciones, apertura normal, ZIP verificado y dos últimas versiones de aplicación en Respaldos. Limpieza limitada a artefactos obsoletos identificados, sin tocar datos o claves reales.
- Git deja un punto de cierre reconocible con documentación, commit/tag y estado remoto coherentes. No publicar un binario comercial firmado/notarizado que aún no existe.

## Preparado para comercializar, pendiente de ejecutar después

- Preparar el empaquetado para identidad de firma configurable y comprobar el paquete ad hoc actual. Sin certificados no ejecutar ni dar por aprobadas firma Developer ID, notarización, stapling o Gatekeeper en un Mac limpio.
- Cuando el usuario tenga Apple Developer: firmar y notarizar, comprobar instalación/actualización y migración de acceso al llavero desde la firma ad hoc, y repetir recuperación y actualización sobre datos sintéticos.
- Concretar licencia comercial, condiciones de soporte/actualización y texto de alcance. El repositorio actual declara AGPL-3.0; conservarla durante este trabajo y revisar titularidad/dependencias antes de decidir otro modelo. No convertir el repositorio en privado ni cambiar licencias por inferencia.
- Realizar piloto institucional y revisión independiente de seguridad conforme al uso previsto antes de anunciar un producto auditado; corregir hallazgos críticos. Una prueba interna no se presenta como revisión independiente.
- Revisión jurídica del material comercial y de las obligaciones del proveedor según el servicio real prestado. No afirmar que un contrato o una alerta elimina responsabilidades propias.

## Riesgos y dependencias

| Riesgo | Tratamiento |
| --- | --- |
| Nuevos metadatos o estados rompen proyectos previos | Compatibilidad y recuperación se verifican antes de migrar; trabajar con copias sintéticas y formato versionado. |
| Eliminación incompleta o pérdida de acceso | Autenticación, selección, comprobación de cada elemento y fallos parciales visibles; clave del llavero con resultado comprobable. |
| Nombre o token compartido se confunde con una identidad | Identificación por registros y asociaciones verificadas; sin cambios masivos ambiguos. |
| Advertencias se interpretan como cumplimiento garantizado | Textos descriptivos y matriz de responsabilidades; no puntuaciones ni sellos legales. |
| Funciones nuevas exceden una jornada | Mantener el alcance acordado, registrar lo que reste y no declarar cierre antes de satisfacerlo. |
| Aún no hay cuenta/certificado Apple Developer | Cierre local separado de la distribución comercial, sin presentar firma ad hoc como notarizada. |

## Referencias jurídicas de contexto

Consultadas el 11 de diciembre de 2026. La ficha y las alertas ayudan a aplicar controles; no sustituyen el fundamento, la finalidad, el deber de cuidado ni los derechos aplicables.

- [Ley 19.628, texto vigente consultado](https://www.bcn.cl/leychile/navegar?i=141599), artículos 4 a 12.
- [Ley 21.719](https://www.bcn.cl/leychile/navegar?i=1209272), régimen futuro: protección desde el diseño, seguridad y transparencia.
- [Ley 21.855](https://www.bcn.cl/leychile/navegar?idNorma=1230520&idParte=10619184&idVersion=2026-11-23), modificación de la fecha de vigencia al 15 de octubre de 2027.

Las obligaciones de cada institución y los términos de venta deberán validarse para su caso concreto antes de afirmar conformidad jurídica de un uso.
