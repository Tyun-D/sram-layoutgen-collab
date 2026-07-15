#!/usr/bin/env bash
set -euo pipefail

readonly REQUIRED_BRANCH="collab/team-b-control-support"
readonly ORIGINAL_SNAPSHOT_BASE_COMMIT="f6b9777e1779cdf1d62669add3ff79fa1a2e15c7"
readonly REQUIRED_STARTUP_HARDENING_ANCESTOR="f7d404b091f7a87d7ec42b0c540b6c29088ff79c"
readonly REQUIRED_OPENYIELD_COMMIT="1c34428d8b913963c4971d093b1a7c2df97a2509"

fail() {
  echo "ERROR: $*" >&2
  exit 1
}

require_tool() {
  command -v "$1" >/dev/null 2>&1 || fail "missing required tool: $1"
}

canonical_path() {
  python3 - "$1" <<'PY'
import os
import sys
print(os.path.realpath(sys.argv[1]))
PY
}

check_repo_root() {
  local probe_root script_root git_root expected_root
  script_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
  if [[ -n "${TEAM_B_PROJECT_ROOT:-}" ]]; then
    probe_root="$TEAM_B_PROJECT_ROOT"
    expected_root="$(canonical_path "$TEAM_B_PROJECT_ROOT")"
  else
    probe_root="$script_root"
    expected_root="$(canonical_path "$script_root")"
  fi
  git_root="$(git -C "$probe_root" rev-parse --show-toplevel)"
  git_root="$(canonical_path "$git_root")"
  [[ "$git_root" == "$expected_root" ]] || fail "TEAM_B_PROJECT_ROOT must equal the current Git repository root"
  TEAM_B_PROJECT_ROOT="$git_root"
  export TEAM_B_PROJECT_ROOT
}

check_project_branch_and_history() {
  local branch head
  branch="$(git -C "$TEAM_B_PROJECT_ROOT" branch --show-current)"
  head="$(git -C "$TEAM_B_PROJECT_ROOT" rev-parse HEAD)"
  [[ "$branch" == "$REQUIRED_BRANCH" ]] || fail "expected branch $REQUIRED_BRANCH, got $branch"
  git -C "$TEAM_B_PROJECT_ROOT" merge-base --is-ancestor "$REQUIRED_STARTUP_HARDENING_ANCESTOR" HEAD || fail "required startup hardening ancestor is not an ancestor of HEAD"
  echo "project_branch=$branch"
  echo "project_head=$head"
  echo "original_snapshot_base_commit=$ORIGINAL_SNAPSHOT_BASE_COMMIT"
  echo "required_startup_hardening_ancestor=$REQUIRED_STARTUP_HARDENING_ANCESTOR"
}

check_project_clean() {
  local status
  status="$(git -C "$TEAM_B_PROJECT_ROOT" status --porcelain --untracked-files=all)"
  [[ -z "$status" ]] || fail "project repository must be globally clean before startup"
  echo "project_clean=PASS"
}

check_openyield_clean() {
  [[ -n "${OPENYIELD_ROOT:-}" ]] || fail "set OPENYIELD_ROOT"
  OPENYIELD_ROOT="$(canonical_path "$OPENYIELD_ROOT")"
  export OPENYIELD_ROOT
  [[ -d "$OPENYIELD_ROOT/.git" ]] || fail "OPENYIELD_ROOT is not a Git repository"
  local head status
  head="$(git -C "$OPENYIELD_ROOT" rev-parse HEAD)"
  [[ "$head" == "$REQUIRED_OPENYIELD_COMMIT" ]] || fail "OpenYield HEAD mismatch"
  status="$(git -C "$OPENYIELD_ROOT" status --porcelain --untracked-files=all)"
  [[ -z "$status" ]] || fail "OpenYield working tree must be globally clean"
  echo "openyield_head=$head"
  echo "openyield_clean=PASS"
}

check_approved_assets() {
  local lock_file line_no=0 logical_role physical_cell relpath expected_sha reusable_status immutable allowed_usage resolved actual_sha
  lock_file="$TEAM_B_PROJECT_ROOT/collaboration/APPROVED_REUSABLE_ASSET_LOCK.csv"
  [[ -f "$lock_file" ]] || fail "missing asset lock CSV"
  while IFS=, read -r logical_role physical_cell relpath expected_sha reusable_status immutable allowed_usage; do
    line_no=$((line_no + 1))
    if [[ $line_no -eq 1 ]]; then
      continue
    fi
    [[ -n "$relpath" ]] || fail "empty asset path on line $line_no"
    resolved="$(canonical_path "$TEAM_B_PROJECT_ROOT/$relpath")"
    [[ "$resolved" == "$TEAM_B_PROJECT_ROOT/"* ]] || fail "asset path escapes repository root: $relpath"
    [[ -f "$resolved" ]] || fail "asset missing or not a regular file: $relpath"
    actual_sha="$(sha256sum "$resolved" | awk '{print $1}')"
    [[ "$actual_sha" == "$expected_sha" ]] || fail "asset SHA mismatch for $relpath"
    echo "asset_sha_ok=$physical_cell"
  done < "$lock_file"
}

check_team_b_status() {
  python3 - "$TEAM_B_PROJECT_ROOT/collaboration/team_b/TEAM_B_STATUS.json" <<'PY'
import json
import sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as fh:
    data = json.load(fh)

expected = {
    "current_status": "NOT_STARTED",
    "gds_generation_allowed": False,
    "main_project_ledgers_write_allowed": False,
    "reusable_release_allowed": False,
}
for key, value in expected.items():
    if data.get(key) != value:
        raise SystemExit(f"TEAM_B_STATUS mismatch: {key}={data.get(key)!r}")
print("team_b_status=PASS")
PY
}

check_forbidden_artifacts() {
  local found
  found="$(find "$TEAM_B_PROJECT_ROOT" \
    -path "$TEAM_B_PROJECT_ROOT/.git" -prune -o \
    -type f \
    \( -name '*.tar.gz' -o -name '*.bundle' -o -name '*.patch' -o -name '*.lyrdb' -o -iname '*annotated*.gds' -o -iname '*review_atlas*.gds' \) \
    -print)"
  [[ -z "$found" ]] || fail "forbidden large artifact present in repository"
  echo "forbidden_artifacts=PASS"
}

check_owner_a_paths() {
  local hits owner_root_pattern worktree_pattern combined_pattern
  owner_root_pattern="/data1"
  owner_root_pattern+="/qujh"
  worktree_pattern="worktrees/team_b_"
  worktree_pattern+="control_support"
  combined_pattern="${owner_root_pattern}|${worktree_pattern}"
  hits="$(rg -n "$combined_pattern" "$TEAM_B_PROJECT_ROOT" -g '!.git' || true)"
  [[ -z "$hits" ]] || fail "Owner A absolute path reference detected"
  echo "owner_a_paths=PASS"
}

check_forbidden_path_contract() {
  local line
  while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    [[ "$line" == EXTERNAL_REPOSITORY::* ]] && continue
    echo "forbidden_contract_entry=$line"
  done < "$TEAM_B_PROJECT_ROOT/collaboration/FORBIDDEN_PATHS_TEAM_B.txt"
  echo "forbidden_contract=PASS"
}

main() {
  require_tool git
  require_tool rg
  require_tool sha256sum
  require_tool python3
  check_repo_root
  check_project_branch_and_history
  check_project_clean
  check_openyield_clean
  check_approved_assets
  check_team_b_status
  check_forbidden_artifacts
  check_owner_a_paths
  check_forbidden_path_contract
  echo "environment_check=PASS"
}

main "$@"
