# BAEL · encargo adaptado y aceptación

Fecha: 2026-12-04. Fuentes: chat «Crear programa de seudonimización reversible» y texto de ASTAROTH adjunto por el usuario. Este documento adapta propósito y entregas; DESIGN.md y BRAND.md concentran la identidad visual. La base documental se preparó primero; el usuario autorizó después comenzar la aplicación. La versión local 0.1.0 implementa el recorrido inicial; el estado y aceptación comprobados se registran en STATUS.md y VALIDATION.md. El resto permanece como hoja de ruta.

## 1. Ubicación y continuidad
Proyecto independiente en BAEL/, junto a METATRON, NABERIUS, PAIMON, VAPULA y RAZIEL. Nombre visible Bael, carpeta BAEL. Leer siempre el estado existente antes de escribir. Referencias en modo de solo lectura, con código, datos, marca y futuro repositorio propios.

## 2. Propósito
Preparar datos académicos, administrativos o de investigación para análisis externos y reincorporar después sus identificadores. Dos mecanismos complementarios: ID persistente por registro y token por contenido. Excel es el primer adaptador, no el núcleo del motor.
Ejemplo sintético: «Persona de prueba» → token opaco de persona → informe externo que conserva el token → restauración local del nombre. Un token repetido debe restaurarse en todas sus apariciones exactas.
No enviar datos automáticamente a ChatGPT ni integrar un servicio externo para completar el flujo.

## 3. Método de trabajo
Requisitos y aceptación antes del código; modelos y decisiones pequeñas; lotes funcionales verificables; pruebas proporcionales al riesgo; evidencia fechada y estado actualizado. Aplicar las skills seleccionadas de SwiftUI, Swift Testing, Swift, concurrencia, rendimiento Apple Silicon, macOS y diseño según cada lote. GitHub sirve para investigación de componentes y, solo con autorización específica, publicación. Craft Anything no exige reconstruir software ajeno ni iniciar un constructor adicional.
Comprobar el toolchain instalado antes de fijar versiones o usar APIs recientes. Preferencia inicial Swift 6, SwiftUI y macOS 14+, sin elevar el mínimo por funciones futuras.

## 4. Primera versión funcional prevista
- Proyecto local persistente con bóveda cifrada y separación entre material protegido y correspondencias privadas.
- Importación XLSX y texto UTF-8; copiar/pegar solo por acción explícita. Sin vigilancia automática del portapapeles.
- Selección de hojas, encabezados y tratamientos por columna. Conservar, tokenizar o suprimir del archivo compartible guardando el original en bóveda.
- Tokens para persona, RUT, correo, organización, dirección, teléfono, valor y fragmento. UUID/aleatoriedad criptográfica con control de colisiones; esquema definitivo versionado.
- ID de registro (_SAFE_ID como nombre inicial, con detección de columna preexistente), separado del ID de entidad cuando el usuario configure una entidad. No inferir que dos personas son la misma por compartir nombre.
- Diccionario estable dentro del proyecto, con alcance explícito por categoría/campo; distintos proyectos no comparten correspondencias por defecto.
- Sugerencias locales de RUT, correo y teléfono mediante reglas comprobables; elección manual siempre disponible. Nombres y texto libre sin promesa de detección completa.
- Exportación XLSX nuevo y limpio con valores/tokens autorizados; nunca una copia del ZIP original con celdas tapadas. Texto protegido exportable y copiable.
- Restauración tabular por ID incluso tras ordenar, filtrar o añadir columnas; restauración narrativa por tokens exactos, en cualquier orden, y selectiva por categoría.
- Vista previa de cambios e incidencias, instrucciones copiables para conservar tokens, progreso, cancelación y manejo de errores.
- Respaldo cifrado y política explícita de recuperación de claves; no asumir que Keychain en otro Mac recuperará automáticamente una bóveda.

## 5. Contrato de restauración
No depender del número de fila. No reemplazar prefijos o subcadenas por aproximación. Reconocer tokens originales reservados en la entrada y evitar confundirlos con tokens emitidos. No reinterpretar recursivamente un original restaurado que tenga apariencia de token.
ID perdido: no recuperar columnas para ese registro automáticamente. ID duplicado o asociación incompatible: incidencia visible y política explícita; nunca decidir por la primera coincidencia. Una fila nueva sin ID no recibe datos de otra.
Token alterado/desconocido: conservarlo, señalarlo y permitir revisión. La ausencia de una referencia en un resumen no permite reconstruir asociaciones eliminadas por la IA. Una selección parcial de categorías debe conservar las demás protegidas.
Distinguir valor vacío, celda ausente, texto, número, fecha y error. Normalizar solo para detección/correspondencia bajo una regla declarada; la bóveda conserva el valor exacto necesario para recuperación.
La selección de columnas protege las columnas elegidas; no garantiza eliminar menciones equivalentes en todas las celdas libres. Informar el alcance y las incidencias restantes antes de exportar.

## 6. Seguridad desde el MVP
Claves en Keychain, cifrado autenticado con CryptoKit y esquema versionado. No inventar criptografía ni derivar tokens de un hash público del RUT. La estabilidad del diccionario no exige que tokens nuevos sean deterministas.
Confirmar la persistencia de correspondencias antes de entregar una exportación. Una cancelación o fallo deja un estado consistente, sin marcar la operación como completada. Cifrados, claves, originales y logs sensibles fuera de Git. Datos de ejecución privados en ubicación elegida o Application Support; no almacenar datos personales junto al código del Escritorio sincronizado.
Limitar tamaño comprimido/descomprimido, entradas, XML, celdas, cadenas, memoria y tiempo. Rechazar traversal y estructuras malformadas; desactivar entidades externas y nunca ejecutar macros, fórmulas, vínculos o conexiones.
No llevar al archivo compartible hojas ocultas, comentarios, propiedades personales, cachés, objetos, imágenes, conexiones o relaciones del original. La política inicial exporta una estructura nueva de datos aprobados; informa lo que se descarta.
Fórmulas y valores cacheados pueden revelar datos o estar obsoletos: no calcular fórmulas ni asumir fiables sus cachés. Política explícita de bloqueo/conversión revisada por el usuario; escribir texto como texto, sin activación de fórmulas. CSV posterior requiere neutralización específica.
No presentar seudonimización como anonimización; mantener visible el riesgo de identificación por contexto y combinaciones de campos conservados. Datos restaurados vuelven a ser sensibles.

## 7. Identidad y experiencia
Aplicar DESIGN.md. Sello exclusivo de Bael, recursos vectoriales editables y generador reproducible; variantes claras/oscuras, maestro 1024, iconset e ICNS. Verificar procedencia histórica antes de atribuirla. Tipografía sistema, controles nativos, SF Symbols, teclado, Claro/Oscuro/Sistema, español inicial y foco correcto. Autoría y Ko-fi de familia. Material promocional posterior, separado de capturas reales.
No incluir herramientas forenses, índices de similitud ni genealogía documental de ASTAROTH en este proyecto.

## 8. Aceptación del MVP
| ID | Capacidad | Resultado verificable |
| --- | --- | --- |
| B-01 | Integridad | Hash del original intacto tras proteger/restaurar; adquisición estable o fallo explícito. |
| B-02 | Identificadores | Tokens opacos sin colisiones; IDs estables y separados por proyecto; ambigüedades de entidad no se fusionan. |
| B-03 | Excel protegido | Archivo XLSX nuevo con solo hojas/campos autorizados; prueba de ausencia de marcadores sintéticos en todas las partes exportadas. |
| B-04 | Restauración de tabla | Recuperación correcta con filas reordenadas/filtradas y columnas nuevas; ID ausente/duplicado produce incidencia. |
| B-05 | Excel a texto | Tokens de un XLSX se restauran en un texto narrativo reordenado con repeticiones, sin necesitar el formato original. |
| B-06 | Selección | Restaurar nombres conserva protegidos los RUT cuando así se elige. |
| B-07 | Errores de token | Alteraciones, tokens ajenos y entradas con sintaxis reservada no generan sustituciones incorrectas ni recursivas. |
| B-08 | Bóveda | Reapertura válida y respaldo verificado; clave incorrecta o bytes alterados fallan sin producir correspondencias parciales. |
| B-09 | Consistencia | Cancelación, guardado interrumpido y exportación fallida no corrompen la bóveda ni anuncian éxito. |
| B-10 | Entradas hostiles | Límites, ZIP/XML inseguros y contenido activo rechazados sin lecturas externas ni red. |
| B-11 | App y marca | Bundle real con icono propio, estados críticos y recorrido de teclado comprobados en Claro/Oscuro. |
| B-12 | Evidencia | Build y pruebas ejecutadas documentadas; memoria/tiempos con entorno y corpus; límites visibles. |

Pruebas unitarias/integración nuevas con Swift Testing; XCTest solo cuando se necesite automatización UI o métricas específicas. Fixtures exclusivamente sintéticos, con resultados esperados independientes y casos de Unicode, vacíos, homónimos, duplicados y múltiples hojas. No afirmar auditoría de seguridad integral por superar estos controles.

## 9. Etapas
0. Fundamentos: encargo, familia, requisitos, arquitectura, viabilidad, selección de bibliotecas y formato de bóveda. El primer hito resolvió la base documental; su continuación implementa la versión inicial.
1. Motor de texto + bóveda: tokens, restauración exacta/selectiva y pruebas de integridad antes de exportaciones reales.
2. XLSX: importación acotada, tratamientos, ID de registro, exportación limpia y restauración tabular.
3. App: recorrido completo con marca funcional, permisos, teclado, ayuda y respaldo; el MVP termina al verificar B-01 a B-12.
4. Ampliaciones propuestas: CSV/JSON, DOCX, PDF/OCR, entidades entre archivos, reglas avanzadas y generalización con política de recuperación propia. Sin implementación automática de toda la lista.

## 10. Construcción y distribución
SwiftPM reproducible. Entradas previstas: script/test.sh y script/build_and_run.sh [--build-only], con bundle .app para interfaz SwiftUI. Preparar Run de Codex solo tras crear el script. --build-only compila/empaqueta sin instalar; apertura de desarrollo sin sustituir instalaciones existentes. App Sandbox y accesos seleccionados/bookmarks cuando correspondan; verificar capacidades en el paquete, no darlas por alcanzadas en documentación.
No crear remoto, push, releases o distribución por autorización de otros proyectos. Firma ad hoc no equivale a Developer ID/notarización ni aceptación en Mac App Store. Portadas y campaña posteriores al producto verificable.
