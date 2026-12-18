#!/bin/bash
# Fast check for the Claude stop hook: does the app still compile?
# UI tests (NaruUITests) are slow and stay a manual step.
cd "$(dirname "$0")/.." || exit 1
out=$(xcodebuild -project Naru.xcodeproj -scheme Naru \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO \
  build -quiet 2>&1)
code=$?
echo "$out" | grep -E '^/.*: error:|BUILD FAILED' | head -40
if [ $code -ne 0 ]; then echo "Failed: build"; exit 1; fi
echo "Build passed"
