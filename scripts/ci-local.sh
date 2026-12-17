#!/usr/bin/env bash
# Run the local CI of every submodule, or only the ones named.
# Usage: bash scripts/ci-local.sh [--install-hooks] [aihubproject|cookie-banner-system|registry|sitebase ...]
# Every project runs even if an earlier one fails. Needs Docker running (registry, sitebase).
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

ALL=(aihubproject cookie-banner-system registry sitebase)

if [[ "${1:-}" == "--install-hooks" ]]; then
  for project in "${ALL[@]}"; do
    [[ -f "$project/.githooks/pre-push" ]] || continue
    git -C "$project" config core.hooksPath .githooks && echo "pre-push hook on: $project"
  done
  exit 0
fi

run_project() {
  case "$1" in
    sitebase) (cd sitebase && node scripts/ci-local.cjs --e2e) ;;
    aihubproject | cookie-banner-system | registry) (cd "$1" && bash scripts/ci-local.sh) ;;
    *) echo "[ERROR] Unknown project: $1"; return 1 ;;
  esac
}

targets=("$@")
((${#targets[@]})) || targets=("${ALL[@]}")

summary=()
failed=0
for project in "${targets[@]}"; do
  printf '\n######## %s\n' "$project"
  if run_project "$project"; then
    summary+=("pass  $project")
  else
    summary+=("FAIL  $project")
    failed=1
  fi
done

printf '\nLocal CI summary\n'
printf '  %s\n' "${summary[@]}"
exit "$failed"
