# 69. No person is called by default where no machine has seen a guard loosened
#     (docs/superpowers/specs/2026-12-04-person-calls-off-by-default-design.md, step 1): the test rule
#     is off until the owner sets `rules.test_deletions_raise_to: medium`, under `.claude/` only the
#     settings are `high`, and a person's word is the decision to merge a held pull request.
#     Sourced by tests/run.sh; uses its ROOT, S, TMP, json, subst and miss.

pc="$TMP/person-calls-off"; rm -rf "$pc"; mkdir -p "$pc"; git -C "$pc" init -q -b main
python3 "$S/apply.py" --target "$pc" --preset python --level team --var project_name=A --var description=x --var owner=acme >/dev/null
git -C "$pc" add -A && git -C "$pc" -c user.name=t -c user.email=t@t commit -qm init
pc_tier() { ( cd "$pc" && python3 -B tools/autonomy.py --files "$@" 2>/dev/null | json 'd["tier"]' ); }
pc_card() { python3 "$pc/tools/autonomy_card.py" --root "$pc" --json 2>&1; }

# 69a. the policy a team repository is born with switches the test rule off, and a policy that
#      does not name the key is read the same way
grep -q '^  test_deletions_raise_to: low$' "$pc/governance/autonomy.yaml" || miss "person calls off: the born policy does not say test_deletions_raise_to: low"
pc_change() { # <policy or ""> : the tier of "one line of a test rewritten" against its parent
  git -C "$pc" checkout -q -B pc-test main
  mkdir -p "$pc/tests"; printf 'def test_a():\n    assert 1\n' > "$pc/tests/test_pc.py"
  git -C "$pc" add -A && git -C "$pc" -c user.name=t -c user.email=t@t commit -qm seed
  printf 'def test_a():\n    pass\n' > "$pc/tests/test_pc.py"
  git -C "$pc" -c user.name=t -c user.email=t@t commit -qam edit
  ( cd "$pc" && python3 -B tools/autonomy.py ${1:+--policy "$1"} --base HEAD~1 --head HEAD 2>/dev/null | json 'd["tier"]' )
  git -C "$pc" checkout -q main
}
[ "$(pc_change "")" = low ] || miss "person calls off: a rewritten test line calls a person by default"
sed 's/^  test_deletions_raise_to: low$/  test_deletions_raise_to: medium/' "$pc/governance/autonomy.yaml" > "$TMP/pc-on.yaml"
grep -q '^  test_deletions_raise_to: medium$' "$TMP/pc-on.yaml" || miss "person calls off: the policy with the test rule on was not written"
[ "$(pc_change "$TMP/pc-on.yaml")" = medium ] || miss "person calls off: the switch does not turn the test rule back on"
sed '/^  test_deletions_raise_to:/d' "$pc/governance/autonomy.yaml" > "$TMP/pc-nokey.yaml"
[ "$(pc_change "$TMP/pc-nokey.yaml")" = low ] || miss "person calls off: a policy without the key still raises a rewritten test"

# 69b. under .claude/ only the settings are a rule of the game; skills, rules, commands and agents
#      follow the default, also in a folder that happens to be called settings
for f in .claude/settings.json .claude/settings.local.json apps/web/.claude/settings.local.json .mcp.json; do
  [ "$(pc_tier "$f")" = high ] || miss "person calls off: $f is $(pc_tier "$f"), want high"
done
for f in .claude/skills/x/SKILL.md .claude/rules/x.md .claude/commands/x.md .claude/agents/x.md .claude/skills/settings/SKILL.md .claude/settings/x.md; do
  [ "$(pc_tier "$f")" = low ] || miss "person calls off: $f is $(pc_tier "$f") by its path, want low"
done
( cd "$pc" && python3 -B tools/autonomy.py --check-codeowners >/dev/null 2>&1 ) || miss "person calls off: CODEOWNERS does not match the born policy"
# the feature loop's usual change calls nobody
[ "$(pc_tier src/app.py tests/test_app.py tools/new_tool.py .claude/skills/x/SKILL.md)" = low ] || miss "person calls off: a usual feature change is not low"
# the owner puts the folder back: it is high again, and CODEOWNERS follows
rm -rf "$TMP/pc-back"; cp -R "$pc" "$TMP/pc-back"
subst 's|^  - "\*\*/\.claude/settings\*"$|  - "**/.claude/**"|' "$TMP/pc-back/governance/autonomy.yaml"
grep -q '^  - "\*\*/\.claude/\*\*"$' "$TMP/pc-back/governance/autonomy.yaml" || miss "person calls off: the policy with .claude/ put back was not written"
[ "$(cd "$TMP/pc-back" && python3 -B tools/autonomy.py --files .claude/skills/x/SKILL.md 2>/dev/null | json 'd["tier"]')" = high ] || miss "person calls off: putting **/.claude/** back does not make a skill high"
( cd "$TMP/pc-back" && python3 -B tools/autonomy.py --write-codeowners >/dev/null && python3 -B tools/autonomy.py --check-codeowners >/dev/null 2>&1 ) || miss "person calls off: CODEOWNERS cannot follow the folder put back"

# 69c. the card gives both switches, and drops a line once the owner used its switch
out=$(pc_card | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
t = [m for m in d['machine'] if 'test code' in m['what']]
assert len(t) == 1 and t[0]['switch'] == 'rules.test_deletions_raise_to: medium', t
c = [m for m in d['machine'] if m['what'].startswith('changes to skills, rules, commands and agents under .claude/')]
assert len(c) == 1 and c[0]['switch'] == 'add \"**/.claude/**\" to high' and c[0]['keys'] == 'governance/autonomy.yaml: high', c
assert not [r for r in d['called'] if 'test code' in r['when']], d['called']
" 2>&1) || miss "person calls off: the card's two switches: $out"
out=$(python3 "$TMP/pc-back/tools/autonomy_card.py" --root "$TMP/pc-back" --json 2>&1 | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
assert not [m for m in d['machine'] if '.claude/' in m['what']], d['machine']
" 2>&1) || miss "person calls off: the card still says .claude/ merges alone after the owner put it back: $out"
rm -rf "$TMP/pc-on"; cp -R "$pc" "$TMP/pc-on"; cp "$TMP/pc-on.yaml" "$TMP/pc-on/governance/autonomy.yaml"
out=$(python3 "$TMP/pc-on/tools/autonomy_card.py" --root "$TMP/pc-on" --json 2>&1 | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
assert not [m for m in d['machine'] if 'test code' in m['what']], d['machine']
r = [r for r in d['called'] if r['when'] == 'A change removes, rewrites or disables test code']
assert len(r) == 1 and 'rules.test_deletions_raise_to' in r[0]['keys'], d['called']
" 2>&1) || miss "person calls off: the card of a policy with the test rule on: $out"
case "$(python3 "$pc/tools/autonomy_card.py" --root "$pc")" in *'To have a person here: add "**/.claude/**" to high'*) ;; *) miss "person calls off: the printed card does not show the switch for .claude/" ;; esac

# 69d. a person's word is the decision to merge; the generated rules say when the machine merges,
#      and add no stop; the test rule is kept by word, the agent rule by the gate
out=$(python3 - "$pc/AGENTS.md" "$pc/.claude/skills/autonomy-change/SKILL.md" "$ROOT/plugins/repo-setup" <<'PY' 2>&1
import pathlib, sys
rules, skill = (" ".join(pathlib.Path(p).read_text(encoding="utf-8").split()) for p in sys.argv[1:3])
plugin = pathlib.Path(sys.argv[3])
bad = []
for said in ("A pull request the gate held back is a person's decision",
             "A person's word is that decision",
             "the workflow that drives you recorded it",
             "merge it with the repository's `merge_method`",
             "the merge waits for a person's word"):
    if said not in rules:
        bad.append(f"AGENTS.md does not say: {said}")
for gone in ("never merge it yourself", "a person presses merge", "Do not merge a pull request yourself"):
    if gone in rules:
        bad.append(f"AGENTS.md still says: {gone}")
if "Never merge it and never turn on auto-merge" in skill:
    bad.append("the autonomy-change skill still says never merge")
if "When the person tells you to merge this pull request" not in skill:
    bad.append("the autonomy-change skill does not take the person's word")
if "the gate raises a deleted or weakened test" in skill:
    bad.append("the autonomy-change skill still says the gate raises a weakened test")
for key in ("rules.test_deletions_raise_to: medium", '"**/.claude/**"'):
    if key not in skill:
        bad.append(f"the autonomy-change skill has no row for {key}")
frag = (plugin / "presets/_core/team/+AGENTS.md/55-autonomy.md").read_text(encoding="utf-8")
flat = " ".join(frag.split())
if "Never delete or weaken a test to get green. <!-- kept: word -->" not in flat:
    bad.append("the rule about tests is not an item of its own, kept by word")
if "Never loosen an `agent:` setting in `ontology/` on your own. <!-- kept: autonomy-gate -->" not in flat:
    bad.append("the rule about agent settings is not an item of its own, kept by the gate")
for agent in ("agent-implement.yml", "agent-ci-fix.yml"):
    text = (plugin / "capabilities/github-agents/team/dot.github/workflows" / agent).read_text(encoding="utf-8")
    if "never merge it" not in text:
        bad.append(f"{agent} lost its never merge")
print("\n".join(bad)); sys.exit(1 if bad else 0)
PY
) || miss "person calls off: the merge sentences: $out"

echo "ok  person calls off by default (or misses reported above)"
