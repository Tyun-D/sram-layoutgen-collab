#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${OPENYIELD_ROOT:-}" ]]; then
  echo "ERROR: set OPENYIELD_ROOT to your own OpenYield checkout path" >&2
  exit 1
fi

LOCKED_COMMIT="1c34428d8b913963c4971d093b1a7c2df97a2509"
REPO_URL="https://github.com/ShenShan123/OpenYield.git"

if [[ ! -d "$OPENYIELD_ROOT/.git" ]]; then
  git clone "$REPO_URL" "$OPENYIELD_ROOT"
fi

git -C "$OPENYIELD_ROOT" fetch --all --tags
git -C "$OPENYIELD_ROOT" checkout "$LOCKED_COMMIT"
HEAD_SHA="$(git -C "$OPENYIELD_ROOT" rev-parse HEAD)"
if [[ "$HEAD_SHA" != "$LOCKED_COMMIT" ]]; then
  echo "ERROR: OpenYield HEAD mismatch: $HEAD_SHA" >&2
  exit 1
fi
echo "OPENYIELD_ROOT=$OPENYIELD_ROOT"
echo "OPENYIELD_HEAD=$HEAD_SHA"
