import Foundation
import Testing
import BaelCore
import BaelFormats

struct ProjectFileTests {
    @Test func `readable filenames sanitize path separators and stay within filesystem limits`() throws {
        #expect(VaultFileNames.fileName(for:"Encuesta 2026") == "Encuesta 2026.bael")
        #expect(!VaultFileNames.fileName(for:"../A/B:C\n").contains("/"))
        #expect(!VaultFileNames.fileName(for:"../A/B:C\n").contains(":"))
        #expect(!VaultFileNames.fileName(for:".hidden").hasPrefix("."))
        #expect(VaultFileNames.fileName(for:String(repeating:"👩‍💻",count:120)).utf8.count <= 185)
    }
    @Test func `exclusive creation never truncates an existing file or follows a symlink`() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true)
        defer { try? FileManager.default.removeItem(at:directory) }
        let file = directory.appendingPathComponent("Proyecto.bael"), original = Data("SYNTHETIC_ENCRYPTED_PLACEHOLDER".utf8)
        try PrivateFiles.create(original,to:file)
        #expect(throws:(any Error).self) { try PrivateFiles.create(Data("OTHER".utf8),to:file) }
        let link = directory.appendingPathComponent("Enlace.bael")
        try FileManager.default.createSymbolicLink(at:link,withDestinationURL:file)
        #expect(throws:(any Error).self) { try PrivateFiles.create(Data("OTHER".utf8),to:link) }
        #expect(try Data(contentsOf:file) == original)
        let permissions = try FileManager.default.attributesOfItem(atPath:file.path)[.posixPermissions] as? NSNumber
        #expect(permissions?.intValue == 0o600)
        #expect(VaultFileNames.availableURL(name:"Proyecto",directory:directory).lastPathComponent == "Proyecto · 2.bael")
    }
    @Test(.timeLimit(.minutes(1))) func `chosen vault survives a new workspace and relocation preserves its key and mappings`() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer { try? FileManager.default.removeItem(at:folder) }
        let source = folder.appendingPathComponent("Proyecto reconocible.bael"), destination = folder.appendingPathComponent("Proyecto reubicado.bael")
        let workspace = Workspace()
        let created = try await workspace.create(name:"Proyecto sintético",at:source)
        let id = try VaultCipher.id(in:Data(contentsOf:source))
        defer { KeychainStore.delete(id:id) }
        #expect(created.url == source)
        let safe = try await workspace.protectText("Persona Sintética",rules:[TextRule("Persona Sintética",.person)])
        await workspace.lock()
        let reopened = Workspace()
        #expect(try await reopened.open(source).url == source)
        #expect(try await reopened.restoreText(safe.text ?? "",categories:Set(TokenCategory.allCases)).text == "Persona Sintética")
        let bytes = try Data(contentsOf:source)
        try PrivateFiles.create(Data("DO_NOT_REPLACE".utf8),to:destination)
        await #expect(throws:(any Error).self) { try await reopened.relocate(to:destination) }
        #expect(try Data(contentsOf:source) == bytes)
        #expect(try Data(contentsOf:destination) == Data("DO_NOT_REPLACE".utf8))
        try FileManager.default.removeItem(at:destination)
        #expect(try await reopened.relocate(to:destination).url == destination)
        #expect(!FileManager.default.fileExists(atPath:source.path))
        #expect(try Data(contentsOf:destination) == bytes)
        await reopened.lock()
        let final = Workspace()
        _ = try await final.open(destination)
        #expect(try await final.restoreText(safe.text ?? "",categories:Set(TokenCategory.allCases)).text == "Persona Sintética")
        await final.lock()
    }
}
