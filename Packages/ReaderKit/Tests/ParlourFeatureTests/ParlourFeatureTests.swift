import SwiftUI
import Testing

@testable import ParlourFeature

@Test func moduleIsLinked() {
    #expect(ParlourFeatureModule.name == "ParlourFeature")
}

@MainActor
@Test func placeholderViewBuilds() {
    _ = ParlourView().body
}
