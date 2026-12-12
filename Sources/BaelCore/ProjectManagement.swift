import Foundation

/// Encrypted as part of the vault. These are declarations, not legal approvals.
public struct TreatmentFile: Codable, Equatable, Sendable {
    public var responsible = ""
    public var contact = ""
    public var purpose = ""
    public var legalBasis = ""
    public var recipients = ""
    public var createdAt: Date?
    public var reviewAt: Date?
    public init() {}
    public var isComplete: Bool { [responsible, contact, purpose, legalBasis, recipients].allSatisfy { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } && reviewAt != nil }
    public func needsReview(at date: Date = Date()) -> Bool { reviewAt.map { $0 <= date } ?? false }
}

public enum ArtifactKind: String, Codable, CaseIterable, Sendable {
    case protectedFile, restoredFile, backup, report, technicalRecord, subjectExtract, compatibilityVault
}
public struct ManagedArtifact: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public let kind: ArtifactKind
    public let path: String
    public let bookmark: Data
    public let sha256: Data
    public let fileNumber: UInt64
    public let volume: UInt64
    public let bytes: Int
    public let createdAt: Date
    public init(id: UUID = UUID(), kind: ArtifactKind, path: String, bookmark: Data, sha256: Data, fileNumber: UInt64, volume: UInt64, bytes: Int) {
        self.id=id; self.kind=kind; self.path=path; self.bookmark=bookmark; self.sha256=sha256
        self.fileNumber=fileNumber; self.volume=volume; self.bytes=bytes; createdAt=Date()
    }
}
public enum ProjectAction: String, Codable, CaseIterable, Sendable {
    case created, policyUpdated, protectedData, restoredData, exported, copied, backupCreated, recovered, relocated
    case corrected, blocked, unblocked, suppressed, filesDeleted, subjectExtracted, filesUnlinked
}
public struct ProjectEvent: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public let date: Date
    public let action: ProjectAction
    public let count: Int
    public let succeeded: Bool
    public let appVersion: String
    public init(_ action: ProjectAction, count: Int = 0, succeeded: Bool = true, appVersion: String = "0.7.0") {
        id=UUID(); date=Date(); self.action=action; self.count=count; self.succeeded=succeeded; self.appVersion=appVersion
    }
}
public struct ProjectManagement: Codable, Sendable {
    public var treatment = TreatmentFile()
    public var artifacts: [ManagedArtifact] = []
    public var events: [ProjectEvent] = []
    public var blockedTokens: Set<String> = []
    public var blockedRecords: Set<String> = []
    public var revokedTokens: Set<String> = []
    public var sourceVaultIDs: Set<UUID> = []
    public init() {}
    public mutating func record(_ action: ProjectAction, count: Int = 0, succeeded: Bool = true) {
        events.append(ProjectEvent(action, count: count, succeeded: succeeded))
        if events.count > 1000 { events.removeFirst(events.count - 1000) }
    }
    public func validate() throws {
        guard [treatment.responsible,treatment.contact,treatment.purpose,treatment.legalBasis,treatment.recipients].allSatisfy({ $0.utf8.count <= 16_000 }),
              artifacts.count <= 5000, events.count <= 1000, sourceVaultIDs.count <= 100,
              blockedTokens.count <= 100_000, revokedTokens.count <= 100_000, blockedRecords.count <= 100_000,
              Set(artifacts.map(\.id)).count == artifacts.count,
              artifacts.allSatisfy({ $0.sha256.count == 32 && $0.bytes >= 0 && $0.path.utf8.count <= 8192 && $0.bookmark.count <= 64_000 }),
              events.allSatisfy({ $0.count >= 0 && $0.appVersion.utf8.count <= 80 }),
              blockedTokens.union(revokedTokens).allSatisfy(TokenEngine.isToken),
              blockedRecords.allSatisfy({UUID(uuidString:$0) != nil}),
              try JSONEncoder().encode(self).count <= 8_000_000 else {
            throw BaelError.invalid("Los datos de gestión del proyecto superan sus límites o son incompatibles.")
        }
    }
}
extension Vault {
    public func acceptsManifest(_ id: UUID) -> Bool {id == self.id || governance.sourceVaultIDs.contains(id)}
    public var governance: ProjectManagement {
        get { management ?? ProjectManagement() }
        set { version=2; management=newValue }
    }
}
