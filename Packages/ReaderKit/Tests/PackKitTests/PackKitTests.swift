import Testing

@testable import PackKit

@Test func moduleIsLinked() {
    #expect(PackKitModule.name == "PackKit")
}
