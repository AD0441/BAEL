import Foundation
import Testing
import BaelCore
import BaelFormats

struct ManagedFilesTests {
    @Test func privateWritesDoNotFollowLinksAndRemoveOnlyTheRegisteredFile() throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        let url=folder.appendingPathComponent("restaurado.txt")
        try PrivateFiles.write(Data("contenido ficticio".utf8),to:url)
        let permissions=try FileManager.default.attributesOfItem(atPath:url.path)[.posixPermissions] as? NSNumber
        #expect(permissions?.intValue == 0o600)
        let reference=try ManagedFiles.reference(url,kind:.restoredFile)
        #expect(ManagedFiles.state(reference) == .available)
        try PrivateFiles.write(Data("contenido cambiado".utf8),to:url)
        #expect(ManagedFiles.state(reference) == .changed)
        #expect(try Data(contentsOf:url) == Data("contenido cambiado".utf8))
        #expect((try FileManager.default.attributesOfItem(atPath:url.path)[.posixPermissions] as? NSNumber)?.intValue == 0o600)
        #expect(throws:(any Error).self) {try ManagedFiles.remove(reference)}
        let fresh=try ManagedFiles.reference(url,kind:.restoredFile)
        let link=folder.appendingPathComponent("enlace.txt")
        try FileManager.default.createSymbolicLink(at:link,withDestinationURL:url)
        #expect(throws:(any Error).self) {try ManagedFiles.reference(link,kind:.restoredFile)}
        #expect(throws:(any Error).self) {try PrivateFiles.write(Data("no escribir".utf8),to:link)}
        #expect(try Data(contentsOf:url) == Data("contenido cambiado".utf8))
        #expect(throws:(any Error).self) {try PrivateFiles.write(Data("no reemplazar carpeta".utf8),to:folder)}
        #expect(try Data(contentsOf:url) == Data("contenido cambiado".utf8))
        try ManagedFiles.remove(fresh)
        #expect(!FileManager.default.fileExists(atPath:url.path))
    }
    @Test func unrelatedFileAtSamePathIsNeverDeleted() throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer {try? FileManager.default.removeItem(at:folder)}
        let url=folder.appendingPathComponent("salida.txt")
        try PrivateFiles.create(Data("igual".utf8),to:url)
        let reference=try ManagedFiles.reference(url,kind:.protectedFile)
        try FileManager.default.moveItem(at:url,to:folder.appendingPathComponent("anterior.txt"))
        try PrivateFiles.create(Data("igual".utf8),to:url)
        #expect(throws:(any Error).self) {try ManagedFiles.remove(reference)}
        #expect(FileManager.default.fileExists(atPath:url.path))
    }
}
