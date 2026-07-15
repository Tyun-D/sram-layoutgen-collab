#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
SOURCE_OPENYIELD_ROOT="${OPENYIELD_SOURCE_ROOT:-}"
CHECKER="$REPO_ROOT/collaboration/team_b/ENVIRONMENT_CHECK.sh"

[[ -n "$SOURCE_OPENYIELD_ROOT" ]] || {
  echo "set OPENYIELD_SOURCE_ROOT to a clean OpenYield checkout" >&2
  exit 1
}

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

cp -a "$REPO_ROOT" "$tmpdir/repo"
git clone --quiet "$SOURCE_OPENYIELD_ROOT" "$tmpdir/openyield"

bash -lc "
  set -euo pipefail
  cd '$tmpdir/repo'
  git checkout --quiet --orphan newroot
  git rm -rf --quiet . >/dev/null 2>&1 || true
  printf 'orphan\n' > ORPHAN.txt
  git add ORPHAN.txt
  git -c user.name='Test' -c user.email='test@example.com' commit --quiet -m 'orphan'
  git branch -M collab/team-b-control-support
"

if TEAM_B_PROJECT_ROOT="$tmpdir/repo" OPENYIELD_ROOT="$tmpdir/openyield" "$CHECKER" >/dev/null 2>&1; then
  echo "non-ancestor Team-B branch unexpectedly passed" >&2
  exit 1
fi

echo "test_team_b_base_ancestor_gate=PASS"
