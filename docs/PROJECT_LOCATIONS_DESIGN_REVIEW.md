# Bael 0.3.0 · cierre de diseño de proyectos y ubicaciones

2026-12-05 · Extensión ordinaria dentro del sistema existente. Documentación conforme al alcance de `impeccable/reference/document.md`, sin nuevos tokens ni cambio de identidad.

## 1. Veredicto atribuido y alcance

**Disposición del revisor fresco `/root/bael_03_finish_review`: ship**, sin correcciones materiales requeridas, según el handoff de cierre. Su revisión cubre cinco capturas válidas, dos portadas, README ES/EN y código muestreado. El veredicto corresponde a esa muestra; no certifica integralmente la aplicación, todos los flujos de archivos, seguridad, accesibilidad o distribución. No se inspeccionó el render real de GitHub.

Este documentador leyó el contexto vigente, contrastó fuentes y documentos e inspeccionó las imágenes suministradas. No ejecutó la app, builds ni pruebas. DESIGN y su sidecar se comparan para registrar drift, sin regenerarlos ni corregirlos dentro de este encargo.

## 2. Implementación y continuidad del sistema

La ampliación permite elegir carpeta y nombre legible del archivo `.bael` al crear el proyecto, configurar una carpeta predeterminada, abrir recientes, consultar proyectos anteriores y cambiar explícitamente el nombre del archivo o su ubicación. Se mantienen `NavigationSplitView`, sidebar ideal de 225 pt, tipografía del sistema, superficies semánticas, SF Symbols y acento adaptativo. El sello original de puertas enlazadas, autoría literal «Creado por Sebastián Pastén F.» y apoyo Ko-fi permanecen en su lenguaje existente; no se añade una nueva paleta, familia tipográfica, escala de radios o sombras.

- **Crear proyecto:** la hoja explica la diferencia entre nombre del proyecto y nombre de archivo, avisa que el nombre del archivo será visible en Finder y conduce a «Elegir ubicación…». El destino se elige mediante `NSSavePanel`, con extensión `.bael`, nombre sugerido legible y carpeta inicial de la preferencia. La clave se guarda en el Llavero; la clave de recuperación corresponde al respaldo, no a la creación normal.
- **Opciones y ubicación:** la sección Proyectos y bóvedas de `OptionsView` muestra carpeta predeterminada, Elegir carpeta, acceso Finder, consulta explícita de anteriores y acciones de la bóveda abierta. El texto aclara que cambiar la carpeta predeterminada no mueve archivos existentes. Sidebar y Settings comparten la vista; conserva scroll exterior y formulario nativo agrupado.
- **Recientes y anteriores:** Inicio muestra hasta cinco recientes con nombre y fecha; `ProjectLocations` persiste hasta diez registros mediante bookmarks, sin guardar claves ni contenido de bóveda en esa lista. La consulta de anteriores examina hasta cincuenta `.bael` en la carpeta privada anterior, intenta recuperar sus nombres con el Llavero y usa el nombre de archivo como alternativa. Es una acción del usuario y no cambia la sesión por sí sola. La hoja distingue nombre y archivo y ofrece Abrir/Mostrar carpeta/Cerrar.
- **Mover o renombrar:** la acción explícita elige otro destino mediante panel nativo. El código muestreado comprueba cambios de origen, crea y verifica el destino y conserva bóveda, UUID y clave antes de retirar el archivo de origen. Recientes se actualiza con el nuevo destino. El nombre interno del proyecto no se reescribe al cambiar el nombre del archivo. Se mantienen tokens y correspondencias; no hay una migración automática de archivos reales.

Nombres, rutas y metadatos de recientes son visibles en estas superficies; el cifrado de contenidos no los vuelve secretos. Los nombres sintéticos y la ruta ilustrativa que permanecen en español dentro de la UI inglesa son datos conservados, no controles que deban traducirse.

## 3. Evidencia visual y presentación pública

Las copias públicas siguientes conservan exactamente los datos de imagen de las cinco capturas de `.impeccable/review/0.3/`; las copias públicas incluyen además metadatos de procedencia. Los enlaces no dependen de la carpeta privada de revisión.

| Evidencia pública | Estado y observación | PNG |
| --- | --- | --- |
| [Opciones ES/claro](evidence/options-0.3-es-light.png) | Preferencias y sección Proyectos y bóvedas; carpeta ilustrativa, consulta de anteriores y cambio explícito de nombre/ubicación. | 2560 × 1700 px |
| [Opciones EN/oscuro mínimo](evidence/options-0.3-en-minimum-dark.png) | Controles y avisos en inglés, ruta y archivo conservados como datos; contenido adicional accesible por scroll según el código. | 1880 × 1384 px |
| [Inicio con recientes EN/claro](evidence/projects-0.3-en-light.png) | Dos proyectos ficticios con fechas, enlaces de apertura y consulta de anteriores; jerarquía y marca existentes. | 2560 × 1700 px |
| [Crear proyecto ES](evidence/new-project-0.3-es.png) | Explicación de ubicación, nombre visible y Llavero; campo nativo y acción Elegir ubicación. | 900 × 530 px |
| [Proyectos anteriores ES](evidence/earlier-projects-0.3-es.png) | Lista sintética con nombre legible, archivo, acción Abrir y controles de carpeta/cierre. | 1200 × 874 px |

Son capturas de contenido real con fixtures sintéticos, no evidencia de todos los estados de los paneles Finder/guardar. Las hojas válidas usan superficie semántica opaca; las primeras versiones transparentes descartadas no se usan como evidencia. Las dimensiones PNG son píxeles físicos y no deben confundirse con puntos lógicos o tamaños mínimos exactos de ventana.

[README español](../README.md) y [README inglés](../README.en.md) mantienen la presentación de familia: cabecera/icono, mensaje principal, enlaces de idioma, portada, descripción de alcance, capturas reales y guías. La revisión documental comprobó referencias locales y contenido fuente, sin simular ni afirmar render de GitHub.

Las [portadas española](assets/promo/photographic-cover.png) e [inglesa](assets/promo/photographic-cover.en.png) son composiciones promocionales generadas con IA: ambiente de escritorio, icono y recreación de la interfaz. No son fotografías de una instalación ni capturas literales. La variante inglesa traduce textos promocionales y conserva la pantalla recreada en español, como declara su [procedencia](assets/promo/photographic-cover.md). Los README distinguen la portada de las capturas reales de «En uso». Su función promocional no añade capacidades ni tokens al sistema de la app.

## 4. Drift actual de DESIGN y sidecar, sin reparación

| Fuente | Descripción desactualizada frente a 0.3.0 |
| --- | --- |
| `DESIGN.md`, descripción/Overview/evidencia | Sigue identificado como extracción 0.1.0, con seis capturas antiguas; no incorpora Opciones bilingües, ubicaciones, recientes o consulta de anteriores. |
| `DESIGN.md`, Layout/Navigation | Ajustes figura a 480 pt y se enumeran cuatro destinos. Settings ahora comparte OptionsView a 560 × 640 pt, con ancho máximo de contenido 800 pt; la sidebar tiene cinco destinos. |
| `DESIGN.md`, componentes | No describe el segundo paso nativo de ubicación al crear, la lista de recientes, la hoja de anteriores ni los controles de carpeta/traslado. Acerca de sigue siendo sección interna, compatible con que no exista un panel independiente. |
| `.impeccable/design.json` | Metadatos, fuentes y evidencia permanecen en 0.1.0; el snippet ilustrativo de navegación tiene cuatro destinos. No registra OptionsView/ProjectLocations ni los nuevos estados. |

Los tokens comparados siguen siendo compatibles con la marca y controles observados. Estas diferencias son drift de descripción y cobertura, no autorización para reparar ni sustituir el sistema. Ambos archivos se conservan byte a byte en esta entrega. Las portadas promocionales no se convierten en especificación de la interfaz.

## 5. Validación registrada y límites del cierre

El agente principal y [VALIDATION](VALIDATION.md) registran 45 pruebas en 15 suites en Debug y Release; el handoff registra además tres pruebas del instalador. Se consignan como resultados aportados, no ejecutados nuevamente por este documentador.

El [ciclo externo 0.3](evidence/external-project-cycle-0.3.json), leído aquí, contiene cinco valores verdaderos: `bookmarkResolvedAfterRelaunch`, `commitAfterRelaunch`, `renamedAndReopened`, `restoration` y `syntheticFilesAndKeyRemoved`. Según VALIDATION, se obtuvo con el bundle Debug real dentro de App Sandbox en dos lanzamientos y carpeta externa elegida mediante panel nativo. Comprueba ese recorrido sintético de acceso persistente, restauración, nuevo guardado, cambio de nombre y reapertura, con limpieza propia. No demuestra todos los proveedores de archivos, pérdidas de permisos, fallos de disco, conflictos multiproceso o recuperación de claves.

El cierre no comprende VoiceOver/teclado completos, contraste medido, todas las combinaciones de idioma/apariencia, todas las hojas y errores ni validación directa en cada versión de macOS. Firma ad hoc y controles locales no equivalen a Developer ID/notarización o auditoría integral de seguridad. El flujo DOCX/PDF por lotes permanece como propuesta documentada y no está implementado.

Único archivo escrito por este encargo: `docs/PROJECT_LOCATIONS_DESIGN_REVIEW.md`. No se modifican DESIGN, sidecar, código, identidad ni otras guías. El ship atribuido conserva el alcance puntual del apartado 1.

Después de incrustar procedencia en las copias públicas, se comprobó que los chunks de contenido de imagen (IHDR/IDAT y paleta/transparencia si existen) coinciden con los originales revisados; la diferencia es solo metadatos de procedencia.
