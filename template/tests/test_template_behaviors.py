from __future__ import annotations

import os
import subprocess
from pathlib import Path

from __PACKAGE_NAME__.cli import main


def _run(cmd: list[str], cwd: Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, cwd=cwd, check=True, text=True, capture_output=True)


def test_cli_check_passes_in_project_root() -> None:
    assert main(["check"]) == 0


def test_cli_check_fails_outside_project_root(tmp_path: Path, monkeypatch) -> None:
    monkeypatch.chdir(tmp_path)
    assert main(["check"]) == 1


def test_release_message_first_release_works(tmp_path: Path) -> None:
    repo_root = Path(__file__).resolve().parents[1]
    script = repo_root / ".github" / "release_message.sh"

    env = os.environ.copy()
    env["GIT_AUTHOR_NAME"] = "Template Bot"
    env["GIT_AUTHOR_EMAIL"] = "template@example.com"
    env["GIT_COMMITTER_NAME"] = "Template Bot"
    env["GIT_COMMITTER_EMAIL"] = "template@example.com"

    _run(["git", "init"], cwd=tmp_path)
    _run(["git", "config", "user.name", "Template Bot"], cwd=tmp_path)
    _run(["git", "config", "user.email", "template@example.com"], cwd=tmp_path)

    note = tmp_path / "note.txt"
    note.write_text("initial\n", encoding="utf-8")
    _run(["git", "add", "note.txt"], cwd=tmp_path)
    subprocess.run(
        ["git", "commit", "-m", "Initial commit"],
        cwd=tmp_path,
        env=env,
        check=True,
        text=True,
        capture_output=True,
    )

    output = subprocess.run(
        ["bash", str(script)],
        cwd=tmp_path,
        env=env,
        check=True,
        text=True,
        capture_output=True,
    ).stdout

    assert "Template Bot" in output
    assert "Initial commit" in output


def test_release_message_uses_previous_tag_as_boundary(tmp_path: Path) -> None:
    repo_root = Path(__file__).resolve().parents[1]
    script = repo_root / ".github" / "release_message.sh"

    env = os.environ.copy()
    env["GIT_AUTHOR_NAME"] = "Template Bot"
    env["GIT_AUTHOR_EMAIL"] = "template@example.com"
    env["GIT_COMMITTER_NAME"] = "Template Bot"
    env["GIT_COMMITTER_EMAIL"] = "template@example.com"

    _run(["git", "init"], cwd=tmp_path)
    _run(["git", "config", "user.name", "Template Bot"], cwd=tmp_path)
    _run(["git", "config", "user.email", "template@example.com"], cwd=tmp_path)

    note = tmp_path / "note.txt"
    note.write_text("first\n", encoding="utf-8")
    _run(["git", "add", "note.txt"], cwd=tmp_path)
    subprocess.run(
        ["git", "commit", "-m", "First commit"],
        cwd=tmp_path,
        env=env,
        check=True,
        text=True,
        capture_output=True,
    )
    _run(["git", "tag", "0.1.0"], cwd=tmp_path)

    note.write_text("second\n", encoding="utf-8")
    _run(["git", "add", "note.txt"], cwd=tmp_path)
    subprocess.run(
        ["git", "commit", "-m", "Second commit"],
        cwd=tmp_path,
        env=env,
        check=True,
        text=True,
        capture_output=True,
    )
    _run(["git", "tag", "0.2.0"], cwd=tmp_path)

    output = subprocess.run(
        ["bash", str(script)],
        cwd=tmp_path,
        env=env,
        check=True,
        text=True,
        capture_output=True,
    ).stdout

    assert "Second commit" in output
    assert "First commit" not in output
