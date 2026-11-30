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
  .cursor/rules/csharp.mdc
  .cursor/rules/testing.mdc
)

aspire_removed() {
  [[ ! -f "${ROOT}/.cursor/rules/apphost.mdc" ]] &&
    ! jq -e '.features["ghcr.io/markheydon/devcontainer-features/aspire-cli:1"]' \
      "${ROOT}/.devcontainer/devcontainer.json" >/dev/null 2>&1
}

run() {
  if $dry_run; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

if aspire_removed; then
  echo "Aspire stack already removed; nothing to do."
  exit 0
fi

if ! $yes && ! $dry_run; then
  read -r -p "Remove Aspire stack from ${ROOT}? [y/N] " reply
  case "${reply}" in
    [yY] | [yY][eE][sS]) ;;
    *) echo "Aborted."; exit 1 ;;
  esac
fi

require_stack_tools

dc="${ROOT}/.devcontainer/devcontainer.json"
settings="${ROOT}/.cursor/settings.json"

if $dry_run; then
  echo "[dry-run] Would edit ${dc} (features, extensions, postStartCommand, hostRequirements)"
  echo "[dry-run] Would edit ${settings} (remove aspire-skills/aspire)"
  echo "[dry-run] Would delete .cursor/rules/apphost.mdc"
else
  tmp="$(mktemp)"
  jq '
    del(.features["ghcr.io/markheydon/devcontainer-features/aspire-cli:1"]) |
    del(.features["ghcr.io/devcontainers/features/docker-in-docker:4"]) |
    del(.features["ghcr.io/devcontainers/features/azure-cli:1"]) |
    .postStartCommand = "dotnet dev-certs https --trust" |
    .hostRequirements = {"cpus": 2, "memory": "8gb", "storage": "16gb"} |
    .customizations.vscode.extensions |= map(select(. != "microsoft-aspire.aspire-vscode"))
  ' "${dc}" >"${tmp}"
  mv "${tmp}" "${dc}"

  tmp="$(mktemp)"
  jq 'del(.plugins["aspire-skills/aspire"])' "${settings}" >"${tmp}"
  mv "${tmp}" "${settings}"

  rm -f "${ROOT}/.cursor/rules/apphost.mdc"
fi

for rel in "${marker_files[@]}"; do
  path="${ROOT}/${rel}"
  if [[ ! -f "${path}" ]]; then
    continue
  fi
  if $dry_run; then
    python3 "${strip_py}" --dry-run ASPIRE "${path}"
  else
    python3 "${strip_py}" ASPIRE "${path}"
  fi
done

csharp_mdc="${ROOT}/.cursor/rules/csharp.mdc"
if [[ -f "${csharp_mdc}" ]] && ! $dry_run; then
  if ! grep -q '\*\*Scoped rules:\*\*' "${csharp_mdc}"; then
    printf '\n**Scoped rules:** Tests → [testing.mdc](testing.mdc).\n' >>"${csharp_mdc}"
    echo "Added test-only scoped rules to ${csharp_mdc}"
  fi
fi

if $dry_run; then
  echo "[dry-run] Done. Run without --dry-run to apply."
else
  echo "Aspire stack removed. Commit changes, then run:"
  echo "  bash scripts/verify-no-em-dash.sh"
  echo "  dotnet build ImportToPlanner.slnx -c Release -warnaserror"
  echo "  dotnet test ImportToPlanner.slnx -c Release --no-build"
fi