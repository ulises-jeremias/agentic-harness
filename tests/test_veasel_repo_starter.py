"""Contract tests for the minimal per-repo .veasel/ starter template."""

import json
import subprocess
from pathlib import Path

import jsonschema

REPO_ROOT = Path(__file__).resolve().parent.parent
STARTER_DIR = REPO_ROOT / "templates" / "veasel-repo"


def test_agents_spec_stamp_is_current() -> None:
    """AGENTS.md spec-hash comment must match its body."""
    result = subprocess.run(
        ["bash", str(REPO_ROOT / "scripts" / "stamp-agents.sh"), "--check"],
        capture_output=True,
        text=True,
        cwd=REPO_ROOT,
    )
    assert result.returncode == 0, result.stdout + result.stderr


def test_starter_template_files_exist() -> None:
    """Required per-repo starter template files must exist and be non-empty."""
    expected = [
        STARTER_DIR / "AGENTS.md",
        STARTER_DIR / "README.md",
        STARTER_DIR / ".veasel" / "project.json",
        STARTER_DIR / ".veasel" / "memory.md",
    ]
    for path in expected:
        assert path.is_file(), f"Missing starter file: {path.relative_to(REPO_ROOT)}"
        assert path.read_text(encoding="utf-8").strip(), f"Empty starter file: {path}"


def test_starter_project_json_matches_schema() -> None:
    """templates/veasel-repo/.veasel/project.json must validate against veasel-project.schema.json."""
    schema = json.loads(
        (REPO_ROOT / "schemas" / "veasel-project.schema.json").read_text(encoding="utf-8")
    )
    config = json.loads(
        (STARTER_DIR / ".veasel" / "project.json").read_text(encoding="utf-8")
    )
    jsonschema.Draft202012Validator(schema).validate(config)
    for rel in config.get("copy_files", []):
        assert not rel.startswith("/"), f"copy_files entry must be relative: {rel}"
        assert ".." not in Path(rel).parts, f"copy_files entry must not escape repo: {rel}"


def test_tool_symlinks_exist() -> None:
    """Root tool instruction symlinks must remain intact."""
    for rel in ("CLAUDE.md", "GEMINI.md", ".github/copilot-instructions.md"):
        path = REPO_ROOT / rel
        assert path.exists() or path.is_symlink(), f"Missing tool symlink/file: {rel}"


def test_readme_uses_slim_per_repo_framing() -> None:
    """README.md must present the per-repo .veasel/ starter without legacy global workspace framing."""
    readme = (REPO_ROOT / "README.md").read_text(encoding="utf-8")
    assert ".veasel/project.json" in readme
    assert "templates/veasel-repo" in readme
    assert "agent-toolkit workspace init" not in readme
    assert "agent-toolkit devcompanion" not in readme


def test_legacy_workspace_monolith_removed() -> None:
    """Obsolete L3 workspace monolith paths must not exist."""
    removed = [
        "packs",
        "profiles",
        "people",
        "templates/jobs",
        "schemas/people-contracts.lock.json",
        "bin/workspace-context",
    ]
    for rel in removed:
        assert not (REPO_ROOT / rel).exists(), f"Legacy monolith path still present: {rel}"
