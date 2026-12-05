import Foundation
import Testing
import BaelCore
@testable import BaelApp

@MainActor struct SessionTests {
    @Test(.timeLimit(.minutes(1))) func `cancelling a session change locks UI and workspace together`() async throws {
        let model = AppModel()
        await model.prepareFixture()
        #expect(model.unlocked)
        model.run {
            _ = try await model.service.fixture() // Session changed before UI summary could be committed.
            try await Task.sleep(for: .seconds(5))
        }
        await Task.yield()
        model.cancel()
        while model.busy { try await Task.sleep(for: .milliseconds(10)) }
        #expect(!model.unlocked)
        #expect(model.input.isEmpty)
        #expect(model.page == .vault)
        #expect(model.status.rendered(language:"es").contains("bloqueada"))
        await #expect(throws: (any Error).self) { try await model.service.restoreText("Texto", categories: Set(TokenCategory.allCases)) }
    }
}
