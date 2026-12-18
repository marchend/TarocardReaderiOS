import SwiftUI
import Testing

@testable import PaywallFeature

@Test func moduleIsLinked() {
    #expect(PaywallFeatureModule.name == "PaywallFeature")
}

@MainActor
@Test func placeholderViewBuilds() {
    _ = PaywallView().body
}
