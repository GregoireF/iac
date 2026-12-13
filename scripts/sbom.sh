#!/usr/bin/env bash
# CycloneDX SBOM of iac's toolchain and dependencies (`mise run sbom`, release.yml):
#   - what Trivy reads in the tree: the locks of the Python tools (.mise/locks/*/uv.lock);
#   - every tool of mise.toml at its pinned version, with the checksum and URL mise.lock records
#     for linux-x64 (Trivy does not read mise.lock);
#   - the OpenTofu providers of each stack's .terraform.lock.hcl;
#   - the Helm charts Flux pulls (OCIRepository objects of kubernetes/).
# Usage: scripts/sbom.sh <output.cdx.json> [version]
set -euo pipefail

out="${1:?usage: scripts/sbom.sh <output.cdx.json> [version]}"
version="${2:-$(git describe --tags --always 2>/dev/null || echo unknown)}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

# an SBOM left in the tree by an earlier run is not a dependency
trivy fs --quiet --format cyclonedx --skip-files '**/*.cdx.json' --output "$tmp/trivy.json" .

# mise.lock: "<tool>\t<checksum>\t<url>" for linux-x64, when the lock has that platform
awk '
  /^\[tools\."[^"]+"\."platforms\.linux-x64"\]$/ { split($0, p, "\""); tool = p[2]; next }
  /^\[/ { tool = "" }
  tool != "" && /^checksum = / { gsub(/"/, "", $3); sum[tool] = $3 }
  tool != "" && /^url = /      { gsub(/"/, "", $3); url[tool] = $3 }
  END { for (t in sum) print t "\t" sum[t] "\t" url[t] }
' mise.lock | jq -R 'split("\t") | {(.[0]): {checksum: .[1], url: .[2]}}' | jq -s 'add // {}' > "$tmp/lock.json"

mise ls --current --json | jq --slurpfile lock "$tmp/lock.json" '
  def parts: if contains(":") then split(":") else ["core", .] end;
  def purl($id; $v):
    ($id | parts) as [$backend, $name]
    | if $backend == "aqua" or $backend == "github" then "pkg:github/\($name)@\($v)"
      elif $backend == "pipx" then "pkg:pypi/\($name | ascii_downcase)@\($v)"
      else "pkg:generic/\($name)@\($v)" end;
  [to_entries[] | .key as $id | .value[0].version as $v | ($lock[0][$id] // {}) as $l
   | {type: "application", "bom-ref": purl($id; $v), name: ($id | parts[1]), version: $v,
      purl: purl($id; $v), properties: [{name: "mise:backend", value: $id}]}
     + (if $l.checksum then {hashes: [{alg: "SHA-256", content: ($l.checksum | sub("^sha256:"; ""))}]} else {} end)
     + (if $l.url then {externalReferences: [{type: "distribution", url: $l.url}]} else {} end)]
' > "$tmp/tools.json"

# .terraform.lock.hcl: one component per provider and stack
for lock in terraform/*/.terraform.lock.hcl; do
  awk -v stack="$(basename "$(dirname "$lock")")" '
    /^provider "/ { split($0, p, "\""); provider = p[2] }
    provider != "" && $1 == "version" { gsub(/"/, "", $3); print stack "\t" provider "\t" $3; provider = "" }
  ' "$lock"
done | jq -R 'split("\t") as [$stack, $provider, $v] | ($provider | split("/")) as [$host, $ns, $name]
  | {type: "library", "bom-ref": "pkg:generic/\($ns)/\($name)@\($v)?stack=\($stack)",
     group: $ns, name: $name, version: $v, purl: "pkg:generic/\($ns)/\($name)@\($v)",
     externalReferences: [{type: "distribution", url: "https://\($host)/v1/providers/\($ns)/\($name)/\($v)/download"}],
     properties: [{name: "opentofu:provider", value: $provider}, {name: "opentofu:stack", value: $stack}]}' |
  jq -s . > "$tmp/providers.json"

# Flux OCIRepository objects pulling from a public registry (the local one is iac's own manifests)
grep -rl --include='*.yaml' '^kind: OCIRepository' kubernetes | sort | while read -r f; do
  awk '$1 == "url:" { url = $2 } $1 == "tag:" { tag = $2 } $1 == "digest:" { digest = $2 }
    END { print url "\t" tag "\t" digest }' "$f"
done | grep -v 'k3d-iac-registry' | jq -R 'split("\t") as [$url, $tag, $digest]
  | ($url | sub("^oci://"; "")) as $repo | ($repo | split("/") | last) as $name
  | {type: "library", "bom-ref": "pkg:oci/\($name)?repository_url=\($repo)&tag=\($tag)", name: $name, version: $tag,
     purl: "pkg:oci/\($name)?repository_url=\($repo)&tag=\($tag)",
     properties: [{name: "flux:source", value: $url}]}
     + (if $digest != "" then {hashes: [{alg: "SHA-256", content: ($digest | sub("^sha256:"; ""))}]} else {} end)' |
  jq -s . > "$tmp/charts.json"

jq --arg version "$version" --slurpfile tools "$tmp/tools.json" --slurpfile providers "$tmp/providers.json" \
  --slurpfile charts "$tmp/charts.json" '
  .metadata.component |= (.name = "iac" | .version = $version
    | .purl = "pkg:github/GregoireF/iac@\($version)")
  | .components = ((.components // []) + $tools[0] + $providers[0] + $charts[0])
' "$tmp/trivy.json" > "$out"

echo "$out: $(jq '.components | length' "$out") components ($(jq length "$tmp/tools.json") tools, $(jq length "$tmp/providers.json") providers, $(jq length "$tmp/charts.json") charts)"
