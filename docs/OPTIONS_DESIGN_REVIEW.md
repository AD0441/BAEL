# Bael 0.2.0 · revisión de diseño de Opciones

2026-12-05 · Documentación Impeccable de una extensión ordinaria del sistema existente. No se cambia identidad, dirección visual ni tokens.

## 1. Disposición y alcance

**Disposición del revisor independiente `/root/bael_options_review`: ship**, sin correcciones materiales requeridas, según el handoff recibido. El veredicto se limita a Opciones y a los tres estados capturados indicados abajo; no certifica de forma integral la aplicación, traducciones, seguridad, accesibilidad o distribución.

Este informe contrasta la implementación con `DESIGN.md` y `.impeccable/design.json`, conforme al alcance documental de `impeccable/reference/document.md`. No regenera esos archivos ni convierte la ampliación en una nueva dirección visual. La comprobación propia consiste en lectura de código, documentación y capturas existentes, sin ejecutar app, builds ni pruebas.

## 2. Sistema y comportamiento observado

`Sources/BaelApp/OptionsView.swift` define una vista compartida por el destino Opciones de la sidebar y la escena nativa Settings. Reutiliza tipografía de sistema, título semibold de 26 pt, margen de 24 pt y controles de SwiftUI. La nueva superficie utiliza `ScrollView`, ancho máximo 800 pt y `Form.formStyle(.grouped)`; Settings la presenta en 560 × 640 pt. Los contornos y superficies agrupadas pertenecen al formulario nativo, sin nueva escala de radios ni sombras propias.

La sidebar mantiene `NavigationSplitView`, ancho ideal 225 pt y SF Symbols monocromos con `Brand.accent`; añade `gearshape` al quinto destino. El acento sRGB adaptativo, sello original de puertas enlazadas, autoría literal «Creado por Sebastián Pastén F.» y [apoyo Ko-fi](https://ko-fi.com/C0C51WQ1T0) continúan sin cambio de identidad. Acerca de Bael es una sección dentro de Opciones, no un panel independiente.

- **Idioma y apariencia:** preferencias `@AppStorage("language")` y `@AppStorage("appearance")`, con es/en y Sistema/Claro/Oscuro como valores internos persistentes. Los rótulos se traducen; la elección de apariencia se aplica mediante `.preferredColorScheme` tanto a Opciones como al espacio de trabajo. La persistencia está declarada en código; este informe no verifica un reinicio de la app.
- **Capacidad real:** `ProcessingLimits` proporciona 200.000 posiciones de entrada, 128 columnas y 20.000 filas incluidos encabezados. Los números visibles adoptan el formato del idioma. Se explican encabezados, celdas vacías y reserva adicional de `_SAFE_ID`; no son ajustes editables ni una promesa de rendimiento. La fuente reserva hasta 129 columnas y 220.000 posiciones de salida.
- **Privacidad y Acerca de:** texto de procesamiento local, acciones explícitas de portapapeles y recomendación de respaldo, versión 0.2.0 preliminar, filosofía de familia y pie de marca. La lectura de este texto no sustituye una auditoría del motor.
- **Localización y datos:** `L10n` selecciona catálogos es/en; `LocalizedMessage` conserva argumentos interpolados como valores opacos. Ambos catálogos contienen 266 claves únicas. El cambio de idioma afecta controles, ayuda y avisos, conservando datos, tokens e identificadores; los alias persistidos mantienen su contrato. `LocalizationTests.swift` contiene casos para argumentos, mensajes de capacidad y restauración de alias, leídos pero no ejecutados por el documentador.

## 3. Evidencia visual

| Captura válida | Estado visible y observación | Dimensión PNG |
| --- | --- | --- |
| [options-es-light.png](evidence/options-es-light.png) | Opciones en español/claro: preferencias, límites, privacidad y comienzo de Acerca de; títulos y valores alineados en formulario nativo. | 2560 × 1700 px |
| [options-en-minimum-dark.png](evidence/options-en-minimum-dark.png) | Options en inglés/oscuro con ancho mínimo configurado: idioma, apariencia, límites y privacidad legibles, sidebar de cinco destinos y pie conservados. | 1880 × 1384 px |
| [welcome-en-light.png](evidence/welcome-en-light.png) | Inicio en inglés/claro: mensaje principal, acciones y explicación traducidos; marca y datos del proyecto permanecen intactos. | 2560 × 1700 px |

Las capturas corresponden al contenido real de ventana generado con datos sintéticos por `UICapture.swift`; se inspeccionaron las tres imágenes entregadas como válidas. Los píxeles físicos no son puntos lógicos: el arnés solicita 1280 × 850 pt para claro y 940 × 640 pt para mínimo oscuro, y la geometría final puede crecer por las restricciones de la ventana.

En Opciones el contenido continúa por debajo del primer viewport. La captura oscura no muestra Acerca de y la clara no expone todo su pie interno; el scroll exterior está presente en código. No se deduce de estas imágenes un recorrido manual completo, una captura de la escena Settings ni el funcionamiento del enlace. El nombre sintético del proyecto permanece en español en el inicio inglés por tratarse de datos, no de un control sin localizar.

## 4. Drift documental registrado, sin reparación

| Fuente existente | Diferencia frente a 0.2.0 |
| --- | --- |
| `DESIGN.md`, descripción/Overview | La extracción se identifica como 0.1.0 y remite a seis capturas anteriores; no incorpora esta ampliación. |
| `DESIGN.md`, Layout | Describe Ajustes a 480 pt; Settings ahora comparte OptionsView a 560 × 640 pt. El nuevo formulario tiene ancho máximo 800 pt. |
| `DESIGN.md`, Navigation | Enumera cuatro páginas y solo apariencia en Ajustes; ahora hay un quinto destino y un control de idioma compartido. La afirmación de que no existe un panel Acerca de independiente sigue siendo compatible con una sección interna. |
| `.impeccable/design.json` | `extensions.native.implementation`, fuentes y evidencia corresponden a 0.1.0; el snippet ilustrativo de navegación describe cuatro páginas y no incluye Opciones ni localización. |

Los tokens de color, tipografía, superficies y geometría de marca comparados siguen siendo compatibles con el código actual. La falta de la nueva superficie en el snapshot documental se registra como drift de descripción/cobertura, sin modificar tokens, snippets ni archivos de referencia. Una actualización futura de DESIGN/sidecar requiere un encargo específico de refresco.

## 5. Verificación y límites de la entrega

Se leyeron AGENTS, PRODUCT, DESIGN, BRIEF, STATUS, la revisión previa y el sidecar; se contrastaron OptionsView, BaelApp, WorkspaceView, AppModel, Brand, L10n, LocalizedMessage, ProcessingLimits, catálogos y pruebas de localización. Se comprobaron por lectura las dimensiones PNG y el recuento de claves; no se ejecutó la suite ni se utilizó un detector HTML/CSS en esta app SwiftUI.

Esta entrega escribe solamente `docs/OPTIONS_DESIGN_REVIEW.md`. DESIGN y sidecar se conservan byte a byte; no se actualizan PRODUCT, README o STATUS. No se afirma cobertura de todos los menús/diálogos, todas las combinaciones de idioma/apariencia, VoiceOver, foco/teclado, contraste medido, reanudación tras reinicio ni calidad lingüística exhaustiva de los 266 mensajes. El ship atribuido al revisor mantiene el alcance puntual del apartado 1.
