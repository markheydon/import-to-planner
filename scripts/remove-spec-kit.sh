#!/usr/bin/env bash
set -euo pipefail

dry_run=false
yes=false

usage() {
  echo "Usage: $0 [--dry-run] [--yes]" >&2
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) dry_run=true ;;
    --yes) yes=true ;;
    -h | --help) usage ;;
    *) echo "Unknown option: $1" >&2; usage ;;
  esac
  shift
done

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${script_dir}/.." && pwd)"
# shellcheck source=lib/require-tools.sh
source "${script_dir}/lib/require-tools.sh"

strip_py="${script_dir}/lib/strip-stack-region.py"
marker_files=(
  AGENTS.md
  TEMPLATE.md
  .cursor/rules/skills-location.mdc
)

command_files=(
  .cursor/commands/do-analyse-after-tasks.md
  .cursor/commands/do-implement.md
  .cursor/commands/do-converge-after-implement.md
)

spec_removed() {
  ! jq -e '.features["ghcr.io/markheydon/devcontainer-features/spec-kit:1"]' \
    "${ROOT}/.devcontainer/devcontainer.json" >/dev/null 2>&1
}

run_rm() {
  local target="$1"
  if $dry_run; then
    echo "[dry-run] Would remove ${target}"
  elif [[ -e "${target}" ]]; then
    rm -rf "${target}"
    echo "Removed ${target}"
  fi
}

if spec_removed; then
  echo "Spec Kit stack already removed; nothing to do."
  exit 0
fi

if ! $yes && ! $dry_run; then
  read -r -p "Remove Spec Kit stack from ${ROOT}? [y/N] " reply
  case "${reply}" in
    [yY] | [yY][eE][sS]) ;;
    *) echo "Aborted."; exit 1 ;;
  esac
fi

require_stack_tools

dc="${ROOT}/.devcontainer/devcontainer.json"

if $dry_run; then
  echo "[dry-run] Would remove spec-kit feature from ${dc}"
else
  tmp="$(mktemp)"
  jq 'del(.features["ghcr.io/markheydon/devcontainer-features/spec-kit:1"])' "${dc}" >"${tmp}"
  mv "${tmp}" "${dc}"
fi

for rel in "${marker_files[@]}"; do
  path="${ROOT}/${rel}"
  if [[ ! -f "${path}" ]]; then
    continue
  fi
  if $dry_run; then
    python3 "${strip_py}" --dry-run SPECKIT "${path}"
  else
    python3 "${strip_py}" SPECKIT "${path}"
  fi
done

for rel in "${command_files[@]}"; do
  run_rm "${ROOT}/${rel}"
done

run_rm "${ROOT}/.specify"
run_rm "${ROOT}/specs"

if compgen -G "${ROOT}/.cursor/skills/speckit-*" >/dev/null; then
  for path in "${ROOT}"/.cursor/skills/speckit-*; do
    run_rm "${path}"
  done
fi

if $dry_run; then
  echo "[dry-run] Done. Run without --dry-run to apply."
else
  echo "Spec Kit stack removed. Commit changes, then run build/test."
fi