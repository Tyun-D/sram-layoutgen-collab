from __future__ import annotations

import csv
import json
import subprocess
from pathlib import Path


REPO_ROOT = Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip())
AVAILABILITY_CSV = REPO_ROOT / "collaboration/team_b/TEAM_B_EXISTING_GDS_AVAILABILITY.csv"
TEAM_B_STATUS = REPO_ROOT / "collaboration/team_b/TEAM_B_STATUS.json"
METADATA_INVENTORY = REPO_ROOT / "docs/mapping/openyield_module_gds_inventory.csv"


rows = list(csv.DictReader(AVAILABILITY_CSV.read_text(encoding="utf-8").splitlines()))
assert len(rows) == 3, len(rows)
assert METADATA_INVENTORY.is_file()

for row in rows:
    assert row["module"] == "delay_chain"
    assert row["bytes_in_lightweight_repository"] == "false"
    assert row["metadata_inventory_present"] == "true"
    assert row["byte_level_parse_allowed"] == "false"
    assert row["current_decision"] == "CANDIDATE_BYTES_NOT_INCLUDED_METADATA_ONLY"
    assert row["transfer_required_before_byte_level_qualification"] == "true"
    assert not (REPO_ROOT / row["recorded_original_relative_path"]).exists()

status = json.loads(TEAM_B_STATUS.read_text(encoding="utf-8"))
assert status["current_status"] == "NOT_STARTED"
assert status["gds_generation_allowed"] is False

print("test_missing_candidate_availability=PASS")
