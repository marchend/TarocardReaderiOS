import SwiftUI
import Testing

@testable import JournalFeature

@Test func moduleIsLinked() {
    #expect(JournalFeatureModule.name == "JournalFeature")
}

@MainActor
@Test func placeholderViewBuilds() {
    _ = JournalView().body
}
