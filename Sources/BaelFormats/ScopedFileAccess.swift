import Foundation

/// Keeps a user-selected URL accessible for the lifetime of a workspace session.
public final class ScopedFileAccess: @unchecked Sendable {
    public let url: URL
    private let active: Bool
    public init(_ url: URL) { self.url = url; active = url.startAccessingSecurityScopedResource() }
    deinit { if active { url.stopAccessingSecurityScopedResource() } }
}

public enum VaultFileNames {
    public static func fileName(for name: String) -> String {
        let cleaned = name.map { character -> Character in
            character.unicodeScalars.contains { CharacterSet.controlCharacters.contains($0) || "/:".unicodeScalars.contains($0) } ? "-" : character
        }
        let trimmed = String(cleaned).trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "."))
        var stem = ""
        for character in trimmed { if (stem + String(character)).utf8.count > 180 { break }; stem.append(character) }
        return (stem.isEmpty ? "Proyecto" : stem) + ".bael"
    }
    public static func availableURL(name: String, directory: URL) -> URL {
        let file = fileName(for: name), stem = String(file.dropLast(5))
        var url = directory.appendingPathComponent(file), number = 2
        while FileManager.default.fileExists(atPath: url.path) {
            url = directory.appendingPathComponent("\(stem) · \(number).bael"); number += 1
        }
        return url
    }
}
