import Foundation
import Observation
import LocalAuthentication
import AppKit
import BaelCore

@Observable final class SecurityPreferences {
    private let defaults: UserDefaults
    private(set) var idleMinutes: Int
    private(set) var reviewDays: Int
    static let idleChoices = [1,5,15,30]
    static let reviewChoices = [30,90,180,365]
    init(defaults: UserDefaults = .standard) {
        self.defaults=defaults
        let idle=defaults.integer(forKey:"idleLockMinutes"), days=defaults.integer(forKey:"projectReviewDays")
        idleMinutes=Self.idleChoices.contains(idle) ? idle : 5
        reviewDays=Self.reviewChoices.contains(days) ? days : 90
    }
    func setIdleMinutes(_ value: Int) {
        guard Self.idleChoices.contains(value) else {return}
        idleMinutes=value;defaults.set(value,forKey:"idleLockMinutes")
    }
    func setReviewDays(_ value: Int) {
        guard Self.reviewChoices.contains(value) else {return}
        reviewDays=value;defaults.set(value,forKey:"projectReviewDays")
    }
}

enum AuthorizationFailure: Error { case cancelled, unavailable, denied }

/// New system context per operation; internal evaluator is a deterministic test seam, never a user preference.
final class DeviceAuthorization {
    private let evaluator: (@MainActor (String) async throws -> Bool)?
    private var context: LAContext?
    init(evaluator: (@MainActor (String) async throws -> Bool)? = nil) {self.evaluator=evaluator}
    func cancel() {context?.invalidate();context=nil}
    func authorize(reason: String) async throws {
        try Task.checkCancellation()
        if let evaluator {
            guard try await evaluator(reason) else {throw AuthorizationFailure.denied}
            try Task.checkCancellation();return
        }
        let current=LAContext();context=current
        defer {current.invalidate();if context === current {context=nil}}
        current.localizedCancelTitle=L10n.text("Cancelar")
        var error: NSError?
        guard current.canEvaluatePolicy(.deviceOwnerAuthentication,error:&error) else {throw AuthorizationFailure.unavailable}
        do {
            guard try await current.evaluatePolicy(.deviceOwnerAuthentication,localizedReason:reason) else {throw AuthorizationFailure.denied}
            try Task.checkCancellation()
        } catch {
            try Task.checkCancellation()
            if let known=error as? AuthorizationFailure {throw known}
            if let failure=error as? LAError, [.userCancel,.appCancel,.systemCancel].contains(failure.code) {throw AuthorizationFailure.cancelled}
            throw AuthorizationFailure.denied
        }
    }
}

/// App-local events only. Keeps timestamps, never event contents or global keyboard activity.
final class SessionActivityMonitor: NSObject {
    private weak var model: AppModel?
    private var timer: Timer?
    private var eventMonitor: Any?
    init(model: AppModel) {
        self.model=model;super.init();model.noteActivity()
        eventMonitor=NSEvent.addLocalMonitorForEvents(matching:[.keyDown,.leftMouseDown,.rightMouseDown,.otherMouseDown,.scrollWheel,.leftMouseDragged,.rightMouseDragged]) { [weak model] event in
            MainActor.assumeIsolated {model?.noteActivity()}
            return event
        }
        let timer=Timer(timeInterval:5,target:self,selector:#selector(tick),userInfo:nil,repeats:true)
        self.timer=timer;RunLoop.main.add(timer,forMode:.common)
    }
    @objc private func tick() {model?.checkInactivity()}
    func stop() {
        timer?.invalidate();timer=nil
        if let eventMonitor {NSEvent.removeMonitor(eventMonitor)}
        eventMonitor=nil;model=nil
    }
}
