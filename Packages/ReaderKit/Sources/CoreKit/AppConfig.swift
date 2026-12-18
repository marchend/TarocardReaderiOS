import Foundation

/// Build-time configuration read from Info.plist.
///
/// Values come from `Config/Secrets.xcconfig` (git-ignored; copy `Config/Secrets.example.xcconfig`).
/// CI writes that file from its secret store. Keys are never committed.
public struct AppConfig: Sendable {
    public enum Key: String, CaseIterable, Sendable {
        case anthropicAPIKey = "AnthropicAPIKey"
        case elevenLabsAPIKey = "ElevenLabsAPIKey"

        /// The xcconfig setting that feeds this Info.plist key.
        public var buildSetting: String {
            switch self {
            case .anthropicAPIKey: "ANTHROPIC_API_KEY"
            case .elevenLabsAPIKey: "ELEVENLABS_API_KEY"
            }
        }
    }

    public struct MissingKeyError: Error, CustomStringConvertible, Equatable {
        public let keys: [Key]

        public var description: String {
            let settings = keys.map(\.buildSetting).joined(separator: ", ")
            return """
                Missing configuration: \(settings). \
                Copy Config/Secrets.example.xcconfig to Config/Secrets.xcconfig, fill in the values, \
                then rebuild.
                """
        }
    }

    private let values: [Key: String]

    /// - Parameter info: an Info.plist dictionary. Empty values and unexpanded `$(...)` references count as missing.
    public init(info: [String: Any]) {
        var values: [Key: String] = [:]
        for key in Key.allCases {
            guard let raw = info[key.rawValue] as? String else { continue }
            let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if !value.isEmpty && !value.hasPrefix("$(") {
                values[key] = value
            }
        }
        self.values = values
    }

    public static let main = AppConfig(info: Bundle.main.infoDictionary ?? [:])

    public var missingKeys: [Key] {
        Key.allCases.filter { values[$0] == nil }
    }

    public func value(for key: Key) throws(MissingKeyError) -> String {
        guard let value = values[key] else { throw MissingKeyError(keys: [key]) }
        return value
    }

    /// Stops a debug build at launch, with setup instructions, when any key is missing.
    /// Release builds carry on; callers handle the `value(for:)` error instead.
    public func assertComplete(file: StaticString = #file, line: UInt = #line) {
        let missing = missingKeys
        assert(missing.isEmpty, MissingKeyError(keys: missing).description, file: file, line: line)
    }
}
