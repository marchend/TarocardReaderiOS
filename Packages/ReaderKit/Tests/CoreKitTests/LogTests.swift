import Testing

@testable import CoreKit

@Test func logHasACategoryPerSubsystem() {
    let required: Set = ["brain", "director", "timeline", "voice", "stage", "commerce"]
    #expect(required.isSubset(of: Set(Log.Category.allCases.map(\.rawValue))))
}
