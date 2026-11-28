"""Contract tests for workspace alignment, mirror locks, and CLI availability."""

import hashlib
import json
import shutil
import subprocess
from pathlib import Path

import pytest

REPO_ROOT = Path(__file__).resolve().parent.parent


def test_agents_spec_stamp_is_current() -> None:
    """AGENTS.md spec-hash comment must match its body."""
    result = subprocess.run(
        ["bash", str(REPO_ROOT / "scripts" / "stamp-agents.sh"), "--check"],
        capture_output=True,
        text=True,
        cwd=REPO_ROOT,
    )
    assert result.returncode == 0, result.stdout + result.stderr


def test_people_contract_lock_matches_mirrored_files() -> None:
    """People schema and validator mirrors must match schemas/people-contracts.lock.json."""
    lock_path = REPO_ROOT / "schemas" / "people-contracts.lock.json"
    lock = json.loads(lock_path.read_text(encoding="utf-8"))
    assert lock["spec"] == "agent-toolkit/people-contracts-lock@1"
    for rel_path, meta in lock["files"].items():
        actual_sha = hashlib.sha256((REPO_ROOT / rel_path).read_bytes()).hexdigest()
        assert actual_sha == meta["sha256"], f"Mirror drift in {rel_path}"


def test_retired_runtime_boundaries_documented() -> None:
    """Core docs must point interactive/orchestration runtime to Veasel Code."""
    agents_md = (REPO_ROOT / "AGENTS.md").read_text(encoding="utf-8")
    people_doc = (REPO_ROOT / "docs" / "PEOPLE.md").read_text(encoding="utf-8")
    swarms_doc = (REPO_ROOT / "docs" / "SWARMS.md").read_text(encoding="utf-8")

    assert "veasel-labs/veasel" in agents_md
    assert "core/work" in agents_md
    assert "policy_ceiling" in agents_md
    assert "retired" in people_doc.lower()
    assert "feature_frozen" in swarms_doc


@pytest.mark.parametrize("subcommand", ["goal", "workspace", "memory", "loop", "project"])
def test_agent_toolkit_subcommands_expose_help(subcommand: str) -> None:
    """Installed agent-toolkit binary exposes expected subcommands."""
    bin_path = shutil.which("agent-toolkit")
    if bin_path is None:
        pytest.skip("agent-toolkit not installed")
    result = subprocess.run(
        [bin_path, subcommand, "--help"],
        capture_output=True,
        text=True,
        cwd=REPO_ROOT,
    )
    assert result.returncode == 0, result.stdout + result.stderr
