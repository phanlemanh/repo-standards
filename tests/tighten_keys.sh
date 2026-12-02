# 67. Ways to tighten (docs/superpowers/specs/2026-12-01-automation-by-default-design.md, step 4b):
#     two keys of governance/autonomy.yaml put a person back where the owner wants one, and the
#     agent pipeline no longer turns auto-merge on with GITHUB_TOKEN (its merges started no workflow
#     on the default branch, design 2.6). `auto_merge: false`: nothing turns auto-merge on, and the
#     gate holds it off for every tier. `review: agent` (with github-agents): the reviewer agent
#     runs on each pull request and its verdict is the required check `agent-review`. The card
#     gives each thing the machine does alone the switch that puts a person there.
#     Sourced by tests/run.sh; uses its ROOT, S, TMP, json, subst and miss.

tk_install() { mkdir -p "$1"; git -C "$1" init -q -b main
  python3 "$S/apply.py" --target "$1" "${@:2}" --var project_name=A --var description=x --var owner=acme >/dev/null; }
tk_t="$TMP/tk-team"; tk_install "$tk_t" --preset python --level team
tk_a="$TMP/tk-agents"; tk_install "$tk_a" --preset python --level team --with github-agents
tk_gov() { ( cd "$1" && python3 -B tools/autonomy.py --write-codeowners >/dev/null && python3 -B tools/autonomy.py --check-codeowners >/dev/null 2>"$TMP/tk-gov.err" ); }
tk_set() { python3 - "$1/governance/autonomy.yaml" "$2" "$3" <<'PY'
import re, sys
path, key, value = sys.argv[1:]
text = open(path, encoding="utf-8").read()
text, n = re.subn(rf"(?m)^{re.escape(key)}:.*$", f"{key}: {value}", text)
assert n == 1, (key, n)
open(path, "w", encoding="utf-8").write(text)
PY
}
tk_fresh() { rm -rf "$2" && cp -R "$1" "$2"; }

# 67a. the two keys are in the policy a repository is born with, at their open setting, and the
#      policy check reads them
grep -q '^auto_merge: true$' "$tk_t/governance/autonomy.yaml" || miss "tighten: the policy has no auto_merge: true"
grep -q '^review: none$' "$tk_t/governance/autonomy.yaml" || miss "tighten: the policy has no review: none"
tk_gov "$tk_t" || miss "tighten: the policy a repository is born with is refused: $(cat "$TMP/tk-gov.err")"
tk_c="$TMP/tk-case"
for tk_bad in "auto_merge|maybe|auto_merge" "review|human|review" "review|agent|github-agents"; do
  IFS='|' read -r tk_key tk_val tk_said <<<"$tk_bad"
  tk_fresh "$tk_t" "$tk_c"; tk_set "$tk_c" "$tk_key" "$tk_val"
  if tk_gov "$tk_c"; then miss "tighten: $tk_key: $tk_val was accepted in a repository without agents"; fi
  grep -q "$tk_said" "$TMP/tk-gov.err" || miss "tighten: the refusal of $tk_key: $tk_val does not name $tk_said ($(cat "$TMP/tk-gov.err"))"
done
tk_fresh "$tk_a" "$tk_c"; tk_set "$tk_c" review agent
tk_gov "$tk_c" || miss "tighten: review: agent is refused with github-agents: $(cat "$TMP/tk-gov.err")"
sed 's/^  check: ""$/  check: evidence/' "$tk_c/governance/autonomy.yaml" > "$tk_c/p.tmp" && mv "$tk_c/p.tmp" "$tk_c/governance/autonomy.yaml"
if tk_gov "$tk_c"; then miss "tighten: review: agent next to a proof was accepted: one verdict, paid for once"; fi
tk_fresh "$tk_a" "$tk_c"; tk_set "$tk_c" required_checks '[agent-review]'
if tk_gov "$tk_c"; then miss "tighten: the setup's own agent-review was accepted under required_checks"; fi

# 67b. the gate hands both keys to the workflows, from the base branch, as it hands the proof
tk_fresh "$tk_t" "$tk_c"; tk_set "$tk_c" auto_merge false
out=$(cd "$tk_c" && python3 -B tools/autonomy.py --files src/app.py 2>/dev/null | python3 -c "
import json, sys
d = json.load(sys.stdin)
assert d['auto_merge'] is False and d['review'] == 'none', d
" 2>&1) || miss "tighten: the gate does not report auto_merge and review: $out"
rm -f "$TMP/tk-out"
( cd "$tk_c" && GITHUB_OUTPUT="$TMP/tk-out" python3 -B tools/autonomy.py --files src/app.py --github >/dev/null 2>&1 )
grep -q '^auto_merge=false$' "$TMP/tk-out" 2>/dev/null && grep -q '^review=none$' "$TMP/tk-out" 2>/dev/null \
  || miss "tighten: the gate does not write auto_merge and review for the workflows: $(cat "$TMP/tk-out" 2>/dev/null)"

# 67c. the gate holds auto-merge off for every tier when the policy says auto_merge: false
tk_hold=$(grep -A1 'name: Hold a change' "$tk_t/.github/workflows/autonomy-gate.yml" | tail -1)
case "$tk_hold" in *"needs.tier.outputs.tier != 'low'"*"needs.tier.outputs.auto_merge == 'false'"*) ;; *) miss "tighten: the gate does not hold auto-merge off under auto_merge: false: $tk_hold" ;; esac
grep -q 'auto_merge: ${{ steps.tier.outputs.auto_merge }}' "$tk_t/.github/workflows/autonomy-gate.yml" \
  || miss "tighten: the tier job does not hand auto_merge on"

# 67d. the agent pipeline turns nothing on: no automerge job, no merge command; its reviewer is the
#      job agent-review, run only under review: agent, red unless the verdict is approved
out=$(python3 - "$tk_a/.github/workflows/pr-pipeline.yml" <<'PY' 2>&1
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
jobs = dict(re.findall(r"(?ms)^  ([a-z-]+):\n(.*?)(?=^  [a-z-]+:\n|\Z)", text.split("\njobs:\n", 1)[1]))
bad = []
if set(jobs) != {"tier", "agent-review"}:
    bad.append(f"jobs are {sorted(jobs)}, want tier and agent-review")
if "gh pr merge" in text or "--auto" in text:
    bad.append("the pipeline still turns auto-merge on")
review = jobs.get("agent-review", "")
for said in ("needs.tier.outputs.review == 'agent'", "agent-review:approved", "exit 1"):
    if said not in review:
        bad.append(f"the agent-review job does not say {said}")
if "review: ${{ steps.tier.outputs.review }}" not in jobs.get("tier", ""):
    bad.append("the tier job does not hand review on")
print("\n".join(bad)); sys.exit(1 if bad else 0)
PY
) || miss "tighten: pr-pipeline.yml: $out"

# 67e. the GitHub setup follows the keys: auto-merge off under auto_merge: false; agent-review
#      required under review: agent, with agents
tk_plan() { ( cd "$1" && python3 -B - <<'PY'
import json, pathlib, sys
sys.path.insert(0, "tools")
import autonomy, github_setup as g
root = pathlib.Path(".")
policy = autonomy.load_policy(root)
print(json.dumps(g.plan("o/r", "main", "@a", g.has_agents(root), gates=g.gate_checks(root),
                        auto_merge=autonomy.auto_merge(policy), review=autonomy.review_check(policy, root))))
PY
) }
tk_args() { python3 -c "import json,sys; print(' '.join(a for s in json.load(sys.stdin) for a in s['args']))"; }
tk_checks() { python3 -c "
import json, sys
steps = json.load(sys.stdin)
r = [s for s in steps if 'ruleset' in s][0]['ruleset']['rules']
print(','.join(c['context'] for x in r if x['type'] == 'required_status_checks' for c in x['parameters']['required_status_checks']))"; }
tk_fresh "$tk_t" "$tk_c"; tk_set "$tk_c" auto_merge false
case "$(tk_plan "$tk_c" | tk_args)" in *"allow_auto_merge=false"*) ;; *) miss "tighten: auto_merge: false does not turn auto-merge off on GitHub" ;; esac
case "$(tk_plan "$tk_t" | tk_args)" in *"allow_auto_merge=true"*) ;; *) miss "tighten: auto-merge is no longer turned on by default" ;; esac
tk_fresh "$tk_a" "$tk_c"; tk_set "$tk_c" review agent
case ",$(tk_plan "$tk_c" | tk_checks)," in *",agent-review,"*) ;; *) miss "tighten: review: agent does not require agent-review: $(tk_plan "$tk_c" | tk_checks)" ;; esac
case ",$(tk_plan "$tk_a" | tk_checks)," in *",agent-review,"*) miss "tighten: agent-review is required without review: agent" ;; esac

# 67f. AGENTS.md says when the session does not turn auto-merge on
grep -q 'auto_merge: false' "$tk_t/AGENTS.md" || miss "tighten: AGENTS.md does not say auto_merge: false"

# 67g. the card gives each thing the machine does alone its switch; under auto_merge: false it claims no merge
tk_card() { python3 "$1/tools/autonomy_card.py" --root "$1" --json 2>&1; }
out=$(tk_card "$tk_t" | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
assert all(set(m) == {'what', 'keys', 'switch'} for m in d['machine']), d['machine']
code = [m for m in d['machine'] if m['what'].startswith('product code')]
assert len(code) == 1 and code[0]['switch'] == 'default: medium', code
dep = [m for m in d['machine'] if 'dependency update (patch)' in m['what']]
assert dep and dep[0]['switch'] == 'rules.dependency_updates.patch: medium', dep
" 2>&1) || miss "tighten: the card's switches: $out"
tk_fresh "$tk_t" "$tk_c"; tk_set "$tk_c" auto_merge false
out=$(tk_card "$tk_c" | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
low = [m['what'] for m in d['machine'] if m['what'].startswith('changes to ')]
assert low and 'nothing merges it for you' in low[0] and 'merge once' not in low[0].split(';')[0], low
" 2>&1) || miss "tighten: under auto_merge: false the card still claims a merge: $out"
out=$(python3 "$tk_t/tools/autonomy_card.py" --root "$tk_t" 2>&1)
case "$out" in *"To have a person here: default: medium"*) ;; *) miss "tighten: the printed card does not show the switch that puts a person there" ;; esac

# 67h. the skill that drafts a change of autonomy knows both keys
tk_sk="$tk_t/.claude/skills/autonomy-change/SKILL.md"
grep -q '`auto_merge: false`' "$tk_sk" && grep -q '`review: agent`' "$tk_sk" || miss "tighten: the autonomy-change skill does not name auto_merge: false and review: agent"

# 67i. an upgrade brings the two keys into a policy that set its own merge_method or required_checks,
#      without a conflict (found by the readiness check of 0.12.0 on design-ci-probe: the keys sat
#      right under merge_method, and a repository that had changed that line was marked)
out=$(python3 - "$ROOT/plugins/repo-setup/presets/_core/team/governance/autonomy.yaml.tmpl" <<'PY2' 2>&1
import pathlib, re, subprocess, sys, tempfile
tmpl = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8").replace("{{owner_handle}}", "acme")
keys = re.search(r"(?ms)^# Whether a pull request merges by itself.*?^review: none\n\n", tmpl)
assert keys, "the two keys and their comments are not one block"
before = tmpl.replace(keys.group(0), "")          # the policy of a release before the keys
bad = []
for what, edit in (("merge_method", ("merge_method: squash", "merge_method: merge")),
                   ("required_checks", ("required_checks: []", "required_checks: [browser]"))):
    base = before.replace("{{merge_method}}", "squash")
    ours = base.replace(*edit)
    theirs = tmpl.replace("{{merge_method}}", "merge" if what == "merge_method" else "squash")
    with tempfile.TemporaryDirectory() as d:
        o, b, t = (pathlib.Path(d) / n for n in ("ours", "base", "theirs"))
        o.write_text(ours); b.write_text(base); t.write_text(theirs)
        rc = subprocess.run(["git", "merge-file", "-p", str(o), str(b), str(t)], capture_output=True, text=True)
    if rc.returncode != 0:
        bad.append(f"a policy that set its own {what} gets a conflict")
    elif edit[1] not in rc.stdout or "auto_merge: true" not in rc.stdout:
        bad.append(f"the merge lost {edit[1]} or the new keys")
print("\n".join(bad)); sys.exit(1 if bad else 0)
PY2
) || miss "tighten: the upgrade of an edited policy: $out"

echo "ok  ways to tighten: auto_merge and review (or misses reported above)"
