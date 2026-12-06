# Revisión de presentación con clientes ficticios

Fecha: 2026-12-06. Extensión editorial de Bael 0.4.0.

## Alcance

Registro del reemplazo autorizado de las imágenes de presentación y sus ejemplos públicos en los [README español](../README.md) e [inglés](../README.en.md). El alcance comprende las dos portadas promocionales y ocho capturas nativas con fixtures comerciales ficticios. No establece un rediseño, una identidad nueva ni cambios de comportamiento productivo.

## Herencia visual

Se conserva la dirección «Simplicidad con impacto» de [DESIGN.md](../DESIGN.md), los compromisos de [PRODUCT.md](../PRODUCT.md) y el [contrato de esta superficie](../.impeccable/surfaces/readme-md.md). La inspección muestra continuidad del sello original de Bael, la familia petróleo/azul profundo y marfil, la escena cálida de escritorio y portátil y la jerarquía tipográfica de las portadas. Las capturas mantienen superficies, controles, navegación y tipografía nativos de macOS.

La composición fotográfica pertenece a esta presentación editorial; no se convierte en regla para las ventanas de la aplicación. La regla heredada **The Native Surface Rule** mantiene su alcance: el acento de marca no sustituye las superficies y estados semánticos de macOS. No se añaden tokens, componentes, escalas ni prohibiciones al sistema.

## Evidencia inspeccionada

Se leyeron PRODUCT.md, DESIGN.md, `.impeccable/design.json`, el contrato de superficie, ambos README y las dos notas de procedencia. Se inspeccionaron visualmente las [portadas española](assets/promo/photographic-cover.png) e [inglesa](assets/promo/photographic-cover.en.png), junto con la hoja de contacto local `/private/tmp/bael-client-captures.png`, que reúne:

- `new-project-es.png`, `projects-es-light.png` y `welcome-en-light.png`.
- `options-es-light.png` y `options-en-minimum-dark.png`.
- `protect-light.png`, `reports-es-light.png` y `reports-en-minimum-dark.png`.

Las ocho imágenes se encuentran en [clients-0.4](assets/screenshots/clients-0.4/README.md). Su procedencia declara capturas reales del contenido de ventana mediante `DEBUG --capture-ui`, con datos y estados sintéticos; no documentos ni bóvedas de clientes. La pantalla del portátil es una recreación promocional basada en `protect-light.png`, según la [procedencia de las portadas](assets/promo/photographic-cover.md). Los README distinguen las composiciones generadas con IA de las capturas nativas.

Los proyectos visibles utilizan el ejemplo comercial y ya no muestran «Encuesta docente». Bruma Comercial, Clara Modelo y Tomás Ejemplo se identifican expresamente como ficticios; los correos usan `example.invalid`. La portada inglesa conserva la pantalla de la app en español, circunstancia declarada en su procedencia.

## Veredicto

**Apto para incorporar esta extensión editorial (ship).** El revisor independiente de acabado emitió el mismo veredicto, sin correcciones materiales pendientes dentro del alcance. La documentación e imágenes inspeccionadas son coherentes con el mundo visual heredado y explicitan el carácter ficticio de los ejemplos y la diferencia entre promoción y captura real.

Esta pasada escribe únicamente este registro. DESIGN.md y `.impeccable/design.json` se preservan byte a byte; las evidencias históricas no se sustituyen ni se reinterpretan como capturas de la versión actual.

## Límites y deriva no canonizada

La revisión se limita a los archivos locales y su inspección visual. No valida el renderizado real de GitHub, navegación por teclado, VoiceOver, contraste medido, accesibilidad integral, backend, seguridad, rendimiento ni distribución. Tampoco reejecuta las pruebas funcionales citadas por los README ni acredita publicación, CI o disponibilidad de enlaces externos.

El sistema registrado continúa describiendo la extracción preliminar 0.1.0 y una navegación de cuatro páginas; las capturas 0.4.0 incluyen Informes y Opciones. Esa antigüedad documental preexistente se deja explícita, sin actualizar el contrato global en una tarea editorial. La pantalla española de la portada inglesa tampoco se promueve como norma de localización. No se detectaron defectos visuales materiales que deban canonizarse o repararse para este alcance.
