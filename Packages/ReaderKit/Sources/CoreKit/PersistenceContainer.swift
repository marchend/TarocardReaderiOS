import SwiftData

/// Builds the app's single SwiftData container.
///
/// Feature modules contribute their `@Model` types; the app composes them into one schema.
/// The store is local only (no CloudKit sync): readings and reader memory stay on the device.
public enum PersistenceContainer {
    public static func make(for models: [any PersistentModel.Type], inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(models)
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            cloudKitDatabase: .none
        )
        return try ModelContainer(for: schema, configurations: configuration)
    }

    /// A throwaway in-memory container for tests and previews.
    public static func inMemory(for models: [any PersistentModel.Type]) throws -> ModelContainer {
        try make(for: models, inMemory: true)
    }
}
