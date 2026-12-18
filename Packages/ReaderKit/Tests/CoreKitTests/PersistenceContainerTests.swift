import Foundation
import SwiftData
import Testing

@testable import CoreKit

@Model
final class Note {
    var text: String
    init(text: String) { self.text = text }
}

struct PersistenceContainerTests {
    @MainActor
    @Test func inMemoryContainerSavesAndFetches() throws {
        let container = try PersistenceContainer.inMemory(for: [Note.self])
        let context = container.mainContext
        context.insert(Note(text: "The Tower"))
        try context.save()
        #expect(try context.fetch(FetchDescriptor<Note>()).map(\.text) == ["The Tower"])
    }

    @Test func inMemoryContainersAreIsolated() throws {
        let first = try PersistenceContainer.inMemory(for: [Note.self])
        let second = try PersistenceContainer.inMemory(for: [Note.self])
        let firstContext = ModelContext(first)
        firstContext.insert(Note(text: "The Star"))
        try firstContext.save()
        #expect(try ModelContext(second).fetchCount(FetchDescriptor<Note>()) == 0)
    }

    @Test func storeIsLocalOnly() throws {
        let container = try PersistenceContainer.inMemory(for: [Note.self])
        #expect(container.configurations.allSatisfy { $0.cloudKitContainerIdentifier == nil })
    }
}
