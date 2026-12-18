import Testing

@testable import TelemetryKit

@Test func moduleIsLinked() {
    #expect(TelemetryKitModule.name == "TelemetryKit")
}
