import Testing

@testable import StageKit

@Test func moduleIsLinked() {
    #expect(StageKitModule.name == "StageKit")
}
