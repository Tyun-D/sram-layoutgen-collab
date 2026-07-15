#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
SOURCE_OPENYIELD_ROOT="${OPENYIELD_SOURCE_ROOT:-}"
CHECKER="$REPO_ROOT/collaboration/team_b/ENVIRONMENT_CHECK.sh"
REQUIRED_BRANCH="collab/team-b-control-support"
F6_BASE="f6b9777e1779cdf1d62669add3ff79fa1a2e15c7"
F7_REQUIRED="f7d404b091f7a87d7ec42b0c540b6c29088ff79c"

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
git clone --quiet "$SOURCE_OPENYIELD_ROOT" "$tmpdir/openyield"

run_checker() {
  TEAM_B_PROJECT_ROOT="$1" OPENYIELD_ROOT="$2" "$CHECKER" >/dev/null 2>&1
}

git -C "$tmpdir/repo" switch --quiet "$REQUIRED_BRANCH"
seal_repo_copy "$tmpdir/repo"
run_checker "$tmpdir/repo" "$tmpdir/openyield"

f6_only_dir="$tmpdir/f6_only"
git clone --quiet "$REPO_ROOT" "$f6_only_dir"
git -C "$f6_only_dir" checkout --quiet "$F6_BASE"
git -C "$f6_only_dir" switch --quiet -c "$REQUIRED_BRANCH"
if run_checker "$f6_only_dir" "$tmpdir/openyield"; then
  echo "f6-only branch unexpectedly passed" >&2
  exit 1
fi

wrong_branch_dir="$tmpdir/wrong_branch"
git clone --quiet "$REPO_ROOT" "$wrong_branch_dir"
git -C "$wrong_branch_dir" checkout --quiet "$F7_REQUIRED"
git -C "$wrong_branch_dir" switch --quiet -c main_copy
if run_checker "$wrong_branch_dir" "$tmpdir/openyield"; then
  echo "wrong branch unexpectedly passed" >&2
  exit 1
fi

team_b_dir="$tmpdir/team_b_ok"
git clone --quiet "$REPO_ROOT" "$team_b_dir"
git -C "$team_b_dir" switch --quiet "$REQUIRED_BRANCH"
run_checker "$team_b_dir" "$tmpdir/openyield"

echo "test_team_b_r1_ancestor_gate=PASS"
