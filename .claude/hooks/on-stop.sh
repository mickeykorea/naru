#!/bin/bash
# Runs when Claude tries to finish a turn. Exit 0 lets it stop; exit 2 sends
# the failures back so it keeps working. Gives up after three tries so a check
# that can never pass doesn't keep a session busy.
cd "$CLAUDE_PROJECT_DIR" || exit 2

# Nothing to check when only docs changed, or nothing did.
# ponytail: misses code committed during the turn; run scripts/check.sh before pushing.
git status --porcelain | grep -vE '\.md$' | grep -q . || exit 0

name=$(basename "$CLAUDE_PROJECT_DIR")
tries="/tmp/claude-check-$name.tries"
log="/tmp/claude-check-$name.log"

if bash scripts/check.sh > "$log" 2>&1 < /dev/null; then
  rm -f "$tries"
  exit 0
fi

echo try >> "$tries"
if [ "$(wc -l < "$tries")" -gt 3 ]; then
  rm -f "$tries"
  echo '{"systemMessage": "scripts/check.sh is still failing after three tries"}'
  exit 0
fi

echo "scripts/check.sh failed:" >&2
tail -n 80 "$log" | tail -c 8000 >&2
echo "If a check is wrong or you can't reach something, don't work around it. Say what's blocking you." >&2
echo "Checks failed"
exit 2
