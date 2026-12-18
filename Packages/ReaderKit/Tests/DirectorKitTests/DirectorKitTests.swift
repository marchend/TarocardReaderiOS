import Testing

@testable import DirectorKit

@Test func moduleIsLinked() {
    #expect(DirectorKitModule.name == "DirectorKit")
}
