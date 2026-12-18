# One entry point for laptops and CI. `make ci` runs everything a pull request must pass.
SHELL := /bin/bash
# macOS ships GNU Make 3.81, which ignores .SHELLFLAGS. Piped recipes set pipefail themselves,
# so a failing xcodebuild is not hidden by the formatter's exit code.
PIPEFAIL := set -o pipefail;

PROJECT := TarotReader.xcodeproj
DERIVED := build/DerivedData
RESULTS := build/results
# First available iPhone simulator; override with `make test SIMULATOR_ID=...`.
SIMULATOR_ID ?= $(shell xcrun simctl list devices available | grep -m1 -E '^ +iPhone' | grep -oE '[0-9A-F-]{36}')
DESTINATION := id=$(SIMULATOR_ID)
# xcbeautify if installed; CI sets XCBEAUTIFY_FLAGS=--renderer github-actions for pull request annotations.
FORMATTER := $(shell command -v xcbeautify >/dev/null && echo "xcbeautify $(XCBEAUTIFY_FLAGS)" || echo cat)
SWIFT_DIRS := App Packages/ReaderKit

.PHONY: ci project lint format layering build test clean

ci: lint layering build test

project:
	xcodegen generate --quiet

lint:
	swift format lint --strict --recursive --parallel $(SWIFT_DIRS)

format:
	swift format --in-place --recursive --parallel $(SWIFT_DIRS)

layering:
	scripts/check-layering.sh

build: project
	$(PIPEFAIL) xcodebuild build -project $(PROJECT) -scheme TarotReader -destination "$(DESTINATION)" \
		-derivedDataPath $(DERIVED) | $(FORMATTER)

test:
	rm -rf $(RESULTS)/ReaderKit.xcresult
	$(PIPEFAIL) cd Packages/ReaderKit && xcodebuild test -scheme ReaderKit-Package -destination "$(DESTINATION)" \
		-derivedDataPath ../../$(DERIVED) -resultBundlePath ../../$(RESULTS)/ReaderKit.xcresult | $(FORMATTER)

clean:
	rm -rf build $(PROJECT)
