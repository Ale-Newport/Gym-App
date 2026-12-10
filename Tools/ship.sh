#!/usr/bin/env bash
# Ships a change in one command: branch, commit, push, and a pull request that merges itself as soon
# as the required CI checks pass. Only the repository owner can do this; anyone else cannot push.
#
#   Tools/ship.sh "fix: what changes for the user" path/to/file another/file
#   Tools/ship.sh "docs: …"                      # ships what is already staged (git add)
#
# Only the files named (or already staged) are committed, so local-only edits stay local.
set -euo pipefail

msg="${1:-}"
if [[ -z "$msg" ]]; then
  echo 'usage: Tools/ship.sh "type: what changes" [files...]' >&2
  exit 2
fi
shift
cd "$(git rev-parse --show-toplevel)"

(( $# )) && git add -- "$@"
if git diff --cached --quiet; then
  echo "ship: nothing to ship — name the files, or stage them with git add" >&2
  exit 1
fi

branch="$(git branch --show-current)"
if [[ "$branch" == "main" ]]; then
  slug="$(printf '%s' "$msg" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g' | cut -c1-48)"
  branch="ship/${slug%-}-$(date +%Y%m%d%H%M)"
  git switch -q -c "$branch"
fi

git commit -q -m "$msg"
git push -q -u origin "$branch"
if ! gh pr view "$branch" >/dev/null 2>&1; then
  gh pr create --base main --head "$branch" --title "$msg" --body "Shipped with \`Tools/ship.sh\`." >/dev/null
fi
gh pr merge "$branch" --auto --merge >/dev/null
echo "ship: $(gh pr view "$branch" --json url --jq .url) merges itself once CI is green"

git switch -q main
