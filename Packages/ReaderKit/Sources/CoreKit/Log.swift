import Foundation
import OSLog

/// Shared loggers, one category per subsystem.
///
/// Filter in Console.app or `log stream` by category, for example `category == "director"`.
public enum Log {
    public enum Category: String, CaseIterable, Sendable {
        case app, brain, director, timeline, voice, stage, commerce
    }

    public static let subsystem = Bundle.main.bundleIdentifier ?? "TarotReader"

    public static func logger(_ category: Category) -> Logger {
        Logger(subsystem: subsystem, category: category.rawValue)
    }

    public static let app = logger(.app)
    public static let brain = logger(.brain)
    public static let director = logger(.director)
    public static let timeline = logger(.timeline)
    public static let voice = logger(.voice)
    public static let stage = logger(.stage)
    public static let commerce = logger(.commerce)
}
