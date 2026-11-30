# shellcheck shell=bash
require_cmd() {
  local name="$1"
  if ! command -v "$name" >/dev/null 2>&1; then
    echo "Required command not found: ${name}" >&2
    exit 1
  fi
}

require_stack_tools() {
  require_cmd jq
  require_cmd python3
}