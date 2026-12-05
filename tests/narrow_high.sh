# 68. `high` is the rules of the game, and a loosened CI is found by the machine
#     (docs/superpowers/specs/2026-12-01-automation-by-default-design.md, step 5, 4.4). The policy and
#     the machine's permissions stay `high`, with the files that hold the tier or the GitHub rules and
#     the files that are only gates. CI, `tools/`, `mk/` and `Makefile` follow the default tier, and
#     rise to `high` (`rules.ci_guard_removals_raise_to`) when a change takes something away from
#     what the checks run: a job, a command, a need, a trigger, a target of `make check`, or adds a
#     way for a job to pass without running. Adding is never a reason, nor is a new pinned version
#     (`KIT_TAG: v3.1.0`) or a longer or removed `timeout-minutes`; a lowered threshold or time
#     limit is (docs/superpowers/specs/2026-12-05-ci-rule-pins-and-time-limits-design.md). 68e
#     calls the rule as a pure function. The rule reads text, not meaning: a recipe emptied in
#     place is not seen, and that stays kept by word.
#     Sourced by tests/run.sh; uses its ROOT, S, TMP, json, subst and miss.

nh="$TMP/narrow-high"; rm -rf "$nh"; mkdir -p "$nh"; git -C "$nh" init -q -b main
python3 "$S/apply.py" --target "$nh" --preset python --level team --var project_name=A --var description=x --var owner=acme >/dev/null
git -C "$nh" add -A && git -C "$nh" -c user.name=t -c user.email=t@t commit -qm init
nh_files() { ( cd "$nh" && python3 -B tools/autonomy.py --files "$@" 2>/dev/null | json 'd["tier"]' ); }
# nh_case <name> <python edit run in the repository>: the tier of the change against main
nh_case() {
  nh_n=$((${nh_n:-0} + 1)); git -C "$nh" checkout -q -B "case-$nh_n" main || { echo "no branch"; return; }
  ( cd "$nh" && python3 -c "$2" ) || { echo "edit failed"; return; }
  git -C "$nh" add -A && git -C "$nh" -c user.name=t -c user.email=t@t commit -qm "$1" --allow-empty
  ( cd "$nh" && python3 -B tools/autonomy.py --base main --head HEAD 2>/dev/null | json 'd["tier"] + " " + ",".join(sorted({f["reason"] for f in d["files"]}))' )
  git -C "$nh" checkout -q main
}
nh_sub() { # <file> <old> <new>: a python edit that replaces exactly one occurrence
  printf "import pathlib; p = pathlib.Path(%s); t = p.read_text(); assert t.count(%s) >= 1, 'not found'; p.write_text(t.replace(%s, %s, 1))" \
    "$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$1")" \
    "$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$2")" \
    "$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$2")" \
    "$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$3")"
}

# 68a. the policy's high list: the rules of the game and nothing else
out=$(python3 - "$nh/governance/autonomy.yaml" <<'PY' 2>&1
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
high = re.findall(r'(?m)^  - "([^"]+)"(?: +#.*)?$', text.split("\nhigh:\n", 1)[1].split("\n\n", 1)[0])
bad = []
for gone in ("**/.claude/**", ".github/**", "tools/**", "mk/**", "Makefile", "**/conftest.py", "eslint.config.*", "tsconfig*.json", "vitest.config.*"):
    if gone in high:
        bad.append(f"{gone} is still high by its path")
for kept in ("governance/**", "**/.claude/settings*", "**/.mcp.json", "**/AGENTS.md", "**/CLAUDE.md", ".coveragerc",
             ".pre-commit-config.yaml", ".gitleaks*", ".github/CODEOWNERS", ".github/workflows/autonomy-gate.yml",
             ".github/workflows/pr-pipeline.yml", "tools/autonomy.py", "tools/repo_ontology.py", "tools/ci_verdict.py",
             "tools/ci_inputs.py", "tools/github_setup.py", "tools/github_check.py", "tools/outside.py"):
    if kept not in high:
        bad.append(f"{kept} is not high")
if not re.search(r"(?m)^  ci_guard_removals_raise_to: high$", text):
    bad.append("rules.ci_guard_removals_raise_to: high is missing")
if "  # not. The rule reads text: a recipe emptied in place is not seen.\n  ci_guard_removals_raise_to: high\n" not in text:
    bad.append("the line above ci_guard_removals_raise_to changed: a policy that set the key would not merge cleanly")
above = text.split("  agent_guard_removals_raise_to: high\n", 1)[1].split("  ci_guard_removals_raise_to: high", 1)[0]
for said in ("pinned version", "timeout-minutes"):
    if said not in above:
        bad.append(f"the comment on ci_guard_removals_raise_to does not name {said}")
print("\n".join(bad)); sys.exit(1 if bad else 0)
PY
) || miss "narrow high: the policy: $out"
( cd "$nh" && python3 -B tools/autonomy.py --check-codeowners >/dev/null 2>&1 ) || miss "narrow high: CODEOWNERS does not match the policy a repository is born with"
for f in .github/workflows/ci.yml Makefile mk/new.mk tools/new_tool.py tsconfig.json tests/conftest.py eslint.config.js; do
  [ "$(nh_files "$f")" = low ] || miss "narrow high: $f is $(nh_files "$f") by its path, want low"
done
for f in tools/autonomy.py tools/github_setup.py .github/workflows/autonomy-gate.yml .github/CODEOWNERS .coveragerc governance/autonomy.yaml; do
  [ "$(nh_files "$f")" = high ] || miss "narrow high: $f is $(nh_files "$f"), want high"
done

# 68b. adding to CI, or bumping an action, stays at the default
ci=.github/workflows/ci.yml
nh_want() { # <want tier> <name> <edit>
  local got; got=$(nh_case "$2" "$3")
  [ "${got%% *}" = "$1" ] || miss "narrow high: $2 is '$got', want $1"
}
# main pins a kit version for the whole workflow and gives the quick job a time limit, so a case
# can change them
( cd "$nh" && python3 -c "$(nh_sub "$ci" 'env:' $'env:\n  KIT_TAG: v3.0.0')" \
  && python3 -c "$(nh_sub "$ci" $'  quick:\n    runs-on: ubuntu-latest' $'  quick:\n    runs-on: ubuntu-latest\n    timeout-minutes: 30')" ) \
  || miss "narrow high: the workflow of main could not take a pin and a time limit"
git -C "$nh" -c user.name=t -c user.email=t@t commit -qam "a pin and a time limit"
nh_want low "a kit pin bumped in the workflow's env" "$(nh_sub "$ci" 'KIT_TAG: v3.0.0' 'KIT_TAG: v3.1.0')"
nh_want low "a time limit raised in the workflow" "$(nh_sub "$ci" 'timeout-minutes: 30' 'timeout-minutes: 45')"
nh_want low "a new workflow" "import pathlib; pathlib.Path('.github/workflows/extra.yml').write_text('name: Extra\non: push\njobs:\n  x:\n    runs-on: ubuntu-latest\n    steps:\n      - run: echo hi\n')"
nh_want low "a step added to quick" "$(nh_sub "$ci" '      - run: make check-quick' $'      - run: make check-quick\n      - run: echo more')"
nh_want low "an action bumped" "$(nh_sub "$ci" 'actions/checkout@v7' 'actions/checkout@v8')"
nh_want low "a target added to make check" "$(nh_sub Makefile 'CHECK_TARGETS := lint typecheck test ontology' 'CHECK_TARGETS := lint typecheck test ontology docs')"

# 68c. taking something away from what CI runs is high, whatever file it is in
nh_want high "a command changed" "$(nh_sub "$ci" '      - run: make check-quick' '      - run: make lint')"
nh_want high "a job removed" "import pathlib, re; p = pathlib.Path('$ci'); t = p.read_text(); t2 = re.sub(r'(?ms)^  heavy:\n.*?(?=^  check:\n)', '', t); assert t2 != t; p.write_text(t2.replace('needs: [quick, heavy]', 'needs: [quick]'))"
nh_want high "a need dropped from check" "$(nh_sub "$ci" 'needs: [quick, heavy]' 'needs: [quick]')"
nh_want high "continue-on-error added" "$(nh_sub "$ci" $'  quick:\n    runs-on: ubuntu-latest' $'  quick:\n    continue-on-error: true\n    runs-on: ubuntu-latest')"
nh_want high "an if added to a job" "$(nh_sub "$ci" $'  quick:\n    runs-on: ubuntu-latest' $'  quick:\n    if: false\n    runs-on: ubuntu-latest')"
nh_want high "a trigger narrowed" "$(nh_sub "$ci" '  pull_request:' $'  pull_request:\n    paths: [\"src/**\"]')"
nh_want high "the heavy tier told to skip more" "$(nh_sub "$ci" 'HEAVY_NOT_INPUTS: "docs/**' 'HEAVY_NOT_INPUTS: "src/** docs/**')"
nh_want high "a time limit cut" "$(nh_sub "$ci" 'timeout-minutes: 30' 'timeout-minutes: 1')"
nh_want high "a workflow deleted" "import pathlib; pathlib.Path('.github/workflows/security.yml').unlink()"
nh_want high "a target dropped from make check" "$(nh_sub Makefile 'CHECK_TARGETS := lint typecheck test ontology' 'CHECK_TARGETS := lint test ontology')"
nh_want high "check no longer runs a tier" "$(nh_sub Makefile 'check: check-quick check-heavy' 'check: check-quick')"
got=$(nh_case "a need dropped, why" "$(nh_sub "$ci" 'needs: [quick, heavy]' 'needs: [quick]')")
case "$got" in *"weakens what CI or make check runs"*) ;; *) miss "narrow high: the reason of a loosened CI is not named: $got" ;; esac

# 68d. the card names the row, and its switch
out=$(git -C "$nh" checkout -q -B card main && ( cd "$nh" && python3 -c "$(nh_sub "$ci" 'needs: [quick, heavy]' 'needs: [quick]')" ) \
  && git -C "$nh" -c user.name=t -c user.email=t@t commit -qam card && ( cd "$nh" && python3 -B tools/autonomy.py --base main --head HEAD 2>/dev/null ) | python3 -c "
import json, sys
c = json.load(sys.stdin)['card']
assert c['when'] == 'A change weakens what CI or make check runs', c
assert c['why'] == 'a guard was loosened' and 'ci_guard_removals_raise_to' in c['keys'], c
" 2>&1) || miss "narrow high: the card row of a loosened CI: $out"
git -C "$nh" checkout -q main

# 68e. the workflow rule as a pure function: a new pinned version takes nothing away, a lowered
#      threshold does
cat > "$TMP/nh-cases.py" <<'PY'
import sys
sys.path.insert(0, sys.argv[1])
from autonomy import loosens_workflow


def wf(job="", head="", steps="      - run: make check\n"):
    return f"on: push\n{head}jobs:\n  a:\n    runs-on: ubuntu-latest\n{job}    steps:\n{steps}"


CASES = [  # (name, old, new, loosens)
    ("a pin bumped in a job's env", wf("    env:\n      KIT_TAG: v3.0.0\n"), wf("    env:\n      KIT_TAG: v3.1.0\n"), False),
    ("a quoted pin bumped", wf('    env:\n      V: "1.2.3"\n'), wf('    env:\n      V: "1.2.4"\n'), False),
    ("a single-quoted pin bumped", wf("    env:\n      V: 'v2.0.0'\n"), wf("    env:\n      V: 'v2.1.0'\n"), False),
    ("a pin with a suffix", wf("    env:\n      V: 1.2.3-rc.1\n"), wf("    env:\n      V: 1.2.3\n"), False),
    ("a pin outside the jobs", wf(head="env:\n  KIT_TAG: v1.0.0\n"), wf(head="env:\n  KIT_TAG: v1.1.0\n"), False),
    ("a pinned version in a step's with", wf(steps="      - uses: x/y\n        with:\n          version: 1.2.3\n"),
     wf(steps="      - uses: x/y\n        with:\n          version: 1.3.0\n"), False),
    ("a version-like line inside a run block", wf(steps="      - run: |\n          echo x: 1.2.3\n"),
     wf(steps="      - run: |\n          echo x: 1.2.4\n"), True),
    ("a threshold lowered", wf("    env:\n      MIN_COVERAGE: 80\n"), wf("    env:\n      MIN_COVERAGE: 70\n"), True),
    ("a fraction lowered", wf("    env:\n      MIN: 0.8\n"), wf("    env:\n      MIN: 0.5\n"), True),
    ("a two-part version changed", wf("    env:\n      NODE: 20\n"), wf("    env:\n      NODE: 22\n"), True),
    ("a pin turned into a branch", wf("    env:\n      KIT_TAG: v3.0.0\n"), wf("    env:\n      KIT_TAG: main\n"), True),
    ("a branch turned into a pin", wf("    env:\n      KIT_TAG: main\n"), wf("    env:\n      KIT_TAG: v3.0.0\n"), True),
    ("an image tag changed", wf("    container:\n      image: postgres:16.2.0\n"),
     wf("    container:\n      image: postgres:16.1.0\n"), True),
    ("a pin bumped and a step dropped",
     wf("    env:\n      KIT_TAG: v3.0.0\n", steps="      - run: make check\n      - run: make e2e\n"),
     wf("    env:\n      KIT_TAG: v3.1.0\n"), True),
    ("a time limit raised", wf("    timeout-minutes: 40\n"), wf("    timeout-minutes: 60\n"), False),
    ("a time limit removed", wf("    timeout-minutes: 40\n"), wf(), False),
    ("a job and a step limit both raised",
     wf("    timeout-minutes: 40\n", steps="      - run: make e2e\n        timeout-minutes: 10\n"),
     wf("    timeout-minutes: 60\n", steps="      - run: make e2e\n        timeout-minutes: 20\n"), False),
    ("a step's first key, its time limit, raised", wf(steps="      - timeout-minutes: 5\n        run: make e2e\n"),
     wf(steps="      - timeout-minutes: 9\n        run: make e2e\n"), False),
    ("a time limit lowered", wf("    timeout-minutes: 60\n"), wf("    timeout-minutes: 1\n"), True),
    ("a time limit made an expression", wf("    timeout-minutes: 60\n"), wf("    timeout-minutes: ${{ inputs.t }}\n"), True),
    ("a time limit quoted", wf("    timeout-minutes: 60\n"), wf('    timeout-minutes: "90"\n'), True),
    ("one limit raised and one lowered",
     wf("    timeout-minutes: 40\n", steps="      - run: make e2e\n        timeout-minutes: 20\n"),
     wf("    timeout-minutes: 60\n", steps="      - run: make e2e\n        timeout-minutes: 10\n"), True),
    ("one of two limits removed",
     wf("    timeout-minutes: 40\n", steps="      - run: make e2e\n        timeout-minutes: 20\n"),
     wf("    timeout-minutes: 40\n", steps="      - run: make e2e\n"), True),
    ("a job limit lowered while it moves around the steps",
     wf(steps="      - run: make e2e\n        timeout-minutes: 10\n") + "    timeout-minutes: 60\n",
     wf("    timeout-minutes: 15\n", steps="      - run: make e2e\n        timeout-minutes: 60\n"), True),
    ("a version in a matrix exclude changed",
     wf("    strategy:\n      matrix:\n        python: [\"3.11.9\", \"3.12.4\"]\n        exclude:\n"
        "          - os: windows-latest\n            python: \"3.10.0\"\n"),
     wf("    strategy:\n      matrix:\n        python: [\"3.11.9\", \"3.12.4\"]\n        exclude:\n"
        "          - os: windows-latest\n            python: \"3.12.4\"\n"), True),
    ("a version in a matrix include changed",
     wf("    strategy:\n      matrix:\n        include:\n          - os: ubuntu-latest\n            python: 3.13.0\n"),
     wf("    strategy:\n      matrix:\n        include:\n          - os: ubuntu-latest\n            python: 3.12.4\n"), True),
    ("a pin after a matrix, in the job's env", wf("    strategy:\n      matrix:\n        os: [a, b]\n    env:\n      KIT_TAG: v3.0.0\n"),
     wf("    strategy:\n      matrix:\n        os: [a, b]\n    env:\n      KIT_TAG: v3.1.0\n"), False),
    ("a time limit raised and a step dropped",
     wf("    timeout-minutes: 40\n", steps="      - run: make check\n      - run: make e2e\n"),
     wf("    timeout-minutes: 60\n"), True),
]

bad = [f"{name}: got {got}, want {want}" for name, old, new, want in CASES
       if (got := loosens_workflow(old, new)) != want]
print("\n".join(bad))
sys.exit(1 if bad else 0)
PY
out=$(python3 -B "$TMP/nh-cases.py" "$nh/tools" 2>&1) || miss "narrow high: 68e:
$out"

echo "ok  high is the rules of the game; a loosened CI is found (or misses reported above)"
