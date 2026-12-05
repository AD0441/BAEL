import Foundation
import BaelCore
import BaelFormats
import CryptoKit

@main struct Benchmark {
    static func main() throws {
        if CommandLine.arguments.dropFirst().first == "--validate-file" {
            guard CommandLine.arguments.count == 3 else { return }
            try validateFile(URL(fileURLWithPath: CommandLine.arguments[2])); return
        }
        let count = Int(CommandLine.arguments.dropFirst().first ?? "2000") ?? 2000
        guard (1...15000).contains(count) else { return }
        let clock = ContinuousClock(), start = clock.now
        var vault = Vault(name: "Benchmark sintético")
        let rows: [[Cell]] = [[.text("Nombre"), .text("RUT"), .text("Nota")]] + (0..<count).map { [.text("Persona Sintética \($0)"), .text("RUT-FICTICIO-\($0)"), .number("5.5")] }
        let original = Sheet(name: "Sintético", rows: rows)
        var safe = try TableEngine.protect(original, rules: [ColumnRule(.tokenize,.person),ColumnRule(.remove,.rut),ColumnRule(.keep)], vault: &vault)
        let protection = start.duration(to: clock.now)
        safe.rows[0].append(.text("Análisis"))
        for r in 1..<safe.rows.count { safe.rows[r].append(.text("Resultado sintético")) }
        let xlsxStart = clock.now
        let xlsx = try XLSX.write(Workbook(sheets: [safe]))
        let decoded = try XLSX.read(data: xlsx)
        let xlsxTime = xlsxStart.duration(to: clock.now), restoreStart = clock.now
        let result = try TableEngine.restore(decoded.sheets[0], vault: vault)
        let restoreTime = restoreStart.duration(to: clock.now)
        let key = VaultCipher.key(), encrypted = try VaultCipher.seal(vault, key: key)
        let reopened = try VaultCipher.open(encrypted, key: key)
        let correct = result.sheet.rows.count == count+1 && result.sheet.rows[1].prefix(3) == original.rows[1].prefix(3) && reopened.records.count == count
        func ms(_ duration: Duration) -> Double { Double(duration.components.seconds)*1000 + Double(duration.components.attoseconds)/1e15 }
        let report: [String:Any] = ["rows":count,"xlsxBytes":xlsx.count,"vaultBytes":encrypted.count,"protectionMs":ms(protection),"xlsxRoundTripMs":ms(xlsxTime),"restorationMs":ms(restoreTime),"totalMs":ms(start.duration(to:clock.now)),"correct":correct]
        let data = try JSONSerialization.data(withJSONObject:report,options:[.prettyPrinted,.sortedKeys]);FileHandle.standardOutput.write(data);FileHandle.standardOutput.write(Data("\n".utf8))
        if !correct { throw BaelError.invalid("Benchmark sin recuperación correcta.") }
    }
    /// Explicit local validation. Prints counts and booleans only; never writes source data or keys.
    static func validateFile(_ url: URL) throws {
        let before = try PrivateFiles.read(url, maximum:16_000_000)
        let book = try XLSX.read(data:before)
        guard let sheet = book.sheets.first, let headers = sheet.rows.first else { return }
        var rules = headers.map { cell -> ColumnRule in
            let name = cell.display.lowercased()
            if name.contains("rut") { return ColumnRule(.remove,.rut) }
            if name.contains("nombre") || name.contains("name") { return ColumnRule(.tokenize,.person) }
            return ColumnRule(.keep)
        }
        var protectedVault = Vault(name:"Local validation")
        let safe = try TableEngine.protect(sheet,rules:rules,date1904:book.date1904,vault:&protectedVault)
        let key = VaultCipher.key()
        let reopenedVault = try VaultCipher.open(VaultCipher.seal(protectedVault,key:key),key:key)
        let reloaded = try XLSX.read(data:XLSX.write(Workbook(sheets:[safe],date1904:book.date1904)))
        let restored = try TableEngine.restore(reloaded.sheets[0],date1904:book.date1904,vault:reopenedVault)
        let exact = restored.sheet.rows == sheet.rows && restored.issues.isEmpty
        rules = headers.map { _ in ColumnRule(.keep) }
        var keptVault = Vault(name:"Local validation keep")
        let kept = try TableEngine.protect(sheet,rules:rules,date1904:book.date1904,vault:&keptVault)
        let keptReloaded = try XLSX.read(data:XLSX.write(Workbook(sheets:[kept],date1904:book.date1904)))
        let keepExact = try TableEngine.restore(keptReloaded.sheets[0],date1904:book.date1904,vault:keptVault).sheet.rows == sheet.rows
        let unchanged = SHA256.hash(data:before) == SHA256.hash(data:try Data(contentsOf:url))
        let report: [String:Any] = ["rowsIncludingHeader":sheet.rows.count,"columns":sheet.width,"inputPositions":sheet.rows.count*sheet.width,"keepOutputPositions":kept.rows.count*kept.width,"protectedRoundTrip":exact,"keepRoundTrip":keepExact,"originalUnchanged":unchanged]
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject:report,options:[.prettyPrinted,.sortedKeys]))
        FileHandle.standardOutput.write(Data("\n".utf8))
        if !exact || !keepExact || !unchanged { throw BaelError.invalid("Benchmark sin recuperación correcta.") }
    }
}
