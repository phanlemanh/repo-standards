# 66. The two counterweights of rule 2 (docs/setup-principles.md, «Số đo»; docs/superpowers/specs/
#     2026-12-01-automation-by-default-design.md, step 7): no person checks by default, so a team
#     repository counts what that costs. Of the merges into the default branch in a window, how many
#     were red on their merge commit (the summary job `check` of the `CI` workflow, or a required
#     check), and how many were later reverted. tools/sdlc_metrics.py prints both, with a threshold
#     line each, from GitHub only. A part it cannot read says so: it is never a zero. Sourced by
#     tests/run.sh; uses its ROOT, S, TMP, json and miss.

cw="$TMP/cw-team"; mkdir -p "$cw" && git -C "$cw" init -q -b main
python3 "$S/apply.py" --target "$cw" --preset python --level team --var project_name=A --var description=x --var owner=acme >/dev/null
mkdir -p "$TMP/cw-bin" "$TMP/cw-gh"
# Every answer falls on the first day of the window the tool asks for (seven days back).
cw_day=$(python3 -c "import datetime as d; print((d.datetime.now(d.UTC) - d.timedelta(days=7)).date())")
python3 - "$TMP/cw-gh" "$cw_day" <<'PY'
import json, pathlib, sys

out, day = pathlib.Path(sys.argv[1]), sys.argv[2]


def at(hour: int) -> str:
    return f"{day}T{hour:02d}:00:00Z"


def oid(n: int) -> str:
    return f"{n:x}".rjust(40, "c")


def pull(n: int, title: str, hour: int, body: str = "", base: str = "main") -> dict:
    return {"number": n, "title": title, "body": body, "author": {"login": "dev"}, "labels": [],
            "reviews": [], "createdAt": at(0), "mergedAt": at(hour), "closedAt": at(hour),
            "baseRefName": base, "headRefName": f"b{n}", "headRefOid": f"{n:x}".rjust(40, "e"),
            "mergeCommit": {"oid": oid(n)}}


def save(name: str, *pages: object) -> None:
    (out / name).write_text("".join(json.dumps(page) + "\n" for page in pages))


save("merged.json", [
    pull(11, "feat: a", 1),
    pull(12, "feat: b", 2),
    pull(13, "feat: c", 3),
    # auto-merge turned on by GITHUB_TOKEN starts no workflow on the default branch (design, 2.6)
    pull(14, "feat: d", 4),
    pull(15, "fix: e", 5),
    # into another branch: not a merge into the default branch
    pull(16, "feat: f", 6, base="two"),
    # GitHub's revert button: the body names the pull request it reverts
    pull(17, 'Revert "feat: a"', 12, body="Reverts acme/p#11"),
    # a title that says what it reverts
    pull(18, 'Revert "feat: c"', 13),
    # #1 is no other pull request: not #14, not #15
    pull(19, "chore: tidy", 14, body="Reverts acme/p#1 in part"),
    # merged a moment ago: its run has not finished, so it is neither red nor green
    pull(20, "feat: g", 15),
    # cancelled is not green: a newer push cancelled the run of this merge
    pull(21, "fix: same", 16),
    # check green, a required check still running: not green yet; `x / build` is not `build`
    pull(22, "fix: same", 17),
])
save("closed.json", [])
save("rules-none.json", [{"type": "pull_request", "parameters": {}}])
save("open.json", [])
save("rules.json", [{"type": "required_status_checks",
                     "parameters": {"required_status_checks": [{"context": "check"}, {"context": "build"}]}}])
# The commits of the default branch: a git revert names the merge commit it reverts.
save("commits.json", [
    {"sha": "a" * 40, "commit": {"message": f'Revert "feat: b"\n\nThis reverts commit {oid(12)}.'}},
    {"sha": "b" * 40, "commit": {"message": "Revert \"old\"\n\nThis reverts commit " + "d" * 40 + "."}},
    {"sha": "f" * 40, "commit": {"message": "feat: a (#11)"}},
    # a title two merges share says nothing about which one was reverted
    {"sha": "9" * 40, "commit": {"message": 'Revert "fix: same" (#30)'}},
])


def run(rid: int, name: str, sha: str, conclusion: str, hour: int, event: str = "push", branch: str = "main") -> dict:
    return {"id": rid, "name": name, "event": event, "head_branch": branch, "head_sha": sha,
            "conclusion": conclusion, "created_at": at(hour)}


def job(name: str, conclusion: str, attempt: int = 1) -> dict:
    return {"name": name, "conclusion": conclusion, "run_attempt": attempt,
            "started_at": at(1), "completed_at": at(2), "steps": []}


runs = [
    run(101, "CI", oid(11), "success", 1),
    # red on the first attempt, green on the second: still red after the merge
    run(102, "CI", oid(12), "success", 2),
    run(103, "CI", oid(13), "success", 3),
    # a required check of another workflow, red on the merge commit
    run(104, "Build", oid(13), "failure", 3),
    run(105, "CI", oid(15), "success", 5),
    # neither `check` nor required: not counted
    run(106, "Release", oid(15), "failure", 5),
    run(107, "CI", oid(17), "success", 12),
    run(108, "CI", oid(18), "success", 13),
    run(109, "CI", oid(19), "success", 14),
    # the same commit on a pull request: only a push to the default branch counts
    run(110, "CI", oid(14), "failure", 4, event="pull_request", branch="b14"),
    run(111, "CI", oid(20), None, 15),
    run(112, "CI", oid(21), "cancelled", 16),
    run(113, "CI", oid(22), "success", 17),
    run(114, "Build", oid(22), None, 17),
    run(115, "Wrapper", oid(22), "failure", 17),
]
jobs = {
    101: [job("quick", "success"), job("check", "success")],
    102: [job("check", "failure"), job("check", "success", attempt=2)],
    103: [job("check", "success")],
    104: [job("build", "failure")],
    105: [job("quick", "success"), job("check", "success")],
    106: [job("release-please", "failure")],
    107: [job("check", "success")],
    108: [job("check", "success")],
    109: [job("check", "success")],
    110: [job("check", "failure")],
    111: [job("quick", "success"), job("check", None)],
    112: [job("quick", "cancelled"), job("check", "cancelled")],
    113: [job("check", "success")],
    114: [job("build", None)],
    115: [job("x / build", "failure")],
}
save("runs.json", {"total_count": len(runs), "workflow_runs": runs})
save("runs-none.json", {"total_count": 0, "workflow_runs": []})
for rid, rows in jobs.items():
    save(f"jobs-{rid}.json", {"total_count": len(rows), "jobs": rows})
PY
cat > "$TMP/cw-bin/gh" <<'SH'
#!/bin/sh
# Canned answers in the shape GitHub gives; the tool's own --jq program runs here on them.
all="$*"
rows() {
  file="$CW_GH/$1"; shift
  case "$all" in *--paginate*per_page=100*) ;; *) echo "not every page is asked for: $all" >&2; exit 1 ;; esac
  while [ "$#" -gt 1 ] && [ "$1" != --jq ]; do shift; done
  jq -c -r "$2" "$file"
}
case "$all" in
  "pr list --state merged"*mergeCommit*) cat "$CW_GH/merged.json" ;;
  "pr list --state closed"*) cat "$CW_GH/closed.json" ;;
  "pr list --state open"*) cat "$CW_GH/open.json" ;;
  "repo view"*) echo '{"nameWithOwner":"acme/p","defaultBranchRef":{"name":"main"}}' ;;
  *deployments*) echo '[]' ;;
  *"/rules/branches/main"*)
    [ -z "${CW_NO_RULES:-}" ] || { echo "gh: Not Found (HTTP 404)" >&2; exit 1; }
    rows "${CW_RULES:-rules}.json" "$@" ;;
  *"repos/acme/p/commits "*"sha=main"*"since=$CW_DAY"*)
    [ -z "${CW_NO_COMMITS:-}" ] || { echo "gh: Resource not accessible by integration (HTTP 403)" >&2; exit 1; }
    rows commits.json "$@" ;;
  *"/actions/runs/"*"/jobs"*filter=all*) rows "jobs-$(echo "$all" | sed 's|.*/actions/runs/\([0-9]*\)/jobs.*|\1|').json" "$@" ;;
  *"/actions/runs "*"created="*)
    [ -z "${CW_NO_RUNS:-}" ] || { echo "gh: Resource not accessible by integration (HTTP 403)" >&2; exit 1; }
    case "$all" in *"created=$CW_DAY "*) rows runs.json "$@" ;; *) rows runs-none.json "$@" ;; esac ;;
  # the other parts of the report (times of a pull request, merges of main) are not this section's
  *) echo "gh: Not Found (HTTP 404)" >&2; exit 1 ;;
esac
SH
chmod +x "$TMP/cw-bin/gh"
cw_metrics() { ( cd "$cw" && PATH="$TMP/cw-bin:$PATH" CW_GH="$TMP/cw-gh" CW_DAY="$cw_day" python3 tools/sdlc_metrics.py --days 7 "$@" 2>/dev/null || true ); }
cw_is() { [ "$(echo "$cw_out" | json "$1" 2>/dev/null || true)" = "$2" ] || miss "counterweights: $3 (got: $(echo "$cw_out" | json "$1" 2>&1 | tail -1))"; }
if command -v jq >/dev/null 2>&1; then
  cw_out=$(cw_metrics --json)
  # 66a. red after a merge: `check` of CI or a required check, on the merge commit, any attempt
  cw_is 'd["after_merge"]["merges"]' 11 "the merges into the default branch are not counted, or a merge into another branch is"
  cw_is 'd["after_merge"]["with_run"]' 7 "a merge commit with no run of CI is counted as green"
  cw_is 'd["after_merge"]["no_run"]' "[14, 20, 21, 22]" "a merge commit no workflow ran on (auto-merge by GITHUB_TOKEN), whose check was cancelled, or whose required check has not finished, is not named, or is counted green"
  cw_is 'd["after_merge"]["red"]' "[12, 13]" "red after a merge is not: check red on any attempt, or a required check red, on the merge commit of a push to the default branch (and a job x / build is not the required build)"
  cw_is 'd["after_merge"]["required_checks"]' "['build', 'check']" "the required checks are not read from the rules of the default branch"
  # 66b. reverted later: by the revert button (Reverts owner/repo#N), by git revert (This reverts
  #      commit <merge commit>), or by a title Revert "<title>"
  cw_is 'd["reverted"]["merges"]' 11 "the merges a revert is looked for are not those into the default branch"
  cw_is 'd["reverted"]["pulls"]' "[11, 12, 13]" "a merge reverted by the revert button, by git revert or by a Revert title is missed, #1 is taken for #14, or a title two merges share is taken for one of them"
  # 66c. thresholds: one line each, and too few to tell below twenty merges
  cw_is '[(t["measure"], t["count"], t["sample"], t["verdict"]) for t in d["thresholds"] if t["measure"] in ("red after a merge", "reverted")]' \
    "[('red after a merge', 2, 7, 'too few to tell'), ('reverted', 3, 11, 'too few to tell')]" \
    "the two counterweights have no threshold line, or the line counts other merges"
  # 66d. later is later than the part: a merge before the split reverted after it is reverted
  cw_out=$(cw_metrics --json --split "${cw_day}T10:00:00Z")
  cw_is '[d["before"]["reverted"]["pulls"], d["after"]["reverted"]["pulls"]]' "[[11, 12, 13], []]" "a revert after the split is not seen from the part before it"
  cw_is '[d["before"]["after_merge"]["merges"], d["after"]["after_merge"]["merges"]]' "[5, 6]" "the merges are not split by the time they merged"
  # 66e. what cannot be read says so: never a zero
  cw_out=$(CW_NO_RUNS=1 cw_metrics --json)
  cw_is 'bool(d["after_merge"].get("unread"))' True "red after a merge is counted without the workflow runs"
  cw_is 'd["reverted"]["pulls"]' "[11, 12, 13]" "reverts are not counted when only the workflow runs cannot be read"
  cw_out=$(CW_NO_COMMITS=1 cw_metrics --json)
  cw_is 'bool(d["reverted"].get("unread"))' True "reverts are counted without the commits of the default branch"
  cw_out=$(CW_NO_RULES=1 cw_metrics --json)
  cw_is 'd["after_merge"]["red"]' "[12]" "without the rules of the default branch, check of CI is not counted alone"
  cw_is 'bool(d["after_merge"].get("required_unread"))' True "required checks that could not be read are not said to be unread"
  cw_out=$(CW_RULES=rules-none cw_metrics --json)
  cw_is '[d["after_merge"]["required_checks"], d["after_merge"]["required_unread"], d["after_merge"]["red"]]' "[[], '', [12]]" "rules that require no check are said to be unread, or check of CI is not counted alone"
  # 66f. the page a person reads
  cw_page=$(cw_metrics)
  for line in '## Counterweights' \
    'Merges into the default branch red on their merge commit | 2 of 7 (#12, #13)' \
    'Merges with no finished run on their merge commit | 4 (#14, #20, #21, #22)' \
    'Merges later reverted | 3 of 11 (#11, #12, #13)' \
    '| Red after a merge | 2 of 7 (29%) | more than 1 in 20 |' \
    '| Reverted | 3 of 11 (27%) | more than 1 in 20 |'; do
    grep -F -- "$line" <<<"$cw_page" >/dev/null || miss "counterweights: the page does not carry the line: $line"
  done
  CW_NO_COMMITS=1 cw_metrics | grep -F 'Merges later reverted | not read' >/dev/null || miss "counterweights: the page shows reverts it could not read"
  # over a threshold changes nothing else: the exit code stays 0
  cw_rc=0; cw_page=$(cd "$cw" && PATH="$TMP/cw-bin:$PATH" CW_GH="$TMP/cw-gh" CW_DAY="$cw_day" python3 -c "
import sys; sys.path.insert(0, 'tools')
import sdlc_limits, sdlc_metrics
sdlc_limits.MIN_SAMPLE = 1
sys.exit(sdlc_metrics.main(['--days', '7']))" 2>/dev/null) || cw_rc=$?
  [ "$cw_rc" = 0 ] || miss "counterweights: a number over its threshold changes the exit code to $cw_rc"
  for line in '| Red after a merge | 2 of 7 (29%) | more than 1 in 20 | over |' '| Reverted | 3 of 11 (27%) | more than 1 in 20 | over |'; do
    grep -F -- "$line" <<<"$cw_page" >/dev/null || miss "counterweights: the page does not say over: $line"
  done
else
  echo "skip  counterweights 66: jq is not installed, the measure was not run"
fi
echo "ok  counterweights (or misses reported above)"
