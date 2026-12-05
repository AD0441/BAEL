import Foundation
import BaelCore

enum L10n {
    static var language: String { UserDefaults.standard.string(forKey: "language") == "en" ? "en" : "es" }
    static func text(_ message: LocalizedMessage) -> String { message.rendered(language: language) }
    static func lookup(_ key: String) -> String { CoreLocalization.lookup(key, language: language) }
}
