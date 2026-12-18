#!/usr/bin/env bash
# Fails if a headless module imports a UI framework.
# TarotDomain, PackKit and DirectorKit must run in plain unit tests and the eval harness (planning/02).
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
headless=(TarotDomain PackKit DirectorKit)
forbidden='UIKit|SwiftUI|SpriteKit|AppKit'

status=0
for module in "${headless[@]}"; do
    dir="$root/Packages/ReaderKit/Sources/$module"
    # Matches `import X`, `@preconcurrency import X`, `import struct X.Y` and similar.
    if hits=$(grep -rnE "^[[:space:]]*(@[A-Za-z_]+[[:space:]]+)*import[[:space:]]+([a-z]+[[:space:]]+)?($forbidden)([.[:space:]]|$)" "$dir" --include='*.swift'); then
        echo "error: $module must not import UI frameworks:" >&2
        echo "$hits" >&2
        status=1
    fi
done

[ "$status" -eq 0 ] && echo "Layering OK: ${headless[*]} import no UI frameworks."
exit "$status"
