#!/usr/bin/env bash
# Commit message policy (docs/adr/0002-solo-flow.md): one accountable author per commit.
#   - Conventional Commits as utils' norms define them (modules/github/repository/norms.json):
#     header pattern (optional leading gitmoji), header and subject lengths, body width (lines
#     holding a URL and trailers excepted); subject not capitalised and without a final period
#   - no co-author / generated-by / assisted-by trailer, no "Generated with [tool](link)" footer
#   - Developer Certificate of Origin: a "Signed-off-by:" trailer is required (git commit -s);
#     with --author, it must be that author's own sign-off
# Usage: check-commit-msg.sh [--trailers-only] [--author "Name <email>"] <commit-message-file>
#   commit-msg hook (pre-commit passes the file), `mise run commits`, commit-policy.yml.
#   --trailers-only: trailer/footer rule only (bot commits, which cannot sign off).
set -euo pipefail

fail() { echo "commit-msg: $*" >&2; exit 1; }

trailers_only=0
author=""
while [ $# -gt 1 ]; do
  case "$1" in
    --trailers-only) trailers_only=1; shift ;;
    --author) author="$2"; shift 2 ;;
    *) break ;;
  esac
done
msg_file="${1:?usage: check-commit-msg.sh [--trailers-only] [--author \"Name <email>\"] <commit-message-file>}"
msg="$(grep -v '^#' "$msg_file" || true)"

forbidden='^(co-authored-by|generated-by|assisted-by):|^.{0,8}generated with \[[^]]+\]\(https?://'
if grep -qiE "$forbidden" <<<"$msg"; then
  echo "commit-msg: co-author or generated-by attribution found — this repository has a single human author." >&2
  grep -iE "$forbidden" <<<"$msg" >&2
  exit 1
fi

[ "$trailers_only" -eq 1 ] && exit 0

# Conventional Commits. Like commitlint, merge, revert and fixup/squash messages are not checked.
header="$(head -n1 <<<"$msg")"
if ! grep -qE '^(Merge |Revert "|fixup! |squash! )' <<<"$header"; then
  norms="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/modules/github/repository/norms.json"
  command -v jq >/dev/null || fail "jq is required to read $norms"
  # jq's regex engine (Oniguruma) understands the norms' pattern as written: (?:…), \S.
  jq -e --arg h "$header" '.commits.headerPattern as $p | $h | test($p)' "$norms" >/dev/null ||
    fail "header must be '<type>(<scope>): <subject>' with type in: $(jq -r '[.commits.types[].name] | join(", ")' "$norms") — got: $header"
  read -r header_max subject_max body_width < <(jq -r '.commits | "\(.headerMaxLength) \(.subjectMaxLength) \(.bodyWidth)"' "$norms")
  subject="${header#*: }"
  [[ "$subject" =~ ^[A-Z] ]] && fail "subject must not start with a capital letter: $subject"
  [[ "$subject" == *. ]] && fail "subject must not end with a period: $subject"
  [ "${#header}" -le "$header_max" ] || fail "header is ${#header} characters, the limit is $header_max"
  [ "${#subject}" -le "$subject_max" ] || fail "subject is ${#subject} characters, the limit is $subject_max"
  long="$(tail -n +2 <<<"$msg" | awk -v w="$body_width" 'length > w && !/:\/\// && !/^[A-Za-z][A-Za-z-]*: / { print NR + 1 ": " length " characters" }')"
  [ -z "$long" ] || fail "body lines longer than $body_width characters (line: length): $long"
fi

if ! grep -qE '^Signed-off-by: .+ <.+>$' <<<"$msg"; then
  echo "commit-msg: missing 'Signed-off-by:' trailer — commit with: git commit -s" >&2
  exit 1
fi

if [ -n "$author" ] && ! grep -qxF "Signed-off-by: $author" <<<"$msg"; then
  echo "commit-msg: the sign-off must be the author's own (expected 'Signed-off-by: $author')." >&2
  exit 1
fi
