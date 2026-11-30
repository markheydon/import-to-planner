#!/usr/bin/env bash
# Optional lifecycle hook: Playwright browser install is opt-in (see tests/ImportToPlanner.E2E.Tests/README.md).
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${repo_root}"

if [[ "${INSTALL_PLAYWRIGHT_E2E:-}" == "1" ]]; then
  bash .devcontainer/install-playwright-browsers.sh
else
  echo "Skipping Playwright install (set INSTALL_PLAYWRIGHT_E2E=1 or run .devcontainer/install-playwright-browsers.sh for E2E)."
fi