import Foundation

/// Localizable text with opaque interpolation arguments: user data is never translated.
public struct LocalizedMessage: ExpressibleByStringLiteral, ExpressibleByStringInterpolation, Sendable {
    public let key: String
    public let arguments: [String]
    public init(stringLiteral value: String) { key = value; arguments = [] }
    public init(verbatim value: String) { key = value; arguments = [] }
    public init(stringInterpolation: StringInterpolation) { key = stringInterpolation.key; arguments = stringInterpolation.arguments }
    public struct StringInterpolation: StringInterpolationProtocol {
        var key = ""
        var arguments: [String] = []
        public init(literalCapacity: Int, interpolationCount: Int) { key.reserveCapacity(literalCapacity); arguments.reserveCapacity(interpolationCount) }
        public mutating func appendLiteral(_ literal: String) { key += literal }
        public mutating func appendInterpolation<T>(_ value: T) { key += "%@"; arguments.append(String(describing: value)) }
    }
    public func rendered(language: String) -> String {
        let template = CoreLocalization.lookup(key, language: language)
        guard !arguments.isEmpty else { return template }
        let parts = template.components(separatedBy: "%@")
        guard parts.count == arguments.count + 1 else { return key }
        var output = parts[0]
        for (index, argument) in arguments.enumerated() { output += argument + parts[index + 1] }
        return output
    }
}
public enum CoreLocalization {
    public static func lookup(_ key: String, language: String) -> String {
        let code = language == "en" ? "en" : "es"
        guard let path = Bundle.module.path(forResource: code, ofType: "lproj"), let bundle = Bundle(path: path) else { return key }
        return bundle.localizedString(forKey: key, value: key, table: "Localizable")
    }
}
