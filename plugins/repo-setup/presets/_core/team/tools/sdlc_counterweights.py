"""The two counterweights of "no person checks by default", for tools/sdlc_metrics.py.

Standard library only. Of the merges into the default branch in a part of the window:

- red after a merge: how many had the summary job `check` of the `CI` workflow, or a check the
  rules of the default branch require, end red on their merge commit (any attempt of a push run);
- reverted: how many were reverted later, up to now: by GitHub's revert button (`Reverts
  owner/repo#N`), by `git revert` (`This reverts commit <merge commit>`), or by a title
  `Revert "<title>"`.

When these rise, add checks: do not call a person back (docs of the plugin, rule 2).
"""

from __future__ import annotations

import collections
import re
from typing import Any

from sdlc_gh import first_line, gh_rows
from sdlc_jobs import is_red
from sdlc_pulls import required_names

COMMIT_FIELDS = ".[] | {sha, message: .commit.message}"
# The summary job of the generated CI (tools/ci_verdict.py), in the workflow named CI.
CI_WORKFLOW, SUMMARY_JOB = "CI", "check"
GIT_REVERT = re.compile(r"This reverts commit ([0-9a-f]{7,40})")
REVERT_TITLE = re.compile(r'^Revert "(.*)"(?: \(#\d+\))?$')
SHORTEST_SHA = 7
RED, GREEN, OPEN = "red", "green", "open"


def watched(job: dict[str, Any], required: set[str], in_ci: bool) -> bool:
    """A required check, by its exact name, or `check` of CI (`caller / check` when called)."""
    name = str(job.get("name", ""))
    is_summary = name == SUMMARY_JOB or name.endswith(f"/ {SUMMARY_JOB}")
    return name in required or (in_ci and is_summary)


def verdict(run: dict[str, Any], jobs: list[dict[str, Any]], required: set[str]) -> str | None:
    """What the watched jobs of one run say: red, green, or open. None: none of them is in it.

    Red when any attempt of one ended red. Green only when each of them succeeded at some
    attempt and none is still running: cancelled or skipped is no green.
    """
    in_ci = run.get("name") == CI_WORKFLOW
    mine = [j for j in jobs if watched(j, required, in_ci) and not j.get("waiting")]
    if not mine:
        return None
    if any(is_red(j) for j in mine):
        return RED
    names = {str(j.get("name")) for j in mine}
    succeeded = {str(j.get("name")) for j in mine if j.get("conclusion") == "success"}
    still_running = any(not j.get("conclusion") for j in mine)
    return GREEN if succeeded == names and not still_running else OPEN


def merge_oid(pull: dict[str, Any]) -> str:
    return str((pull.get("mergeCommit") or {}).get("oid") or "")


def red_after_merge(
    repo: str,
    merged: list[dict[str, Any]],
    default_branch: str,
    runs: tuple[list[dict[str, Any]], list[list[dict[str, Any]]]] | str,
) -> dict[str, Any]:
    """Of the merges, those red on their merge commit, and those no watched job finished on.

    `runs` is every run of the window with its jobs, or the reason it could not be read. A merge
    with no finished run is not green: auto-merge turned on by GITHUB_TOKEN starts no workflow
    there, and a run still going has not said yet.
    """
    if isinstance(runs, str):
        raise RuntimeError(runs)
    try:
        required, required_unread = set(required_names(repo, default_branch)), ""
    except RuntimeError as exc:
        required, required_unread = set(), first_line(str(exc), "not read")
    said: dict[str, set[str]] = collections.defaultdict(set)
    for run, jobs in zip(*runs, strict=True):
        if run.get("event") != "push" or run.get("head_branch") != default_branch:
            continue
        of_run = verdict(run, jobs, required)
        if of_run is not None:
            said[str(run.get("head_sha"))].add(of_run)
    red = [p["number"] for p in merged if RED in said[merge_oid(p)]]
    no_run = [p["number"] for p in merged if said[merge_oid(p)] - {RED} != {GREEN}]
    no_run = [n for n in no_run if n not in red]
    return {
        "merges": len(merged),
        "with_run": len(merged) - len(no_run),
        "red": sorted(red),
        "no_run": sorted(no_run),
        "required_checks": sorted(required),
        "required_unread": required_unread,
    }


def default_commits(repo: str, branch: str, since: str) -> list[dict[str, Any]]:
    """The commits of the default branch since the window started: a revert comes after a merge."""
    path = f"repos/{repo}/commits"
    return gh_rows(path, COMMIT_FIELDS, "-f", f"sha={branch}", "-f", f"since={since}T00:00:00Z")


def is_reverted(
    pull: dict[str, Any], repo: str, texts: list[str], shas: set[str], titles: set[str]
) -> bool:
    oid = merge_oid(pull)
    if oid and any(len(sha) >= SHORTEST_SHA and oid.startswith(sha) for sha in shas):
        return True
    button = re.compile(rf"Reverts (?:{re.escape(repo)})?#{pull['number']}(?!\d)")
    if any(button.search(text) for text in texts):
        return True
    return pull.get("title") in titles


def reverted_titles(texts: list[str], every_merged: list[dict[str, Any]]) -> set[str]:
    """The titles a `Revert "<title>"` names, when one merge only has that title: a title two
    merges share does not say which one was reverted."""
    named = {m.group(1) for t in texts if (m := REVERT_TITLE.match(t.splitlines()[0] if t else ""))}
    shared = collections.Counter(str(p.get("title") or "") for p in every_merged)
    return {title for title in named if shared[title] == 1}


def reverted(
    repo: str, merged: list[dict[str, Any]], every_merged: list[dict[str, Any]], commits: Any
) -> dict[str, Any]:
    """Of the merges, those reverted later. Reverts are looked for in every merge of the window
    and every commit of the default branch since it started, not only in the same part."""
    if isinstance(commits, str):
        raise RuntimeError(commits)
    texts = [str(c.get("message") or "") for c in commits]
    texts += [str(p.get("title") or "") for p in every_merged]
    texts += [str(p.get("body") or "") for p in every_merged]
    shas = {m.group(1) for text in texts for m in GIT_REVERT.finditer(text)}
    titles = reverted_titles(texts, every_merged)
    return {
        "merges": len(merged),
        "pulls": sorted(p["number"] for p in merged if is_reverted(p, repo, texts, shas, titles)),
    }
