// swift-tools-version: 6.0
// One local package, one library target per module. Each target builds and tests on its own.
// The dependency graph mirrors planning/02-architecture-overview.md ("Module / package structure").

import PackageDescription

/// Module name -> the modules it depends on.
let graph: [(name: String, deps: [String])] = [
    ("CoreKit", []),
    ("TelemetryKit", ["CoreKit"]),
    ("PackKit", ["CoreKit"]),
    ("TarotDomain", ["PackKit"]),
    ("BrainKit", ["CoreKit"]),
    ("VoiceKit", ["CoreKit"]),
    ("VariantKit", ["PackKit", "TelemetryKit"]),
    ("StageKit", ["PackKit", "VariantKit"]),
    // DirectorKit reaches the stage only through its StageCommandSink protocol, so it stays headless.
    ("DirectorKit", ["BrainKit", "VoiceKit", "TarotDomain", "PackKit"]),
    ("CommerceKit", ["CoreKit", "TelemetryKit"]),
    ("ParlourFeature", ["DirectorKit", "StageKit"]),
    ("JournalFeature", ["TarotDomain", "CoreKit"]),
    ("PaywallFeature", ["CommerceKit", "VariantKit"]),
]

let package = Package(
    name: "ReaderKit",
    platforms: [.iOS(.v18)],
    products: graph.map { .library(name: $0.name, targets: [$0.name]) },
    targets: graph.flatMap { module in
        [
            .target(name: module.name, dependencies: module.deps.map { .target(name: $0) }),
            .testTarget(name: "\(module.name)Tests", dependencies: [.target(name: module.name)]),
        ]
    },
    swiftLanguageModes: [.v6]
)
