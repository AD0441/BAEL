import Foundation
import Testing
import BaelCore
@testable import BaelApp

@MainActor struct ProjectBookmarkTests {
    @Test func `recent project bookmarks persist and update without storing document contents`() throws {
        let suite = "BaelSyntheticBookmarks-" + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName:suite))
        defer { defaults.removePersistentDomain(forName:suite) }
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer { try? FileManager.default.removeItem(at:folder) }
        let locations = ProjectLocations(defaults:defaults,privateDirectory:folder)
        for index in 0..<11 {
            let file = folder.appendingPathComponent("Proyecto \(index).bael")
            try PrivateFiles.create(Data("SYNTHETIC_SECRET_CONTENT".utf8),to:file)
            try locations.remember(file,name:"Proyecto \(index)")
        }
        let next = ProjectLocations(defaults:defaults,privateDirectory:folder)
        #expect(next.recent.count == 10)
        #expect(next.recent.first?.title == "Proyecto 10")
        let record = try #require(next.recent.last)
        let url = try next.resolve(record)
        try next.remember(url,name:"Proyecto reencontrado")
        #expect(next.recent.count == 10)
        #expect(next.recent.first?.title == "Proyecto reencontrado")
        let stored = try #require(defaults.data(forKey:"recentVaultBookmarks"))
        #expect(!String(decoding:stored,as:UTF8.self).contains("SYNTHETIC_SECRET_CONTENT"))
    }
}
