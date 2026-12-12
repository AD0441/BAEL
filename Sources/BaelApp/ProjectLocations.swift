import Foundation
import Observation
import BaelFormats

struct RecentVault: Codable, Identifiable {
    var id: UUID
    var path: String
    var bookmark: Data
    var scoped: Bool
    var opened: Date
    var displayName: String?
    var title: String { displayName ?? URL(fileURLWithPath:path).deletingPathExtension().lastPathComponent }
}

/// Stores file-access bookmarks, never vault keys or document contents.
@Observable final class ProjectLocations {
    private let defaults: UserDefaults
    private let privateDirectory: URL
    private var folderAccess: ScopedFileAccess?
    private(set) var recent: [RecentVault] = []
    private(set) var customFolder: URL?
    var folder: URL { customFolder ?? privateDirectory }
    init(defaults: UserDefaults = .standard, privateDirectory: URL = Workspace.directory) {
        self.defaults = defaults; self.privateDirectory = privateDirectory
        if let data = defaults.data(forKey:"vaultFolderBookmark"), let url = try? Self.resolve(data, scoped:true) {
            folderAccess = ScopedFileAccess(url); customFolder = url
        }
        if let data = defaults.data(forKey:"recentVaultBookmarks"), let records = try? JSONDecoder().decode([RecentVault].self,from:data) { recent = Array(records.prefix(10)) }
    }
    private static func resolve(_ data: Data, scoped: Bool) throws -> URL {
        var stale = false
        return try URL(resolvingBookmarkData:data,options:scoped ? [.withSecurityScope,.withoutUI] : [.withoutUI],relativeTo:nil,bookmarkDataIsStale:&stale)
    }
    func setFolder(_ url: URL) throws {
        let access = ScopedFileAccess(url)
        let data = try url.bookmarkData(options:.withSecurityScope,includingResourceValuesForKeys:nil,relativeTo:nil)
        defaults.set(data,forKey:"vaultFolderBookmark"); folderAccess = access; customFolder = url
    }
    func resetFolder() { defaults.removeObject(forKey:"vaultFolderBookmark"); customFolder = nil; folderAccess = nil }
    func remember(_ url: URL, name: String? = nil, replacing previous: URL? = nil) throws {
        let internalFile = url.standardizedFileURL.path.hasPrefix(privateDirectory.standardizedFileURL.path + "/")
        let data = try url.bookmarkData(options:internalFile ? .minimalBookmark : .withSecurityScope,includingResourceValuesForKeys:nil,relativeTo:nil)
        var records = recent.filter { $0.path != url.path && $0.path != previous?.path }
        records.insert(RecentVault(id:UUID(),path:url.path,bookmark:data,scoped:!internalFile,opened:Date(),displayName:name),at:0)
        let encoded = try JSONEncoder().encode(Array(records.prefix(10)))
        defaults.set(encoded,forKey:"recentVaultBookmarks"); recent = Array(records.prefix(10))
    }
    func projectsForReview(days: Int, now: Date = Date()) -> [RecentVault] {
        guard days > 0 else {return []}
        return recent.filter {now.timeIntervalSince($0.opened) >= Double(days)*86400}
    }
    func forget(_ url: URL) {
        recent.removeAll {$0.path == url.path}
        if let data=try? JSONEncoder().encode(recent) {defaults.set(data,forKey:"recentVaultBookmarks")}
    }
    func forgetHistory() {defaults.removeObject(forKey:"recentVaultBookmarks");recent=[]}
    #if DEBUG
    func useSyntheticRecents(_ records: [RecentVault]) {
        recent = records; customFolder = URL(fileURLWithPath:"/Ejemplos/Bael")
    }
    #endif
    func resolve(_ record: RecentVault) throws -> URL { try Self.resolve(record.bookmark,scoped:record.scoped) }
}
