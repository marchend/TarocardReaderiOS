import Testing

@testable import CoreKit

extension FeatureFlag where Value == Bool {
    fileprivate static let captionsOnly = FeatureFlag(key: "captions_only", defaultValue: false)
}

extension FeatureFlag where Value == Int {
    fileprivate static let freeReadings = FeatureFlag(key: "free_readings", defaultValue: 1)
}

struct FeatureFlagsTests {
    @Test func fallsBackToDefault() {
        let flags = LocalFeatureFlags()
        #expect(flags.isEnabled(.captionsOnly) == false)
        #expect(flags.value(.freeReadings) == 1)
    }

    @Test func storedValueWinsAndResetRestoresDefault() {
        let flags = LocalFeatureFlags(["free_readings": 3])
        #expect(flags.value(.freeReadings) == 3)
        flags.set(.captionsOnly, to: true)
        #expect(flags.isEnabled(.captionsOnly))
        flags.reset(.captionsOnly)
        #expect(flags.isEnabled(.captionsOnly) == false)
    }

    @Test func wrongTypeFallsBackToDefault() {
        let flags = LocalFeatureFlags(["free_readings": "three"])
        #expect(flags.value(.freeReadings) == 1)
    }

    @Test func usableThroughTheProtocol() {
        let provider: any FeatureFlagProvider = LocalFeatureFlags(["captions_only": true])
        #expect(provider.isEnabled(.captionsOnly))
    }
}
