#!/usr/bin/env bash
# Inject terraform-docs into the README of every module (config: .terraform-docs.yml).
# Shared by `mise run docs`, the pre-commit hook and `mise run docs:check` in CI.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

for mod in modules/*/*/; do
  [ -f "$mod/variables.tf" ] || continue
  terraform-docs --config "$root/.terraform-docs.yml" "$mod" >/dev/null
  echo "→ $mod"
done
