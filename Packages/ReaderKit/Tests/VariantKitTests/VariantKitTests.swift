import Testing

@testable import VariantKit

@Test func moduleIsLinked() {
    #expect(VariantKitModule.name == "VariantKit")
}
