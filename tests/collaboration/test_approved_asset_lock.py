from __future__ import annotations

import csv
import hashlib
import os
import subprocess
import tempfile
from pathlib import Path


REPO_ROOT = Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip())
CHECKER = REPO_ROOT / "collaboration/team_b/ENVIRONMENT_CHECK.sh"
openyield_source_env = os.environ.get("OPENYIELD_SOURCE_ROOT")
assert openyield_source_env, "set OPENYIELD_SOURCE_ROOT to a clean OpenYield checkout"
OPENYIELD_SOURCE = Path(openyield_source_env)
LOCK_CSV = REPO_ROOT / "collaboration/APPROVED_REUSABLE_ASSET_LOCK.csv"
EXPECTED_OPENYIELD_COMMIT = "1c34428d8b913963c4971d093b1a7c2df97a2509"


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def clone_openyield(target: Path) -> None:
    subprocess.run(["git", "clone", "--quiet", str(OPENYIELD_SOURCE), str(target)], check=True)
    subprocess.run(["git", "-C", str(target), "checkout", "--quiet", EXPECTED_OPENYIELD_COMMIT], check=True)


def copy_repo(target: Path) -> None:
    subprocess.run(["cp", "-a", str(REPO_ROOT), str(target)], check=True)
    subprocess.run(["git", "-C", str(target), "switch", "--quiet", "collab/team-b-control-support"], check=True)
    subprocess.run(["git", "-C", str(target), "add", "-u"], check=True)
    extra = subprocess.check_output(
        ["git", "-C", str(target), "ls-files", "--others", "--exclude-standard"],
        text=True,
    ).splitlines()
    if extra:
        subprocess.run(["git", "-C", str(target), "add", "--", *extra], check=True)
    status = subprocess.check_output(["git", "-C", str(target), "status", "--short"], text=True).strip()
    if status:
        subprocess.run(
            ["git", "-C", str(target), "-c", "user.name=Test", "-c", "user.email=test@example.com", "commit", "--quiet", "-m", "test baseline"],
            check=True,
        )


def run_checker(repo: Path, openyield: Path) -> subprocess.CompletedProcess[str]:
    env = os.environ.copy()
    env["TEAM_B_PROJECT_ROOT"] = str(repo)
    env["OPENYIELD_ROOT"] = str(openyield)
    return subprocess.run([str(CHECKER)], text=True, capture_output=True, env=env)


rows = list(csv.DictReader(LOCK_CSV.read_text(encoding="utf-8").splitlines()))
assert len(rows) == 12, len(rows)
for row in rows:
    asset_path = REPO_ROOT / row["relative_path"]
    assert asset_path.is_file(), asset_path
    assert sha256(asset_path) == row["sha256"], asset_path

with tempfile.TemporaryDirectory() as tmp:
    tmp_path = Path(tmp)

    missing_repo = tmp_path / "missing_repo"
    copy_repo(missing_repo)
    missing_openyield = tmp_path / "missing_openyield"
    clone_openyield(missing_openyield)
    missing_target = rows[0]["relative_path"]
    subprocess.run(["git", "-C", str(missing_repo), "rm", "--quiet", missing_target], check=True)
    subprocess.run(
        ["git", "-C", str(missing_repo), "-c", "user.name=Test", "-c", "user.email=test@example.com", "commit", "--quiet", "-m", "remove asset"],
        check=True,
    )
    result = run_checker(missing_repo, missing_openyield)
    assert result.returncode != 0, result.stdout + result.stderr

    sha_repo = tmp_path / "sha_repo"
    copy_repo(sha_repo)
    sha_openyield = tmp_path / "sha_openyield"
    clone_openyield(sha_openyield)
    mutate_target = sha_repo / rows[1]["relative_path"]
    mutate_target.write_bytes(mutate_target.read_bytes() + b"\nsha mutation\n")
    subprocess.run(["git", "-C", str(sha_repo), "add", rows[1]["relative_path"]], check=True)
    subprocess.run(
        ["git", "-C", str(sha_repo), "-c", "user.name=Test", "-c", "user.email=test@example.com", "commit", "--quiet", "-m", "mutate asset"],
        check=True,
    )
    result = run_checker(sha_repo, sha_openyield)
    assert result.returncode != 0, result.stdout + result.stderr

print("test_approved_asset_lock=PASS")
