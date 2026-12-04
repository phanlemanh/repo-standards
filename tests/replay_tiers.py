"""Replay the merges of a repository's branch through a merge policy, and count who would be called.

    python3 tests/replay_tiers.py --repo <dir> --policy <file> [--branch main]
        [--since "<date time>"] [--until "<date time>"] [--tools <dir>]

For each merge on the first-parent line of the branch, `tools/autonomy.py` judges the pull request
(`--base m^1 --head m^2`) under the policy given. The repository is only read. By default the gate is
the one this plugin ships: `autonomy.py` of the team level and `repo_ontology.py` of the starter
level, copied side by side into a folder of their own. `--tools` names a folder that has both.

Prints one JSON object: how many merges, how many of each tier, how many pull requests each reason
raised (every reason of the files at the pull request's own tier, once per pull request), and how
many merges the gate could not judge. Give both dates with a time: git reads a bare date as that
day at the time of the run.

Used to measure a change to the policy (docs/superpowers/specs/2026-12-04-person-calls-off-by-default-design.md,
section 2.1). It is not part of the fast tests: those have no real history to read.

Only the Python standard library is used (Python 3.11+).
"""

from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
import tempfile
from collections import Counter
from pathlib import Path

CORE = Path(__file__).resolve().parent.parent / "plugins" / "repo-setup" / "presets" / "_core"
GATE = CORE / "team" / "tools" / "autonomy.py"
ONTOLOGY = CORE / "starter" / "tools" / "repo_ontology.py"
TIERS = ("low", "medium", "high")


def git(repo: Path, *args: str) -> str:
    return subprocess.run(
        ["git", "-C", str(repo), *args], capture_output=True, encoding="utf-8", check=True
    ).stdout


def merges(repo: Path, branch: str, since: str | None, until: str | None) -> list[str]:
    window = []
    if since:
        window.append(f"--since={since}")
    if until:
        window.append(f"--until={until}")
    return git(repo, "log", "--first-parent", "--merges", *window, "--pretty=%H", branch).split()


def judge(gate: Path, repo: Path, policy: Path, merge: str) -> dict | None:
    """The gate's verdict on one merge, or None when it cannot judge it."""
    run = subprocess.run(
        [sys.executable, "-B", str(gate), "--root", str(repo), "--policy", str(policy),
         "--base", f"{merge}^1", "--head", f"{merge}^2"],
        capture_output=True, encoding="utf-8", check=False,
    )
    try:
        verdict = json.loads(run.stdout)
    except ValueError:
        return None
    return verdict if run.returncode == 0 and verdict.get("tier") in TIERS else None


def replay(gate: Path, repo: Path, policy: Path, found: list[str]) -> dict:
    tiers: Counter[str] = Counter({tier: 0 for tier in TIERS})
    reasons: Counter[str] = Counter()
    unreadable = 0
    for merge in found:
        verdict = judge(gate, repo, policy, merge)
        if verdict is None:
            unreadable += 1
            continue
        tier = verdict["tier"]
        tiers[tier] += 1
        if tier != "low":
            reasons.update({f["reason"] for f in verdict.get("files", []) if f.get("tier") == tier})
    return {"merges": len(found), "tiers": dict(tiers), "reasons": dict(reasons), "unreadable": unreadable}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--repo", required=True, type=Path)
    ap.add_argument("--policy", required=True, type=Path)
    ap.add_argument("--branch", default="main")
    ap.add_argument("--since")
    ap.add_argument("--until")
    ap.add_argument("--tools", type=Path, help="a folder with autonomy.py and repo_ontology.py")
    args = ap.parse_args(argv)
    if not args.policy.is_file():
        ap.error(f"no policy at {args.policy}")
    try:
        found = merges(args.repo, args.branch, args.since, args.until)
    except subprocess.CalledProcessError as err:
        ap.error(f"cannot read the merges of {args.branch} in {args.repo}: {err.stderr.strip()}")
    with tempfile.TemporaryDirectory() as tmp:
        tools = args.tools
        if tools is None:
            tools = Path(tmp)
            shutil.copy(GATE, tools / "autonomy.py")
            shutil.copy(ONTOLOGY, tools / "repo_ontology.py")
        result = replay(tools / "autonomy.py", args.repo.resolve(), args.policy.resolve(), found)
    print(json.dumps(result, sort_keys=True))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
