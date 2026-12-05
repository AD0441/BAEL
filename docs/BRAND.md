# BAEL · marca y procedencia de familia

Fecha de consulta: 2026-12-04. Estado: marca original implementada en 0.1.0; recursos generados y bundle comprobado.

## Referencias leídas
| Fuente local, bajo la carpeta común de proyectos | Autoridad utilizada |
| --- | --- |
| NABERIUS/docs/FAMILY.md | Filosofía; serie gráfica 2026-11-01 y fotográfica 2026-11-02; presentación README. |
| NABERIUS/docs/BRAND.md | Geometría reproducible, márgenes, grosor óptico, variantes, ICNS y comprobación del bundle; registro 0.3.0. |
| NABERIUS/docs/BRAND_AUDIT.md | Comparación con METATRON, RAZIEL y PAIMON; auditoría 2026-10-29. |
| METATRON/DESIGN.md | Superficies semánticas, tipografía sistema, navegación y marca discreta. |
| NABERIUS/DESIGN.md | Densidad nativa, paneles ocultables, pie de autoría y acento Claro/Oscuro. |
| PAIMON/docs/BRAND.md | Sello propio, navy/marfil y generación reproducible. |
| VAPULA/docs/BRAND.md | Variación monocroma propia; no todos los iconos de familia usan iguales tintas. |
| RAZIEL/docs/BRAND.md | Marca propia, separación icono/acento y SF Symbols para acciones. |
| Aplicaciones_mias/ASTAROTH/PRODUCT.md y DESIGN.md | Continuidad reciente del producto nativo y trabajo verificable. |

Recursos realmente inspeccionados visualmente: NABERIUS/Resources/Brand/app-icon.png y PAIMON/Resources/Brand/PAIMON-icon.png. Referencias de baldosa oscura, márgenes generosos, sello marfil y legibilidad; las guías de VAPULA/RAZIEL se leyeron, sin afirmar inspección de todos sus iconos o pantallas.

## Contrato de Bael
Símbolo exclusivo, construcción geométrica original, extremos/uniones legibles y proporciones estables. No copiar el cubo de METATRON ni los sellos ajenos. Antes de atribuir un sello histórico de Bael, verificar fuente y licencia; esa investigación está pendiente. No reutilizar un escaneo sin verificar permisos.
Dirección inicial: icono #111B26/#E8E6D9; acento UI #234A60 claro y #82B4C4 oscuro. Adaptación óptica por tamaño, vector editable y generador Swift/Core Graphics reproducible; la geometría oficial debe tener una fuente identificable común con su representación en la interfaz.

Recursos generados en 0.1.0:
- Resources/Brand/symbol-light.svg y symbol-dark.svg; PNG transparentes equivalentes.
- Resources/Brand/app-icon.svg, app-icon.png (1024) y icon-{16,32,64,128,256,512,1024}.png.
- Resources/AppIcon.iconset y Resources/AppIcon.icns.
- script/make_brand.swift.

El sello del pie es discreto; Inicio/Acerca de pueden usarlo mayor. Iconos funcionales: SF Symbols. No usar imágenes promocionales para fijar estados o controles de la app.
Autoría literal: **Creado por Sebastián Pastén F.** Apoyo: **Apoyar en Ko-fi**, https://ko-fi.com/C0C51WQ1T0, por acción explícita sin recursos remotos al iniciar.
Filosofía literal: **Simplicidad con impacto. Concéntrate en lo que vale la pena.**
Descriptor provisional: **Reversible Data Privacy Engine**. Eslogan provisional: **Protege los datos. Recupera su contexto.** No son garantías de anonimato ni capacidades certificadas.

Portada gráfica futura 2:1: #111C27, #E8E7D7, #80AEBB; nombre/mensaje a la izquierda, sello propio a la derecha. Serie fotográfica futura: logo oficial encima del nombre y escena de privacidad documental. Registrar prompts/procedencia y distinguirla de capturas del binario. Campaña aplazada; no bloquea el motor.

## Implementación 0.1.0

El sello oficial es una construcción original de dos puertas curvas enlazadas por barras horizontales. Expresa acceso controlado y reversibilidad; no se atribuye a un sello histórico. Se consultó la ficha de [Bael de 1904](https://commons.wikimedia.org/wiki/File:The_seal_of_the_demon_Bael,.jpg), que declara dominio público en EEUU, y [la página de la edición](https://en.wikisource.org/wiki/Page:The_Book_of_the_Goetia_(Mathers-Crowley,_1904).djvu/27). Hay diferencias entre la metadata actual y el historial de esa ficha: no se reutiliza ni distribuye su raster ni se presenta la geometría propia como facsímil histórico.

Fuente de construcción: Sources/BaelCore/MarkGeometry.swift. SwiftUI consume su CGPath; el generador usa la misma geometría y su path SVG. Regenerar con `./script/make_brand.sh`; produce SVG/PNG, tamaños ópticos, iconset e ICNS. Trazos normalizados:6.2 a16 px,4.5 a32,3.8 a64 y3.4 en mayores. Baldosa874/1024, margen75, radio194; navy #111B26 y marfil #E8E6D9. No hay imagen generada por IA como fuente de icono.

El ICNS está en el bundle con CFBundleIconFile=AppIcon. docs/evidence/system-app-icon.png procede de NSWorkspace.icon(forFile:), no de una captura de Finder o Dock. Las capturas de la UI muestran el sello y su adaptación; no se afirma haber inspeccionado físicamente el Dock. No se crearon portadas promocionales en este lote.
