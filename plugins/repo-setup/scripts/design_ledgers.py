"""The design ledgers design-assembly writes, as doctor reads them from a repository.

design-assembly is the one writer of a repository's design ledgers; this setup only calls it
(docs/three-repo-boundaries.md). Doctor reads two things the plugin leaves in a repository, and runs
nothing of it:

- the ledgers a repository has from birth, the ones the plugin marks `with-the-floor` in its
  contract (docs/seam-contracts.md, section 6);
- the tool stamp, `design/tool-stamp.json`, which says which version of the plugin wrote the
  repository's copy of its tool.

A birth ledger is not missing when the plugin keeps it in another form (design-assembly 0.110.0,
contract): out of git, written again before anything reads it, as its tool data
`design/theme.json` says with a check of kind `untracked`; or, for the screens, as the folder
`design/screens/` with `_shared.yaml`. A clean checkout has neither copy on disk.

The version of the installed plugin is given by the caller (`--design-assembly-version`): this
script does not look for plugins on the machine. The notice is never scored.

Only the Python standard library is used (Python 3.11+).
"""

from __future__ import annotations

import json
import re
from pathlib import Path

# Read from design-assembly 0.110.0, unchanged since 0.59.0 (tests/fixtures/design-assembly/seam.json).
BIRTH_LEDGERS = (
    "design/decisions.yaml",
    "design/tokens.json",
    "design/component-registry.json",
    "design/column-types.json",
    "design/states.json",
    "design/screen-sizes.json",
    "design/screens.yaml",
)
TOOL_STAMP = "design/tool-stamp.json"
TOOL_DATA = "design/theme.json"
UNTRACKED = "untracked"
# A ledger kept as a folder: the folder holds this file (contract, the screens ledger).
FOLDER_FORM = {"design/screens.yaml": "design/screens/_shared.yaml"}
LAY = "/design-assembly:adopt"
UPGRADE = "/design-assembly:upgrade"


def applies(root: Path, caps: set[str]) -> bool:
    """A repository with the design floor, or one design-assembly already wrote its tool into."""
    return "design" in caps or (root / TOOL_STAMP).is_file()


def _version(text: str | None) -> tuple[int, ...] | None:
    match = re.fullmatch(r"(\d+)\.(\d+)\.(\d+)", text or "")
    return tuple(int(n) for n in match.groups()) if match else None


def stamp_version(root: Path) -> str | None:
    """The version the tool stamp names, or None when there is no stamp or it cannot be read."""
    try:
        version = json.loads((root / TOOL_STAMP).read_text(encoding="utf-8")).get("version")
    except (OSError, ValueError, AttributeError):
        return None
    return str(version) if version else None


def kept_out_of_git(root: Path) -> set[str]:
    """The files the plugin's tool data says it keeps out of git. Nothing when it cannot be read."""
    try:
        checks = json.loads((root / TOOL_DATA).read_text(encoding="utf-8")).get("checks") or {}
    except (OSError, ValueError, AttributeError):
        return set()
    if not isinstance(checks, dict):
        return set()
    found = set()
    for value in checks.values():
        for check in value if isinstance(value, list) else [value]:
            if not isinstance(check, dict) or check.get("kind") != UNTRACKED:
                continue
            if isinstance(check.get("file"), str):
                found.add(check["file"])
    return found


def missing(root: Path) -> list[str]:
    """The birth ledgers the repository has in no form."""
    derived = kept_out_of_git(root)
    return [p for p in BIRTH_LEDGERS
            if not (root / p).exists() and p not in derived
            and not (p in FOLDER_FORM and (root / FOLDER_FORM[p]).is_file())]


def report(root: Path, installed: str | None) -> dict:
    """Missing birth ledgers, the stamp, and whether it is behind the installed plugin. `behind` is
    None when either version is unknown: nothing is guessed. `next` is the plugin's command that
    brings the tool up, only when the stamp is behind."""
    stamp = stamp_version(root)
    have, want = _version(stamp), _version(installed)
    behind = None if have is None or want is None else have < want
    return {
        "missing": missing(root),
        "stamp": stamp,
        "installed": installed,
        "behind": behind,
        "next": UPGRADE if behind else None,
    }


def lines(found: dict) -> list[str]:
    """The notice as doctor prints it, or nothing when there is nothing to say."""
    out = []
    if found["missing"]:
        out.append(f"birth ledgers missing ({len(found['missing'])}): {', '.join(found['missing'])}; "
                   f"design-assembly lays them ({LAY})")
    if found["behind"]:
        out.append(f"tool stamp {found['stamp']} is behind the installed plugin "
                   f"{found['installed']}: {UPGRADE}")
    return out
