import Foundation

public enum TableEngine {
    public static func protect(_ sheet: Sheet, rules: [ColumnRule], date1904: Bool = false, vault: inout Vault) throws -> Sheet {
        guard let headers = sheet.rows.first, sheet.rows.count > 1, !headers.isEmpty else {
            throw BaelError.invalid("El archivo necesita una fila de encabezados y al menos un registro.")
        }
        guard headers.count == rules.count, sheet.width == rules.count else {
            throw BaelError.invalid("Los encabezados, las columnas de datos y sus tratamientos no coinciden. Revisa la primera fila.")
        }
        guard !headers.contains(where: { $0.display == "_SAFE_ID" }) else {
            throw BaelError.invalid("Este archivo ya contiene _SAFE_ID. Usa Restaurar con la bóveda que lo protegió.")
        }
        guard Set(headers.map(\.display)).count == headers.count else {
            throw BaelError.invalid("Hay encabezados repetidos. Asigna un nombre único a cada columna.")
        }
        guard rules.count <= ProcessingLimits.inputColumns else {
            throw BaelError.invalid("La tabla tiene \(rules.count) columnas; el máximo para proteger es \(ProcessingLimits.inputColumns).")
        }
        guard sheet.rows.count <= ProcessingLimits.rows else {
            throw BaelError.invalid("La tabla tiene \(sheet.rows.count) filas, incluidos los encabezados; el máximo es \(ProcessingLimits.rows).")
        }
        let positions = sheet.rows.count * sheet.width
        guard positions <= ProcessingLimits.inputPositions else {
            throw BaelError.invalid("La tabla ocupa \(positions) posiciones (\(sheet.rows.count) filas × \(sheet.width) columnas), incluidos encabezados y vacíos; el máximo para proteger es \(ProcessingLimits.inputPositions).")
        }
        guard sheet.rows.flatMap({ $0 }).allSatisfy({ !$0.display.contains("[[") && !$0.display.contains("]]") }) else {
            throw BaelError.invalid("El archivo ya contiene delimitadores de tokens. Abre Restaurar o revisa el original.")
        }
        var issuer = try TokenIssuer(vault: vault)
        let scopes = rules.indices.map { "column:\($0):\(headers[$0].display)" }
        let batchID = UUID().uuidString
        let kept = rules.indices.filter { rules[$0].treatment != .remove }
        // Protected headers are replaced too; the originals remain only in the vault.
        let safeHeaders: [Cell] = kept.map { rules[$0].treatment == .tokenize ? .text("Campo \($0 + 1) · \(rules[$0].category.title)") : headers[$0] }
        guard Set(safeHeaders.map(\.display)).count == safeHeaders.count else { throw BaelError.invalid("Una cabecera coincide con un alias protegido. Renombra las cabeceras de una copia y vuelve a importarla.") }
        vault.batches.append(Batch(id: batchID, headers: headers, rules: rules, date1904: date1904))
        var rows: [[Cell]] = [[.text("_SAFE_ID")] + safeHeaders]
        for row in sheet.rows.dropFirst() {
            try Task.checkCancellation()
            let id = UUID().uuidString
            var removed: [Int: Cell] = [:], emitted: [Int: Cell] = [:], output: [Cell] = [.text(id)]
            for index in rules.indices {
                let cell = index < row.count ? row[index] : .blank
                switch rules[index].treatment {
                case .keep: output.append(cell)
                case .remove: removed[index] = cell
                case .tokenize:
                    let safe: Cell = cell == .blank ? .blank : .text(try issuer.token(for: cell, category: rules[index].category, scope: scopes[index], vault: &vault))
                    output.append(safe); emitted[index] = safe
                }
            }
            vault.records.append(Record(id: id, batch: batchID, removed: removed, emitted: emitted))
            rows.append(output)
        }
        guard vault.records.count <= 100_000 else { throw BaelError.invalid("La bóveda alcanzó el límite de registros.") }
        return Sheet(name: "Datos protegidos", rows: rows)
    }

    public static func restore(_ sheet: Sheet, categories: Set<TokenCategory> = Set(TokenCategory.allCases), date1904: Bool = false, vault: Vault) throws -> TableRestoration {
        try vault.validate()
        guard let headers = sheet.rows.first, let idColumn = headers.firstIndex(where: { $0.display == "_SAFE_ID" }),
              headers.filter({ $0.display == "_SAFE_ID" }).count == 1 else {
            throw BaelError.invalid("Falta una columna _SAFE_ID única. Los tokens de contenido se pueden restaurar como texto.")
        }
        let records = Dictionary(uniqueKeysWithValues: vault.records.map { ($0.id, $0) })
        let ids = sheet.rows.dropFirst().map { idColumn < $0.count ? $0[idColumn].display : "" }
        let grouped = Dictionary(grouping: ids, by: { $0 })
        guard grouped.values.allSatisfy({ $0.count == 1 }), ids.allSatisfy({ !$0.isEmpty && records[$0] != nil }) else {
            throw BaelError.invalid("Hay IDs ausentes, duplicados o de otra bóveda. Corrige las filas antes de restaurar.")
        }
        let batchIDs = Set(ids.compactMap { records[$0]?.batch })
        guard batchIDs.count == 1, let batch = vault.batches.first(where: { batchIDs.contains($0.id) }), batch.date1904 == date1904 else {
            throw BaelError.invalid("Los registros mezclan exportaciones o un sistema de fechas diferente.")
        }
        let kept = batch.rules.indices.filter { batch.rules[$0].treatment != .remove }
        let expected = kept.map { batch.rules[$0].treatment == .tokenize ? "Campo \($0 + 1) · \(batch.rules[$0].category.title)" : batch.headers[$0].display }
        // Match by explicit header, never silently use a reordered column's position.
        guard Set(expected).count == expected.count, Set(headers.map(\.display)).count == headers.count else { throw BaelError.invalid("Los encabezados son ambiguos. Usa nombres únicos.") }
        let inputColumns = expected.compactMap { name in headers.firstIndex(where: { $0.display == name }) }
        guard inputColumns.count == expected.count else { throw BaelError.invalid("Faltan columnas exportadas o cambiaron sus encabezados. Conserva los nombres para restaurar.") }
        let extra = headers.indices.filter { $0 != idColumn && !inputColumns.contains($0) }
        var outputHeaders: [Cell] = []
        for index in batch.rules.indices {
            let rule = batch.rules[index]
            if rule.treatment == .remove && !categories.contains(rule.category) { continue }
            if rule.treatment == .tokenize && !categories.contains(rule.category) { outputHeaders.append(.text("Campo \(index + 1) · \(rule.category.title)")) }
            else { outputHeaders.append(batch.headers[index]) }
        }
        var output = [outputHeaders + extra.map { headers[$0] }], issues: [String] = []
        let map = Dictionary(uniqueKeysWithValues: vault.mappings.map { ($0.id, $0) })
        let restorer = try ContentRestorer(vault: vault, categories: categories)
        let restricted = vault.governance.blockedTokens.union(vault.governance.revokedTokens)
        for (offset, row) in sheet.rows.dropFirst().enumerated() {
            try Task.checkCancellation()
            guard let record = records[ids[offset]] else { throw BaelError.invalid("Registro desconocido.") }
            guard !vault.governance.blockedRecords.contains(record.id), !record.emitted.values.contains(where: {restricted.contains($0.display)}) else {throw BaelError.invalid("La tabla contiene registros bloqueados o suprimidos. Revisa los datos del proyecto.")}
            var result: [Cell] = []
            for index in batch.rules.indices {
                let rule = batch.rules[index]
                if rule.treatment == .remove {
                    if categories.contains(rule.category) { result.append(record.removed[index] ?? .blank) }
                } else {
                    guard let position = kept.firstIndex(of: index) else { continue }
                    let column = inputColumns[position], cell = column < row.count ? row[column] : .blank
                    if rule.treatment == .tokenize && record.emitted[index] != cell { throw BaelError.invalid("Un token no coincide con su _SAFE_ID. Revisa si se alteraron o intercambiaron identificadores.") }
                    if let mapping = map[cell.display], categories.contains(mapping.category) { result.append(mapping.original) }
                    else if case .text(let text) = cell {
                        let restored = try restorer.restore(text)
                        result.append(.text(restored.text)); issues += restored.unknown
                    } else { result.append(cell) }
                }
            }
            for column in extra {
                let cell = column < row.count ? row[column] : .blank
                if case .text(let text) = cell {
                    let restored = try restorer.restore(text)
                    result.append(.text(restored.text)); issues += restored.unknown
                } else { result.append(cell) }
            }
            output.append(result)
        }
        return TableRestoration(sheet: Sheet(name: "Datos restaurados", rows: output), issues: Array(Set(issues)).sorted())
    }
}
