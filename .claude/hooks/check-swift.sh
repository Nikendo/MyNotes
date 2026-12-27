#!/bin/bash
# PostToolUse hook: formats an edited .swift file and checks project rules.
# Violations go to stderr with exit code 2, so Claude receives them as feedback and fixes them.

input=$(cat)
if command -v jq >/dev/null 2>&1; then
  file=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')
else
  file=$(printf '%s' "$input" | sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1)
fi

[[ "$file" == *.swift && -f "$file" ]] || exit 0

root="${CLAUDE_PROJECT_DIR:-$(pwd)}"

# 1. Formatting — only if the repo has a swift-format config.
if [[ -f "$root/.swift-format" ]]; then
  xcrun swift-format format --in-place --configuration "$root/.swift-format" "$file" 2>/dev/null
fi

errors=()
has() { grep -nE "$1" "$file"; }

# 2. Clean Architecture dependency rules.
case "$file" in
*/DomainLayer/*)
  if m=$(has '^[[:space:]]*(@preconcurrency[[:space:]]+)?import[[:space:]]+(SwiftUI|UIKit|SwiftData|DataLayer|PresentationLayer)\b'); then
    errors+=("DomainLayer must be pure Swift — forbidden import:\n$m")
  fi
  ;;
*/PresentationLayer/*)
  if m=$(has '^[[:space:]]*(@preconcurrency[[:space:]]+)?import[[:space:]]+(SwiftData|DataLayer)\b'); then
    errors+=("PresentationLayer depends on DomainLayer only — forbidden import:\n$m")
  fi
  if m=$(has '@Query\b'); then
    errors+=("@Query is forbidden in PresentationLayer — data goes through UseCase/ViewModel:\n$m")
  fi
  ;;
esac

# 3. Accessibility, Liquid Glass, appearance, orientation.
if m=$(has '\.font\(\.system\(size:'); then
  errors+=("Fixed font size breaks Dynamic Type — use a text style or @ScaledMetric:\n$m")
fi
if m=$(has '\.(toolbarBackground|presentationBackground)\('); then
  errors+=("Custom system bar/sheet background breaks Liquid Glass:\n$m")
fi
if m=$(has '\.preferredColorScheme\(\.dark\)'); then
  errors+=("Light mode only:\n$m")
fi
if m=$(has '\.landscape(Left|Right)?\b|\.portraitUpsideDown\b|UIInterfaceOrientationMask\.(all|allButUpsideDown)\b'); then
  errors+=("Portrait only — no landscape/upside-down orientations:\n$m")
fi

# 4. Strict concurrency escape hatches.
if m=$(has '@unchecked[[:space:]]+Sendable|nonisolated\(unsafe\)'); then
  errors+=("Swift 6 concurrency escape hatches are forbidden without approval:\n$m")
fi

if ((${#errors[@]})); then
  echo "Project rule violations in $file:" >&2
  for e in "${errors[@]}"; do printf -- '- %b\n' "$e" >&2; done
  exit 2
fi
exit 0
