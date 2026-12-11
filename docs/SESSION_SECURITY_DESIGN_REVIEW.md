# Bael 0.6.0 · cierre de diseño de seguridad de sesión

2026-12-10 · Extensión ordinaria de las superficies nativas existentes. Handoff documental conforme a `impeccable/reference/document.md`; se conserva el sistema visual y no se regeneran sus archivos globales.

## 1. Veredicto atribuido y alcance

**SHIP**, según el handoff del revisor de cierre `/root/bael_security_finish_review`, acotado a los cuatro estados suministrados: seguridad ES/claro, seguridad EN/oscuro a anchura mínima, conservación ES/claro y bóveda bloqueada EN/oscuro a anchura mínima. El revisor no exigió correcciones materiales. Este veredicto cubre esa muestra visual y el código consultado; no certifica toda la aplicación ni una auditoría integral de accesibilidad o seguridad.

Este documentador leyó PRODUCT, DESIGN, BRIEF, STATUS, el contrato de seguridad y el brief de superficie; contrastó `OptionsView.swift`, `SessionSecurity.swift`, los tramos pertinentes de `AppModel.swift` y `SecurityCapture.swift`; e inspeccionó directamente los cuatro PNG públicos. No ejecutó builds, la app ni pruebas, y no consultó archivos privados de ejecución. Los resultados de autorización y temporizador que se describen abajo proceden de los JSON sintéticos suministrados.

## 2. Continuidad y comportamiento de la superficie

Opciones conserva el `ScrollView` exterior y el `Form` agrupado nativo. Las nuevas secciones siguen a Proyectos y bóvedas, con tipografía del sistema, superficies semánticas, divisores y controles de macOS. El contenido mantiene ancho máximo de 800 pt y margen de 24 pt en el código. Sidebar, barra de estado, SF Symbols, acento petróleo adaptativo, sello original, autoría literal «Creado por Sebastián Pastén F.» y enlace Ko-fi permanecen en las capturas. No se incorpora una nueva paleta, geometría de controles, sombra o composición de dashboard.

Seguridad de la sesión reúne el plazo de inactividad y una explicación de la autorización del sistema. El selector muestra 5 min en las imágenes; el código ofrece 1/5/15/30 min, con 5 min por defecto. La ayuda identifica teclado, clic y desplazamiento dentro de Bael, advierte que una operación larga puede cancelarse y que los archivos ya guardados permanecen en su destino. La actividad se observa con un monitor local de eventos y un reloj monotónico; el temporizador comprueba el plazo cada cinco segundos. El progreso de trabajo no equivale a actividad del usuario.

La autorización se presenta como una condición de restauración de texto/tablas, lote, creación e importación de respaldo. El texto explica una autorización por lote y la elección de Touch ID, Apple Watch o contraseña según lo que ofrezca macOS. La implementación utiliza un contexto nuevo de `LocalAuthentication` por acción con `deviceOwnerAuthentication`, comprueba cancelación y revisión de sesión antes y después de la suspensión, e invalida el contexto al cancelar. Bael no introduce un formulario propio para recibir la contraseña. La interfaz de autenticación de macOS no está capturada y las imágenes no muestran credenciales.

Conservación y recientes muestra el plazo de revisión, el número de proyectos pendientes, un disclosure y la acción para olvidar el historial. El selector ofrece 30/90/180/365 días y las imágenes muestran 90 días y un proyecto pendiente. La explicación delimita el aviso a la última apertura de los diez recientes; no representa edad de datos ni inventario completo de bóvedas. El disclosure está **colapsado** en las capturas: el nombre del proyecto sintético no se afirma como visualmente inspeccionado dentro de su lista desplegada.

`forgetRecentHistory()` declara un `NSAlert` con confirmación «Olvidar historial» y alternativa «Cancelar» antes de retirar nombres y accesos de Recientes; explica que bóvedas, claves y respaldos se conservan. Esta confirmación se comprobó **solo en el código** y no figura en las imágenes. No se verificó aquí su interacción real.

La vista bloqueada mantiene texto y símbolo de estado, «Unlock», «Open another vault…» y recuperación de respaldo; la barra inferior explica el bloqueo por inactividad y cómo continuar. No presenta contenido restaurado en la muestra. El alcance declarado no incluye borrado físico de memoria, portapapeles o copias exportadas.

Después de la revisión se añadió únicamente `remember(summary.url)` al desbloquear para actualizar correctamente la fecha de apertura de recientes. El cambio afecta a la exactitud del aviso de conservación y no modifica el render revisado.

## 3. Evidencia visual y procedencia

Las cuatro imágenes son capturas reales del contenido de ventana con fixtures sintéticos, producidas por el recorrido Debug de `SecurityCapture.swift`; no son recreaciones promocionales. El recorrido prepara una bóveda de ejemplo y un reciente ficticio de 110 días, cambia idioma/apariencia y desplaza el formulario antes de capturar. La barra inferior identifica los datos ficticios en los estados de Opciones.

| Imagen inspeccionada | Estado y contenido visible | PNG físico | Contenido observado |
| --- | --- | --- | --- |
| [Seguridad ES/claro](evidence/security-0.6/security-es-light.png) | Seguridad completa y conservación; 5 min, autorización explicada, 90 días, un pendiente y acción de olvidar. Formulario desplazado. | 2560 × 1700 px | 1280 × 850 pt |
| [Seguridad EN/oscuro](evidence/security-0.6/security-en-dark.png) | Seguridad completa y comienzo de conservación; las filas inferiores continúan fuera del viewport y son alcanzables por scroll. | 1880 × 1384 px | 940 × 692 pt |
| [Conservación ES/claro](evidence/security-0.6/retention-es-light.png) | Conservación completa, disclosure colapsado y acción de olvidar; debajo siguen capacidad y privacidad. Formulario desplazado más abajo. | 2560 × 1700 px | 1280 × 850 pt |
| [Bloqueada EN/oscuro](evidence/security-0.6/locked-en-dark.png) | Estado bloqueado con acciones de continuidad y aviso inferior de inactividad. | 1880 × 1384 px | 940 × 692 pt |

El script solicita 940 × 640 pt para las capturas inglesas, pero el contenido efectivamente observado es 940 × 692 pt. Por tanto, la evidencia acredita la anchura mínima y ese alto real; **no acredita un viewport exacto de 940 × 640 pt**. La continuidad del formulario por scroll es parte del diseño heredado: no se exige que todas sus secciones entren simultáneamente en la primera vista. Las capturas corresponden al contenido y no documentan barra de título, menús o paneles de autorización del sistema.

## 4. Evidencia funcional suministrada y límites

[native-authorization.json](evidence/security-0.6/native-authorization.json) registra `nativePolicyAvailable=true`, `systemApprovedSyntheticRestore=true` y `noCredentialsCaptured=true`. En el código del recorrido, el segundo valor compara la salida con el original sintético tras solicitar la restauración por el flujo normal del modelo. Es evidencia de una restauración sintética autorizada por el sistema en ese recorrido; no identifica si se empleó Touch ID, Apple Watch o contraseña, ni acredita disponibilidad de un hardware concreto.

El mismo JSON registra `cancelOrFailureLeftNoOutput=false`. Es coherente con la restauración aprobada, que dejó salida; **no es una validación negativa de cancelación o rechazo**, ni debe contarse como tal. Este cierre tampoco atribuye cobertura de todos los errores de autenticación a ese archivo.

[native-timer.json](evidence/security-0.6/native-timer.json) registra `realTimerLocked=true`, `visibleResultCleared=true` e `idleDeadlineSimulated=true`. El recorrido sitúa la última actividad antes del plazo y espera seis segundos para que actúe el temporizador real. Comprueba ese bloqueo y retirada de salida con una fecha de actividad simulada; **no equivale a esperar cinco minutos de inactividad real**.

El cierre visual no comprende VoiceOver, recorrido completo de teclado/foco, contraste medido, todas las combinaciones de idioma/apariencia, todas las alertas, fallos de disco o carreras de concurrencia. Tampoco constituye auditoría criptográfica, de seguridad integral o de distribución. No se añadieron promesas de anonimización ni de borrado garantizado.

## 5. Drift registrado, sin reparación

El handoff registra que la herramienta no reconoce el campo existente `macosPlatform`. Se conserva como limitación de compatibilidad del contexto: no se relabela la plataforma ni se corrige la configuración. El detector nativo se omitió; no se presenta como ejecutado ni superado.

`DESIGN.md` y `.impeccable/design.json` siguen describiendo la extracción histórica 0.1.0 y sus seis capturas. DESIGN conserva cuatro destinos en su descripción de navegación y Ajustes a 480 pt; la superficie actual muestra seis destinos y `OptionsView` usa contenido de hasta 800 pt. El sidecar conserva fuentes, metadatos y evidencia históricos y sus snippets HTML/CSS son ilustraciones, no render nativo ni validación funcional. Ninguno documenta todavía estas secciones de seguridad/conservación ni los cuatro estados 0.6.0.

Se registra drift de cobertura y descripción, manteniendo los valores globales y la identidad existentes. Este encargo escribe únicamente `docs/SESSION_SECURITY_DESIGN_REVIEW.md`; no regenera ni repara DESIGN, sidecar, plataforma o fuentes.

| Archivo global conservado | SHA-256 antes y después |
| --- | --- |
| `DESIGN.md` | `4834f5044b79d1402fc85188bec43dac5be7e25d2b4f1a77145b1f6796a65220` |
| `.impeccable/design.json` | `941744de084a9a264e22034fc4419ad5c189b8c15e313e010e04b13c8220b19c` |
