import Synchronization

/// A value a feature flag can hold. Matches the types Remote Config can deliver.
public protocol FlagValue: Sendable, Equatable {}
extension Bool: FlagValue {}
extension Int: FlagValue {}
extension Double: FlagValue {}
extension String: FlagValue {}

/// A typed flag with a compiled-in default. Declare flags as static members:
///
///     extension FeatureFlag where Value == Bool {
///         static let captionsOnly = FeatureFlag(key: "captions_only", defaultValue: false)
///     }
public struct FeatureFlag<Value: FlagValue>: Sendable {
    public let key: String
    public let defaultValue: Value

    public init(key: String, defaultValue: Value) {
        self.key = key
        self.defaultValue = defaultValue
    }
}

/// Where flag values come from. `LocalFeatureFlags` today; VariantKit adds a Remote Config provider later.
public protocol FeatureFlagProvider: Sendable {
    /// The stored value for `key`, or nil to fall back to the flag's default.
    func storedValue(forKey key: String) -> (any FlagValue)?
}

extension FeatureFlagProvider {
    /// The flag's value; its default when nothing is stored or the stored value has the wrong type.
    public func value<Value>(_ flag: FeatureFlag<Value>) -> Value {
        storedValue(forKey: flag.key) as? Value ?? flag.defaultValue
    }

    public func isEnabled(_ flag: FeatureFlag<Bool>) -> Bool {
        value(flag)
    }
}

/// In-process flag values: defaults, tests and the debug override menu.
public final class LocalFeatureFlags: FeatureFlagProvider {
    private let values: Mutex<[String: any FlagValue]>

    public init(_ values: [String: any FlagValue] = [:]) {
        self.values = Mutex(values)
    }

    public func storedValue(forKey key: String) -> (any FlagValue)? {
        values.withLock { $0[key] }
    }

    public func set<Value>(_ flag: FeatureFlag<Value>, to value: Value) {
        values.withLock { $0[flag.key] = value }
    }

    public func reset<Value>(_ flag: FeatureFlag<Value>) {
        values.withLock { $0[flag.key] = nil }
    }
}
