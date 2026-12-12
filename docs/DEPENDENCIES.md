# Candidatos de GitHub

Investigación preliminar del 2026-12-04 mediante el conector GitHub; README consultados. Ninguna dependencia está instalada ni aprobada técnicamente por esta lista.

| Candidato | Evidencia consultada y posible uso | Pendiente |
| --- | --- | --- |
| [CoreOffice/CoreXLSX](https://github.com/CoreOffice/CoreXLSX) | Parser Swift de XLSX, solo lectura; README distingue .xls no soportado. | Licencia exacta, actividad/releases, límites de contenedor/XML, memoria con archivos grandes, dependencias transitivas y Swift instalado. |
| [jmcnamara/libxlsxwriter](https://github.com/jmcnamara/libxlsxwriter) | Escritor C XLSX, modo de memoria reducida; README declara licencia FreeBSD. | Verificar LICENSE, versión, integración SwiftPM/arm64, temporales y ausencia de datos privados residuales, política de texto/fórmulas. |
| [groue/GRDB.swift](https://github.com/groue/GRDB.swift) | SQLite con migraciones, observación y concurrencia. | Licencia, versión compatible y estrategia de cifrado completa; no confundir persistencia con bóveda cifrada. |

Lectura de código fuente con herramientas normales. Evaluar también reutilización conceptual del parser acotado propio de la familia sin modificar los proyectos de referencia. No copiar código sin comprobar licencia y atribuciones. CryptoKit/Keychain son candidatos nativos del sistema; sus contratos y comportamiento deben contrastarse con documentación oficial al implementar.

## Decisión implementada

Se utiliza únicamente ZIPFoundation 0.9.21, revisión e7048f0569f0ba37df26f8357f560b9d25e9a284, MIT. LICENSE leído del checkout y redistribuido íntegro en THIRD_PARTY_LICENSES.md y el bundle. Sin dependencias transitivas externas en Apple. CoreXLSX, libxlsxwriter y GRDB siguen como alternativas investigadas, no instaladas. Motivos en ADR001. Consulta de aviso conocido y límites de auditoría en SECURITY.md.

Actualización del 2026-12-11: [0.9.21](https://github.com/weichsel/ZIPFoundation/releases/tag/0.9.21) corrige lectura de contenedores malformados, uso de memoria liberada y comprobaciones de rutas. Se mantiene el parsing acotado propio; el cambio no certifica ausencia de vulnerabilidades.
