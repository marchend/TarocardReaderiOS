import Testing

@testable import BrainKit

@Test func moduleIsLinked() {
    #expect(BrainKitModule.name == "BrainKit")
}
