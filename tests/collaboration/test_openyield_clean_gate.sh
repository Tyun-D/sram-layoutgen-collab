#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
SOURCE_OPENYIELD_ROOT="${OPENYIELD_SOURCE_ROOT:-}"
CHECKER="$REPO_ROOT/collaboration/team_b/ENVIRONMENT_CHECK.sh"
REQUIRED_OPENYIELD_COMMIT="1c34428d8b913963c4971d093b1a7c2df97a2509"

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

make_openyield_clone() {
  local target="$1"
  git clone --quiet "$SOURCE_OPENYIELD_ROOT" "$target"
  git -C "$target" checkout --quiet "$REQUIRED_OPENYIELD_COMMIT"
}

make_openyield_clone "$tmpdir/openyield_clean"
TEAM_B_PROJECT_ROOT="$tmpdir/repo" OPENYIELD_ROOT="$tmpdir/openyield_clean" "$CHECKER" >/dev/null

make_openyield_clone "$tmpdir/openyield_untracked"
touch "$tmpdir/openyield_untracked/UNTRACKED_TEST_FILE"
if TEAM_B_PROJECT_ROOT="$tmpdir/repo" OPENYIELD_ROOT="$tmpdir/openyield_untracked" "$CHECKER" >/dev/null 2>&1; then
  echo "OpenYield untracked mutation unexpectedly passed" >&2
  exit 1
fi

make_openyield_clone "$tmpdir/openyield_tracked"
python3 - "$tmpdir/openyield_tracked" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1]) / "README.md"
path.write_text(path.read_text(encoding="utf-8") + "\ntracked mutation\n", encoding="utf-8")
PY
if TEAM_B_PROJECT_ROOT="$tmpdir/repo" OPENYIELD_ROOT="$tmpdir/openyield_tracked" "$CHECKER" >/dev/null 2>&1; then
  echo "OpenYield tracked mutation unexpectedly passed" >&2
  exit 1
fi

make_openyield_clone "$tmpdir/openyield_wrong_head"
git -C "$tmpdir/openyield_wrong_head" checkout --quiet HEAD~1
if TEAM_B_PROJECT_ROOT="$tmpdir/repo" OPENYIELD_ROOT="$tmpdir/openyield_wrong_head" "$CHECKER" >/dev/null 2>&1; then
  echo "OpenYield wrong HEAD unexpectedly passed" >&2
  exit 1
fi

echo "test_openyield_clean_gate=PASS"
