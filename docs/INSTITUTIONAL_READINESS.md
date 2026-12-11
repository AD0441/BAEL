# Bael como herramienta para instituciones

[English](INSTITUTIONAL_READINESS.en.md)

Bael es una herramienta local para seudonimizar archivos y recuperar sus identificadores. Facilita controles técnicos y acciones verificables sobre los datos que administra. Una evaluación de cumplimiento de un uso concreto incluye también las decisiones y procedimientos de la institución.

| Bael facilita | La institución determina y acredita |
| --- | --- |
| Ficha cifrada de tratamiento y fecha de revisión. | Finalidad, fundamento jurídico, información a las personas y plazos/excepciones de conservación. |
| Tokens, bóveda cifrada, bloqueo, respaldo e inspección acotada. | Datos necesarios, riesgo por contexto, seguridad del equipo, usuarios y copias externas. |
| Consulta, extracto, rectificación, bloqueo y supresión seleccionados por proyecto. | Identidad del solicitante, procedencia y respuesta a la petición, y actuación en otros sistemas. |
| Inventario y eliminación comprobada de elementos seleccionados. | Inventario institucional completo, copias desconocidas, proveedores y respaldos externos. |
| Historial técnico local limitado y recibos descriptivos. | Política de evidencias y auditoría institucional. |
| Aviso de revisión humana de informes. | Exactitud de las conclusiones, atribución y decisiones sobre personas. |

El proveedor de Bael mantiene responsabilidades por el producto y por cualquier servicio real que preste. Si en el futuro recibe datos, presta soporte con acceso a ellos o aloja procesamiento, habrá que analizar ese servicio y sus obligaciones específicas. La arquitectura actual no incluye recepción de documentos, nube, telemetría ni integración automática de IA.

## Estado de preparación

La versión 0.7.0 es una candidata de cierre local. El estado final depende de las pruebas, revisión nativa y entrega registradas en [STATUS.md](STATUS.md) y [VALIDATION.md](VALIDATION.md). No debe presentarse como producto certificado jurídicamente, anónimo, auditado integralmente o notarizado si esas comprobaciones no existen.

Por decisión del usuario se aplazan Apple Developer, firma Developer ID, notarización/stapling, Gatekeeper en otro Mac y publicación comercial. El empaquetado admite una identidad configurable; la configuración predeterminada sigue siendo ad hoc. El cambio futuro de firma requiere volver a probar el acceso al llavero y la actualización/recuperación.

Antes de la venta: revisar el material contractual/comercial, concretar soporte y actualizaciones, definir los sistemas efectivamente soportados y realizar un piloto y la revisión independiente que se vaya a anunciar. El repositorio actual mantiene AGPL-3.0 y ZIPFoundation MIT. No se ha cambiado la licencia ni decidido una modalidad comercial distinta durante este cierre.

La consulta de normativa y evaluación del caso concreto corresponde a la revisión jurídica de la institución y del proveedor. Una alerta o una ficha rellenada no reemplaza esa evaluación. [Ley 19.628](https://www.bcn.cl/leychile/navegar?i=141599), [reforma 21.719](https://www.bcn.cl/leychile/navegar?i=1209272).

El uso es general. La integración docente es un ejemplo opcional; no se exige RUT, NRC, periodo ni un esquema académico para usar la herramienta.
