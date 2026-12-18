import SwiftUI

/// Placeholder screen until epic E11 lands.
public struct PaywallView: View {
    public init() {}

    public var body: some View {
        ContentUnavailableView("Readings", systemImage: "sparkles", description: Text("Coming in epic E11."))
    }
}
