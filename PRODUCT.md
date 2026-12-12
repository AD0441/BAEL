# BAEL
<!-- impeccable:product-schema 1 -->

## Platform
macos

## Stack
Swift 6, SwiftUI, Foundation/XMLParser, CryptoKit, Keychain y ZIPFoundation MIT 0.9.21. macOS 14+. SwiftPM; scripts usan SDK 26.5 disponible con CLT Swift 6.4.2. Bóveda JSON completa cifrada con AES-256-GCM; no SQLite ni dependencias Office externas.

## Users
Personas y organizaciones de cualquier sector que necesitan compartir datos protegidos y recuperar sus identificadores localmente. Clientes, proveedores, personal, investigación y docencia son ejemplos; Bael no exige un esquema académico.

## Product Purpose
Crear proyecto → importar Excel o texto → seleccionar tratamientos → revisar → exportar contenido protegido → analizar externamente → restaurar tablas o texto usando la bóveda correcta.

## Capabilities and Constraints
Versión 0.7.0/build11: gestión cifrada por proyecto, acciones controladas sobre datos e inventario, con ciclo nativo completado y entrega local verificada. Mantiene: XLSX y texto UTF-8/portapapeles por acción explícita. ID por registro, tokens de contenido, bóveda cifrada, restauración selectiva, revisión de incidencias y exportación limpia. Procesamiento local offline sin IA, cuentas, red ni telemetría. El análisis externo es una acción del usuario fuera de Bael. App local compilada, firmada ad hoc y comprobada dentro de App Sandbox. Cobertura y límites en docs/VALIDATION.md; no equivale a notarización o auditoría de seguridad integral.

## Brand Commitments
Familia METATRON/NABERIUS/PAIMON/VAPULA/RAZIEL y continuidad con ASTAROTH. Superficies semánticas, acento petróleo adaptativo, icono azul profundo/marfil y sello geométrico exclusivo. Autoría: Creado por Sebastián Pastén F. Apoyo voluntario Ko-fi C0C51WQ1T0.
Descriptor provisional: Reversible Data Privacy Engine. Eslogan provisional: Protege los datos. Recupera su contexto.

## Evidence on Hand
Chat de referencia leído completo (dos turnos, sin adjuntos), encargo ASTAROTH aportado por el usuario y guías locales de familia leídas el 2026-12-04. Iconos PNG reales de NABERIUS y PAIMON inspeccionados. Procedencia en docs/BRAND.md. Pruebas Debug/Release, integración de bóveda y capturas de ventana real en docs/evidence.

## Product Principles
Control local, recuperación por identidad persistente, tratamientos explícitos, revisión antes de exportar, cobertura visible y eficiencia medida en Apple Silicon, incluido M1 con 8 GB cuando se disponga de ese hardware.

## Accessibility & Inclusion
Teclado, foco y controles nativos; Claro/Oscuro/Sistema; español e inglés con selección persistente en Opciones; etiquetas e iconos además de color; respeto de contraste y movimiento reducido.

## Options Extension 0.2.0
Opciones en la navegación y Settings nativo comparten idioma y apariencia. Muestra capacidad y privacidad, autoría y Ko-fi con el sistema visual heredado. Catálogos de interfaz/mensajes en español e inglés; datos, tokens y alias de intercambio permanecen estables. Entrada XLSX de 200.000 posiciones y salida de 220.000 con IDs, sujetas a los demás límites.

## Project Locations Extension 0.3.0
Al crear un proyecto se eligen la ubicación y el nombre legible del archivo .bael. Opciones concentra carpeta predeterminada, acceso Finder y cambio explícito de ubicación. Inicio muestra recientes y una consulta explícita de proyectos anteriores. No se trasladan archivos del usuario automáticamente. Los permisos elegidos persisten con bookmarks de macOS y se mantiene acceso durante la sesión de bóveda. Nombres/rutas de proyectos y metadatos de recientes son visibles; contenidos y correspondencias permanecen cifrados. Las claves siguen en Llavero, sin cambios al mover una bóveda. Portadas promocionales ES/EN siguen la familia y se distinguen de las capturas reales.


## Batch Reports Extension 0.4.0
Informes por lotes con perfil compartible de esquema, adaptación del generador docente separado y manifiesto tokenizado. Restauración DOCX local por carpeta con comprobación de bóveda, hash e identidades declaradas contra registros, sin sobrescritura. PDF posterior mediante macOS AppKit/TextKit, imágenes PNG/JPEG en línea y comprobación de cobertura textual; no promete composición Office idéntica. Resumen local sensible e incidencias por documento, cancelación cooperativa. Guía y límites en docs/BATCH_REPORTS.md; evidencia sintética en docs/evidence/batch-0.4.


## AI Word Correction 0.4.1
Generic AI-created DOCX folders restore exact tokens using the open vault without requiring an external manifest, teacher schema or identity fields. Existing manifest validation stays strict when present. Local snapshots detect changed files; unknown and zero-token documents are not exported. Subfolders and tokenized filenames are supported; PDF is generated after Word restoration. UI and copied AI instructions explain the complete workflow in ES/EN.


## Export Inspection Extension 0.5.0
Protection produces frozen, fully inspected TXT/XLSX bytes after vault persistence. Local pattern counts cover email, formatted Chilean RUT and Chilean mobiles; names/sensitive/indirect identifiers are not classified. Native output view shows treatments and limitations before manual review. Successful verified file saves or clipboard delivery enable an optional unsigned technical JSON report with counts and output hash, without original values, names, paths, tokens or keys. No risk score, compliance engine or vault schema change.

## Session Security and Approved A Layout 0.6.0

The user selected image mockup A, preserving its table/inspector topology with semantic red issues, yellow precautions, green scoped checks and native question-mark help. No color certifies anonymity. Context help covers treatments, exact token grammar, _SAFE_ID, review, vault location and recovery. Categorized Options retains ES/EN and native appearance. Inactivity locking defaults to five minutes (choices 1/5/15/30); fresh system device-owner authorization protects restoration, batches and backup create/import. A batch requests authorization once. Recent metadata reminders use the last opening of up to ten recents; confirmed forgetting never deletes vaults, keys or backups. No vault format, encryption or Keychain ACL migration.


## Project management extension 0.7.0

Treatment declarations, project review date, bounded file inventory and operation history remain encrypted inside the vault. Exact project-local lookup and selected extracts support controller-managed requests. Correction, blocking, unblocking and erasure require scoped selection; shared references require explicit confirmation and ambiguous whole-record actions are refused. Text, tables and Word enforce restrictions. Previous outputs and backups are never silently rewritten.

Vault payload 2 prevents older clients from dropping new controls. First write of a legacy payload preserves a visible encrypted compatibility copy with the same Keychain key. Recovery keeps mappings, treatment and restrictions but clears ownership of the original project's files; recorded vault provenance permits valid original manifests. AES-GCM, envelope AAD and Keychain ACL are unchanged.

Inventory allows 5,000 references subject to an 8 MB management budget within the 32 MB vault budget; linked regular files are capped at 128 MB. Checked deletion distinguishes file/key failures, and metadata-only unlinking never deletes files. History is capped at 1,000 events with 100 displayed. Persistent context and human-review cautions explain residual risk and organizational responsibility. No legal-compliance or anonymity certification. Apple Developer, Developer ID, notarization and commercial publication are expressly deferred.

User clarification, 2026-12-11: Bael is general-purpose. Teacher reporting is an example and an optional external integration, never a prerequisite for protection, restoration or project management. Main UI copy and default demos use generic people, organizations and identifiers. Pattern detection still has its explicitly limited Chilean RUT/email/mobile scope; other identifiers use manual rules or column treatments.
