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

seal_repo_copy() {
  local repo="$1"
  git -C "$repo" add -u
  if git -C "$repo" ls-files --others --exclude-standard -z | grep -qz .; then
    git -C "$repo" ls-files --others --exclude-standard -z | xargs -0 git -C "$repo" add --
  fi
  if [[ -n "$(git -C "$repo" status --short)" ]]; then
    git -C "$repo" -c user.name='Test' -c user.email='test@example.com' commit --quiet -m 'test baseline'
  fi
}

cp -a "$REPO_ROOT" "$tmpdir/repo"
git -C "$tmpdir/repo" switch --quiet collab/team-b-control-support
seal_repo_copy "$tmpdir/repo"
git clone --quiet "$SOURCE_OPENYIELD_ROOT" "$tmpdir/openyield"

TEAM_B_PROJECT_ROOT="$tmpdir/repo" OPENYIELD_ROOT="$tmpdir/openyield" "$CHECKER" >/dev/null

if TEAM_B_PROJECT_ROOT="$tmpdir/repo" OPENYIELD_ROOT="$tmpdir/openyield" bash -lc "cd '$tmpdir/repo' && git switch --quiet main && '$CHECKER'" >/dev/null 2>&1; then
  echo "wrong branch unexpectedly passed" >&2
  exit 1
fi

python3 - "$tmpdir/repo" <<'PY'
from pathlib import Path
import sys
Path(sys.argv[1], "README_COLLABORATION.md").write_text("dirty\n", encoding="utf-8")
PY
if TEAM_B_PROJECT_ROOT="$tmpdir/repo" OPENYIELD_ROOT="$tmpdir/openyield" "$CHECKER" >/dev/null 2>&1; then
  echo "dirty project unexpectedly passed" >&2
  exit 1
fi

echo "test_team_b_environment_lock=PASS"
