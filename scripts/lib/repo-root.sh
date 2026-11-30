# shellcheck shell=bash
# Sets ROOT to the repository root. Source from scripts/*.sh (not from lib).
if [[ -z "${ROOT:-}" ]]; then
  _script_dir="$(cd "$(dirname "${BASH_SOURCE[1]}")" && pwd)"
  ROOT="$(cd "${_script_dir}/.." && pwd)"
fi