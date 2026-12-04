# 64. Auto-merge in the core of the team level (docs/superpowers/specs/2026-12-01-automation-by-default-design.md,
#     step 3, way A of 4.2): the jobs `tier` and `gate` leave the agent pipeline for a workflow every
#     team repository has, where the required check is named `autonomy`: `gate` stays the name of a
#     repository's own check (docs/seam-contracts.md, 3). `tools/github_setup.py` turns auto-merge on
#     and requires `autonomy` there, and AGENTS.md tells the session to turn auto-merge on for the
#     pull requests it opens. `default` stays `medium`. Sourced by tests/run.sh; uses its ROOT, S,
#     TMP and miss.

ca_install() { # <target> <apply arguments...>
  mkdir -p "$1"; git -C "$1" init -q -b main
  python3 "$S/apply.py" --target "$1" "${@:2}" --var project_name=A --var description=x --var owner=acme >/dev/null
}
ca_t="$TMP/ca-team"; ca_install "$ca_t" --preset python --level team
ca_a="$TMP/ca-agents"; ca_install "$ca_a" --preset python --level team --with github-agents
ca_s="$TMP/ca-starter"; ca_install "$ca_s" --preset python
ca_gate=".github/workflows/autonomy-gate.yml"
ca_pipe=".github/workflows/pr-pipeline.yml"

# 64a. every team repository has the gate workflow, with the jobs tier and autonomy; a starter one has none
[ -f "$ca_t/$ca_gate" ] || miss "core auto-merge: a team repository without agents has no $ca_gate"
[ -f "$ca_a/$ca_gate" ] || miss "core auto-merge: a team repository with agents has no $ca_gate"
if [ -e "$ca_s/$ca_gate" ]; then miss "core auto-merge: a starter repository, with no policy, got $ca_gate"; fi
out=$(python3 - "$ca_t/$ca_gate" <<'PY' 2>&1
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
jobs = dict(re.findall(r"(?ms)^  ([a-z-]+):\n(.*?)(?=^  [a-z-]+:\n|\Z)", text.split("\njobs:\n", 1)[1]))
bad = []
if set(jobs) != {"tier", "autonomy"}:
    bad.append(f"jobs are {sorted(jobs)}, want tier and autonomy")
tier, gate = jobs.get("tier", ""), jobs.get("autonomy", "")
for said in ("Load the rules from the base branch", "Classify", "contents: read"):
    if said not in tier:
        bad.append(f"the tier job does not say {said}")
if "contents: write" in tier:
    bad.append("the job that reads the pull request may write")
for said in ("if: always()", "needs.tier.result != 'success'", "contents: write",
             "Hold a change that is no longer low", "--disable-auto"):
    if said not in gate:
        bad.append(f"the gate job does not say {said}")
if "actions/checkout" in gate:
    bad.append("the job that may write checks out the pull request")
if "review" in jobs or "automerge" in jobs or "claude-code-action" in text or "ANTHROPIC" in text:
    bad.append("the core workflow runs an agent or needs a key")
print("\n".join(bad)); sys.exit(1 if bad else 0)
PY
) || miss "core auto-merge: $ca_gate: $out"
# a label that does not exist yet (before github_setup.py --apply) does not make the gate red
mkdir -p "$TMP/ca-nolabel"
printf '#!/bin/sh\ncase "$*" in *--add-label*) exit 1 ;; esac\nexit 0\n' > "$TMP/ca-nolabel/gh"; chmod +x "$TMP/ca-nolabel/gh"
ca_step() { python3 - "$1" "$2" <<'PY'
import sys
lines = open(sys.argv[1], encoding="utf-8").read().splitlines()
start = next(i for i, l in enumerate(lines) if sys.argv[2] in l and "- name:" in l)
run = next(i for i in range(start, len(lines)) if lines[i].strip() in ("run: |", "run: >-"))
indent = len(lines[run]) - len(lines[run].lstrip()) + 2
for l in lines[run + 1:]:
    if l.strip() and len(l) - len(l.lstrip()) < indent:
        break
    print(l[indent:])
PY
}
( PATH="$TMP/ca-nolabel:$PATH" PR=7 TIER=low bash -e -c "$(ca_step "$ca_t/$ca_gate" Label)" ) >/dev/null 2>&1 \
  || miss "core auto-merge: a missing risk label fails the tier job, and so the gate"

# 64b. the agent pipeline keeps what needs a key and no longer reports gate, nor autonomy; it classifies with
#      the same steps, word for word, and its jobs read the tier from its own job
out=$(python3 - "$ca_a/$ca_pipe" "$ca_a/$ca_gate" <<'PY' 2>&1
import re, sys
pipe, core = (open(f, encoding="utf-8").read() for f in sys.argv[1:])
def jobs(text):
    return dict(re.findall(r"(?ms)^  ([a-z-]+):\n(.*?)(?=^  [a-z-]+:\n|\Z)", text.split("\njobs:\n", 1)[1]))
def step(job, name):
    m = re.search(r"(?ms)^      - name: " + re.escape(name) + r".*?(?=^      - |\Z)", job)
    return m.group(0).strip() if m else ""
p, c = jobs(pipe), jobs(core)
bad = []
if "gate" in p or "autonomy" in p:
    bad.append("the agent pipeline still has the job that holds the tier")
for name in ("agent-review", "tier"):
    if name not in p:
        bad.append(f"the agent pipeline lost its {name} job")
if "automerge" in p:
    bad.append("the agent pipeline still has the automerge job (67)")
if "needs.gate" in pipe:
    bad.append("the agent pipeline still reads needs.gate")
if "--add-label \"risk:" in pipe:
    bad.append("the agent pipeline labels the tier a second time")
for name in ("Load the rules from the base branch", "Classify"):
    if not step(p.get("tier", ""), name) or step(p.get("tier", ""), name) != step(c.get("tier", ""), name):
        bad.append(f"the step {name} differs between the agent pipeline and the core workflow")
print("\n".join(bad)); sys.exit(1 if bad else 0)
PY
) || miss "core auto-merge: $ca_pipe: $out"

# 64c. the GitHub setup: auto-merge, the risk labels and the check autonomy on every team repository; the
#      agent labels and the rule that keeps Actions from approving only with agents
out=$(cd "$ca_t" && python3 -B - <<'PY' 2>&1
import pathlib, sys
sys.path.insert(0, "tools")
import autonomy, github_setup as g
root = pathlib.Path(".")
bad = []
if "autonomy" not in autonomy.own_checks(root) or "gate" in autonomy.own_checks(root):
    bad.append(f"own_checks of a team repository without agents: {autonomy.own_checks(root)}")
if g.gate_checks(root) != ("autonomy",) or g.has_agents(root):
    bad.append(f"gate_checks {g.gate_checks(root)}, has_agents {g.has_agents(root)}")
steps = g.plan("o/r", "main", "@a", agents=False, gates=("autonomy",))
what = [s["what"] for s in steps]
args = [a for s in steps for a in s["args"]]
ruleset = [s for s in steps if "ruleset" in s][0]["ruleset"]
checks = [c["context"] for r in ruleset["rules"] if r["type"] == "required_status_checks"
          for c in r["parameters"]["required_status_checks"]]
if checks[:2] != ["check", "autonomy"] or "gate" in checks:
    bad.append(f"required checks {checks}")
if "allow_auto_merge=true" not in args:
    bad.append("auto-merge is not turned on")
for label in ("risk:low", "risk:medium", "risk:high"):
    if f"label {label}" not in what:
        bad.append(f"no step creates {label}")
if any(w.startswith("label agent") or w == "label intent" for w in what):
    bad.append("agent labels without agents")
if any("can_approve_pull_request_reviews" in a for a in args):
    bad.append("the Actions approval rule without agents")
# a repository with neither workflow (a team one from before this release) is left as it was
old = g.plan("o/r", "main", "@a", agents=False, gates=())
if any("allow_auto_merge" in a for s in old for a in s["args"]) or any(s["what"].startswith("label") for s in old):
    bad.append("a repository without the gate workflow gets auto-merge or labels")
print("\n".join(bad)); sys.exit(1 if bad else 0)
PY
) || miss "core auto-merge: the GitHub setup: $out"
ca_old="$TMP/ca-old"; rm -rf "$ca_old"; cp -R "$ca_t" "$ca_old"; rm -f "$ca_old/$ca_gate"
( cd "$ca_old" && python3 -B -c "import sys, pathlib; sys.path.insert(0, 'tools'); import autonomy, github_setup as g; r = pathlib.Path('.'); assert not g.gate_checks(r) and 'autonomy' not in autonomy.own_checks(r)" ) \
  || miss "core auto-merge: a team repository without the gate workflow is said to report autonomy"
# an agent pipeline from before 0.11.1, with its gate job, keeps gate as the setup's check
ca_oa="$TMP/ca-old-agents"; rm -rf "$ca_oa"; cp -R "$ca_old" "$ca_oa"; mkdir -p "$ca_oa/.github/workflows"
printf 'name: PR pipeline\njobs:\n  tier:\n    runs-on: x\n  gate:\n    runs-on: x\n' > "$ca_oa/$ca_pipe"
( cd "$ca_oa" && python3 -B -c "import sys, pathlib; sys.path.insert(0, 'tools'); import github_setup as g; assert g.gate_checks(pathlib.Path('.')) == ('gate',), g.gate_checks(pathlib.Path('.'))" ) \
  || miss "core auto-merge: an older agent pipeline with a gate job no longer counts gate as the setup's"

# 64d. the session turns auto-merge on for the pull requests it opens, with the repository's method;
#      the gate check turns it off for a change that is not low, and the session merges a held one
#      only on a person's word
out=$(python3 - "$ca_t/AGENTS.md" <<'PY' 2>&1
import sys
text = " ".join(open(sys.argv[1], encoding="utf-8").read().split())
bad = []
for said in ("gh pr merge", "--auto", "merge_method", "`autonomy` turns it off", "A pull request the gate held back is a person's decision"):
    if said not in text:
        bad.append(f"AGENTS.md does not say {said}")
if "where the agent pipeline is installed, auto-merge merges it" in text:
    bad.append("AGENTS.md still ties auto-merge to the agent pipeline")
print("\n".join(bad)); sys.exit(1 if bad else 0)
PY
) || miss "core auto-merge: $out"

# 64e. the autonomy card of a team repository without agents says the low tier merges once the checks
#      are green, and who turns auto-merge on
ca_card=$(python3 "$ca_t/tools/autonomy_card.py" --root "$ca_t" --json 2>&1 || true)
out=$(python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
low = [m['what'] for m in d['machine'] if m['keys'] == 'governance/autonomy.yaml: low']
assert len(low) == 1, d['machine']
assert 'merge once the checks are green' in low[0] and 'the pull requests it opens' in low[0], low[0]
assert 'nothing merges it for you' not in low[0], low[0]
" <<<"$ca_card" 2>&1) || miss "core auto-merge: the card of a team repository without agents: $out"

echo "ok  auto-merge in the core of the team level (or misses reported above)"
