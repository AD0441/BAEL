# Revisión de base · 0.5.0

2026-12-10. Revisión interna de código/documentación y pruebas ejecutadas; no auditoría independiente integral. Datos exclusivamente sintéticos. Esta matriz distingue implementación y evidencia de una certificación.

| Control | Estado y evidencia | Límite pendiente |
| --- | --- | --- |
| Bóveda cifrada/autenticada | CryptoKit AES-256-GCM, clave aleatoria de 256 bits y AAD de formato/ID en VaultStore.swift; pruebas de alteración y recuperación | Sin auditoría criptográfica independiente, rotación de claves o zeroización garantizada |
| Tokens y registros | UUID aleatorios, separación de token e ID, ámbitos y colisiones comprobados por pruebas | No resolución semántica de personas entre archivos |
| Custodia de claves | Keychain login no sincronizable, claves y respaldos independientes; reapertura y recuperación sintéticas probadas | No acceso biométrico por restauración, ThisDeviceOnly ni migración Developer ID verificados |
| Exportación y privacidad | Originales de lectura, XLSX nuevo de valores, bounds ZIP/XML, confirmación, salida congelada e inspección local completa | Patrones limitados; no anonimización certificada, detección de todos los datos personales o revisión semántica |
| Archivos y fallos | Guardado atómico privado, relectura de salida antes del recibo, destinos originales/bóveda protegidos en UI y fallos de escritura probados | No transacción entre procesos adversarios ni inyección exhaustiva de fallos de disco |
| Aislamiento | App Sandbox y permisos seleccionados por panel; no entitlement de red. Flujo real de salida/informe con paneles nativos pasó | No análisis dinámico integral de comportamiento; metadatos de recientes permanecen locales visibles |
| Evidencia | JSON técnico opcional con versión, cantidades y SHA-256, sin originales/rutas/llaves. Pruebas de hash y ausencia de valores | Sin firma, historial resistente a alteraciones o certificación legal; un atacante podría cambiar archivo y JSON |
| Conservación | Bloqueo/cambio de entrada retira sesión o evidencia visible; respaldos de app limitados a dos versiones | Retención de bóvedas manual, sin expiración, borrado físico garantizado o bloqueo por inactividad |
| Entradas hostiles y dependencias | Pruebas ZIP/XML y único paquete ZIPFoundation fijado, controles previos conservados | Sin fuzzing exhaustivo ni nueva auditoría de vulnerabilidades de dependencias en este ciclo |
| Distribución | Release local firmado ad hoc; pruebas Debug/Release y controles de paquete | Developer ID, notarización, compatibilidad completa y accesibilidad integral pendientes |

La prueba completa con los archivos reales del usuario sigue pendiente de ejecución y revisión local. No se abrieron bóvedas reales ni se usaron documentos del usuario como fixtures. El procesamiento posterior por una IA es una acción externa del usuario y necesita conservar los tokens.
