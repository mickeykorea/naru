#!/bin/bash
# Fast checks for the Claude stop hook: the iOS app still compiles, and the web
# space still type-checks and lints. UI tests (NaruUITests) stay a manual step.
cd "$(dirname "$0")/.." || exit 1
failed=()

# The Xcode project is generated and not in git; new files only build after this.
xcodegen generate --use-cache --quiet || failed+=("xcodegen")
out=$(xcodebuild -project Naru.xcodeproj -scheme Naru \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO \
  build -quiet 2>&1) || failed+=("iOS build")
echo "$out" | grep -E '^/.*: error:|BUILD FAILED' | head -40

if [ -d web ]; then
  ( cd web
    [ -d node_modules ] || npm ci --no-audit --no-fund || exit 1
    npx tsc --noEmit && npm run lint --silent ) || failed+=("web type check or lint")
fi

if [ ${#failed[@]} -gt 0 ]; then
  echo "Failed: ${failed[*]}"
  exit 1
fi
echo "All checks passed"
