#!/usr/bin/env bash
# Product scope plus project-owned paths. Exclusions are third-party or installer-managed.
set -euo pipefail

if ! command -v rg >/dev/null 2>&1; then
  echo "ripgrep (rg) is required but not installed."
  exit 1
fi

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

# Vendored agent skill trees (Aspire bundle, Playwright CLI). Do not scan or normalize em dashes there.
vendor_skill_dirs=(
  aspire
  aspireify
  aspire-init
  aspire-orchestration
  aspire-monitoring
  aspire-deployment
  aspire-project-v2-migration
  playwright-cli
)

pattern=$'\xE2\x80\x94'

rg_args=(
  --line-number
  --no-heading
  --glob '!.git/**'
  --glob '!**/node_modules/**'
  --glob '!**/bin/**'
  --glob '!**/obj/**'
  "$pattern"
  src
  tests
)

for dir in docs adr specs plan .github website/content .devcontainer scripts; do
  if [[ -d "$dir" ]]; then
    rg_args+=("$dir")
  fi
done

for name in "${vendor_skill_dirs[@]}"; do
  rg_args+=("--glob" "!.agents/skills/${name}/**")
done
if [[ -d .agents/skills ]]; then
  rg_args+=(.agents/skills)
fi

for dir in .cursor/rules .cursor/commands; do
  if [[ -d "$dir" ]]; then
    rg_args+=("$dir")
  fi
done
if [[ -f .cursor/settings.json ]]; then
  rg_args+=(.cursor/settings.json)
fi

for md in AGENTS.md CONVENTIONS.md README.md SCOPE.md VERSIONING.md GOALS.md CONTRIBUTING.md CHANGELOG.md; do
  if [[ -f "$md" ]]; then
    rg_args+=("$md")
  fi
done

if matches="$(rg "${rg_args[@]}" 2>/dev/null)"; then
  echo "Em dash (U+2014) is forbidden in product sources and project-owned paths."
  echo "Use spaced ASCII hyphen ' - ' in prose and comments; use '-' for empty UI placeholders."
  echo "See CONVENTIONS.md (Documentation)."
  echo
  echo "$matches"
  exit 1
fi

echo "No em dash found in product scope and project-owned paths."