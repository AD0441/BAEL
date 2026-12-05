# Arquitectura de Bael 0.1.0

Monolito modular nativo, Swift 6 y macOS 14+. UI y estado de presentación en MainActor; Workspace es un actor independiente con operaciones síncronas transaccionales entre suspensiones. No hay servicios externos.

| Módulo | Responsabilidad |
| --- | --- |
| BaelCore | Celdas tipadas, reglas, tokens, registros/batches, protección y restauración, índices inmutables o por operación, CryptoKit/Keychain y persistencia atómica. MarkGeometry comparte la construcción de marca sin SwiftUI. |
| BaelFormats | Snapshot y lectura ZIP/XML acotada, generador XLSX limpio y actor Workspace que coordina bóveda y exportaciones. |
| BaelApp | SwiftUI, comandos, selección de archivos, portapapeles por acción explícita, apariencia, bloqueo, respaldo y revisión. |
| BaelBench | Ejecutable CLI para corpus sintético y mediciones reproducibles, sin UI ni Keychain. |
| BaelTests | Swift Testing de dominio, formatos, cifrado, fronteras, integridad y estado de sesión; no automatización UI con Swift Testing. |

TokenIssuer construye un índice exacto por valor tipado/categoría/scope una vez por protección. ContentRestorer valida e indexa la bóveda una vez por restauración; no reconstruye el diccionario en cada celda. Cell conserva igualdad y hash por bytes UTF-8; las reglas de texto solo consumen grafemas completos con los mismos bytes.

Cada exportación tabular crea un batch con cabeceras, reglas y sistema de fechas; Record conserva _SAFE_ID, campos retirados y valores emitidos para verificar asociación. No se unen personas por nombre. Los tokens de contenido permiten pasar de tablas a narrativas.

El sobre de bóveda versión 1 expone formato/UUID/versión y autentica esos campos como AAD. El resto del JSON queda cifrado con AES-256-GCM. Se verifica estructura, cardinalidad y presupuesto conservador antes de JSONEncoder para evitar expansión masiva de cadenas compartidas. Clave aleatoria en llavero login no sincronizable. Detalles en ADR 001 y PRIVACY.

Protección: snapshot de entrada → selección → candidato de bóveda → validar resultado exportable → cifrar/verificar → comprobar fingerprint de copia abierta → guardado atómico → devolver resultado revisable → escribir exportación a destino nuevo. Un fallo no publica resultados sin correspondencias duraderas. No existe atomicidad general entre archivos ni bloqueo entre procesos; usar una instancia por bóveda.

Cancelación: trabajo pesado comprueba cancelación; la presentación bloquea actor y vista conjuntamente antes de permitir continuar. La cancelación tras un commit puede conservar correspondencias adicionales válidas. La cancelación de una creación/apertura no permite seguir mostrando un proyecto mientras se escribe en otro.

Los scripts construyen un bundle temporal fuera del Escritorio sincronizado, firman ad hoc con App Sandbox, verifican y empaquetan en ZIP local. La acción Run de Codex llama al mismo script cuando BAEL está abierto como proyecto. No se instala automáticamente ni se crea un remoto.

## Ubicaciones 0.3.0
Workspace opera sobre la URL elegida y Session conserva ScopedFileAccess. ProjectLocations guarda bookmarks de carpeta y recientes (metadatos de proyecto) separados de las claves; Opciones comparte la preferencia con los paneles. La creación usa archivo exclusivo 0600. El traslado verifica destino y origen y cambia la sesión solo después de retirar el origen; ante fallo intenta retirar solo la nueva copia. La búsqueda de nombres anteriores no sustituye la sesión activa. El contrato criptográfico y los tokens permanecen versión1, independientes del nombre/ruta.
