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
pc_change() { # <policy or ""> : the tier of "one test case removed" against its parent
  git -C "$pc" checkout -q -B pc-test main
  mkdir -p "$pc/tests"; printf 'def test_a():\n    assert 1\n\n\ndef test_b():\n    assert 2\n' > "$pc/tests/test_pc.py"
  git -C "$pc" add -A && git -C "$pc" -c user.name=t -c user.email=t@t commit -qm seed
  printf 'def test_a():\n    assert 1\n' > "$pc/tests/test_pc.py"
  git -C "$pc" -c user.name=t -c user.email=t@t commit -qam edit
  ( cd "$pc" && python3 -B tools/autonomy.py ${1:+--policy "$1"} --base HEAD~1 --head HEAD 2>/dev/null | json 'd["tier"]' )
  git -C "$pc" checkout -q main
}
[ "$(pc_change "")" = low ] || miss "person calls off: a removed test case calls a person by default"
sed 's/^  test_deletions_raise_to: low$/  test_deletions_raise_to: medium/' "$pc/governance/autonomy.yaml" > "$TMP/pc-on.yaml"
grep -q '^  test_deletions_raise_to: medium$' "$TMP/pc-on.yaml" || miss "person calls off: the policy with the test rule on was not written"
[ "$(pc_change "$TMP/pc-on.yaml")" = medium ] || miss "person calls off: the switch does not turn the test rule back on"
sed '/^  test_deletions_raise_to:/d' "$pc/governance/autonomy.yaml" > "$TMP/pc-nokey.yaml"
[ "$(pc_change "$TMP/pc-nokey.yaml")" = low ] || miss "person calls off: a policy without the key still raises a removed test case"
pc_feature() { # <policy or ""> : the tier of a feature change that edits code and rewrites one test line
  git -C "$pc" checkout -q -B pc-feature main
  mkdir -p "$pc/src" "$pc/tests"; echo 'A = 1' > "$pc/src/feature.py"; printf 'def test_f():\n    assert 1\n' > "$pc/tests/test_feature.py"
  git -C "$pc" add -A && git -C "$pc" -c user.name=t -c user.email=t@t commit -qm seed
  echo 'A = 2' > "$pc/src/feature.py"; printf 'def test_f():\n    assert 2\n' > "$pc/tests/test_feature.py"
  git -C "$pc" -c user.name=t -c user.email=t@t commit -qam feature
  ( cd "$pc" && python3 -B tools/autonomy.py ${1:+--policy "$1"} --base HEAD~1 --head HEAD 2>/dev/null | json 'd["tier"]' )
  git -C "$pc" checkout -q main
}
[ "$(pc_feature "")" = low ] || miss "person calls off: a feature change that rewrites a test line calls a person by default"
# with the rule on, the gate counts test cases, not lines (70): a rewritten line still calls no one
[ "$(pc_feature "$TMP/pc-on.yaml")" = low ] || miss "person calls off: with the test rule on, a feature change that rewrites a test line calls a person"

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
t = [m for m in d['machine'] if 'removes or disables a test' in m['what']]
assert len(t) == 1 and t[0]['switch'] == 'rules.test_deletions_raise_to: medium', t
c = [m for m in d['machine'] if m['what'].startswith('changes to skills, rules, commands and agents under .claude/')]
assert len(c) == 1 and c[0]['switch'] == 'add \"**/.claude/**\" to high' and c[0]['keys'] == 'governance/autonomy.yaml: high', c
assert not [r for r in d['called'] if 'removes or disables a test' in r['when']], d['called']
" 2>&1) || miss "person calls off: the card's two switches: $out"
out=$(python3 "$TMP/pc-back/tools/autonomy_card.py" --root "$TMP/pc-back" --json 2>&1 | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
assert not [m for m in d['machine'] if '.claude/' in m['what']], d['machine']
" 2>&1) || miss "person calls off: the card still says .claude/ merges alone after the owner put it back: $out"
rm -rf "$TMP/pc-skills"; cp -R "$pc" "$TMP/pc-skills"
subst 's|^  - "\*\*/\.claude/settings\*"$|  - "**/.claude/settings*"\
  - ".claude/skills/**"|' "$TMP/pc-skills/governance/autonomy.yaml"
out=$(python3 "$TMP/pc-skills/tools/autonomy_card.py" --root "$TMP/pc-skills" --json 2>&1 | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
c = [m for m in d['machine'] if '.claude/' in m['what']]
assert len(c) == 1 and c[0]['what'].startswith('changes to rules, commands and agents under .claude/'), c
" 2>&1) || miss "person calls off: with only skills under high, the card does not name what still merges alone under .claude/: $out"
rm -rf "$TMP/pc-on"; cp -R "$pc" "$TMP/pc-on"; cp "$TMP/pc-on.yaml" "$TMP/pc-on/governance/autonomy.yaml"
out=$(python3 "$TMP/pc-on/tools/autonomy_card.py" --root "$TMP/pc-on" --json 2>&1 | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
assert not [m for m in d['machine'] if 'removes or disables a test' in m['what']], d['machine']
r = [r for r in d['called'] if r['when'] == 'A change removes or disables a test']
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
             "the merge waits for a person's word",
             "An agent that GitHub started (from an issue, a comment or CI) never merges it"):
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
if "The rules change" not in skill or "after the pull request named that row" not in skill:
    bad.append("the autonomy-change skill does not have the pull request name its card row before the person's word")
if "presses merge" in skill:
    bad.append("the autonomy-change skill still says a person presses merge")
for path in ("presets/_core/team/governance/autonomy.yaml.tmpl", "presets/_core/team/tools/autonomy.py"):
    if "a person merges it" in (plugin / path).read_text(encoding="utf-8"):
        bad.append(f"{path} still says a person merges a medium change")
setup = " ".join((plugin / "presets/_core/team/tools/github_setup.py").read_text(encoding="utf-8").split())
if "never merges a medium or high pull request itself" in setup or "only on {who}'s word" not in setup:
    bad.append("github_setup.py's help for one decider does not say a merge waits for the person's word")
if "never merges a rule change itself" in " ".join((plugin / "skills/github/SKILL.md").read_text(encoding="utf-8").split()):
    bad.append("the github skill still says the machine never merges a rule change itself")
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

# 69e. the upgrade says which person calls it switched off, one line each; a policy that set the
#      test rule itself is marked, with no line. 0.0.1 stands for a release whose template raised a
#      weakened test and held all of .claude/, 0.0.2 for this one.
pc_rel() { # <dir> <version> [old]
  mkdir -p "$(dirname "$1")"; rm -rf "$1"; cp -R "$ROOT/plugins/repo-setup" "$1"
  find "$1" -name __pycache__ -prune -exec rm -rf {} +
  subst "s/\"version\": \"[^\"]*\"/\"version\": \"$2\"/" "$1/.claude-plugin/plugin.json"
  [ -z "${3:-}" ] || {
    subst 's/^  test_deletions_raise_to: low$/  test_deletions_raise_to: medium/' "$1/presets/_core/team/governance/autonomy.yaml.tmpl"
    subst 's|^  - "\*\*/\.claude/settings\*"$|  - "**/.claude/**"|' "$1/presets/_core/team/governance/autonomy.yaml.tmpl"
    subst 's|^\*\*/\.claude/settings\*  @|**/.claude/**  @|' "$1/presets/_core/team/dot.github/CODEOWNERS.tmpl"
  }
}
pc_old="$TMP/pc-arch/repo-setup-v0.0.1"; pc_rel "$pc_old" 0.0.1 old
pc_new="$TMP/pc-arch/repo-setup-v0.0.2"; pc_rel "$pc_new" 0.0.2
grep -q '^  test_deletions_raise_to: medium$' "$pc_old/presets/_core/team/governance/autonomy.yaml.tmpl" \
  && grep -q '^  - "\*\*/\.claude/\*\*"$' "$pc_old/presets/_core/team/governance/autonomy.yaml.tmpl" \
  || miss "person calls off: the stand-in for the old release does not have the old policy"
pc_up() { # <repo> [sed of the policy] [python run in the repo]: <repo>.json and <repo>.rc
  local r="$1" rc=0; rm -rf "$r"; mkdir -p "$r"; git -C "$r" init -q -b main
  python3 "$pc_old/scripts/apply.py" --target "$r" --preset python --level team --var project_name=U --var description=x --var owner=acme >/dev/null
  [ -z "${2:-}" ] || subst "$2" "$r/governance/autonomy.yaml"
  [ -z "${3:-}" ] || ( cd "$r" && python3 -c "$3" )
  python3 "$pc_new/scripts/apply.py" --target "$r" --json --base-from "$TMP/pc-arch" > "$r.json" 2> "$r.err" || rc=$?
  echo "$rc" > "$r.rc"
}
pc_notes() { python3 -c "
import json, sys
d = json.load(open(sys.argv[1]))
print('\n'.join(n for n in d.get('notes', []) if 'autonomy.yaml' in n))" "$1.json" 2>/dev/null; }
pc_moved() { # <repo>: the policy has both new lines
  grep -q '^  test_deletions_raise_to: low$' "$1/governance/autonomy.yaml" && grep -q '^  - "\*\*/\.claude/settings\*"$' "$1/governance/autonomy.yaml"
}
pc_up "$TMP/pc-up"
pc_moved "$TMP/pc-up" || miss "person calls off: an untouched policy did not move on upgrade ($(head -c 300 "$TMP/pc-up.err"))"
pc_n=$(pc_notes "$TMP/pc-up")
case "$pc_n" in *"rules.test_deletions_raise_to is now low"*"rules.test_deletions_raise_to: medium"*) ;; *) miss "person calls off: the upgrade does not say the test rule is off, and how to keep it: '$pc_n'" ;; esac
case "$pc_n" in *'high no longer names **/.claude/**'*'put "**/.claude/**" back under high'*) ;; *) miss "person calls off: the upgrade does not say .claude/ left high, and how to keep it: '$pc_n'" ;; esac
( cd "$TMP/pc-up" && python3 -B tools/autonomy.py --check-codeowners >/dev/null 2>&1 ) || miss "person calls off: after the upgrade CODEOWNERS does not match the policy"
pc_up "$TMP/pc-up-edited" 's/^required_checks: \[\]$/required_checks: [browser]/' \
  "import pathlib; p = pathlib.Path('governance/autonomy.yaml'); t = p.read_text(); assert t.count('  - \".gitleaks*\"\n') == 1; p.write_text(t.replace('  - \".gitleaks*\"\n', '  - \".gitleaks*\"\n  - \"infra/**\"\n'))"
pc_moved "$TMP/pc-up-edited" || miss "person calls off: a policy edited elsewhere did not move on upgrade"
grep -q '^required_checks: \[browser\]$' "$TMP/pc-up-edited/governance/autonomy.yaml" && grep -q '^  - "infra/\*\*"$' "$TMP/pc-up-edited/governance/autonomy.yaml" \
  || miss "person calls off: the upgrade lost the repository's own lines"
[ "$(pc_notes "$TMP/pc-up-edited" | grep -c 'is now low\|no longer names')" = 2 ] || miss "person calls off: a policy merged on upgrade does not get both lines: '$(pc_notes "$TMP/pc-up-edited")'"
pc_up "$TMP/pc-up-own" 's/^  test_deletions_raise_to: medium$/  test_deletions_raise_to: high/'
grep -q '^  test_deletions_raise_to: high$' "$TMP/pc-up-own/governance/autonomy.yaml" && grep -q '^<<<<<<<' "$TMP/pc-up-own/governance/autonomy.yaml" \
  || miss "person calls off: the upgrade did not keep, between conflict markers, a test rule the repository set itself"
[ "$(cat "$TMP/pc-up-own.rc")" = 1 ] || miss "person calls off: a policy whose test rule the repository set is not marked ($(cat "$TMP/pc-up-own.rc"))"
case "$(pc_notes "$TMP/pc-up-own")" in *"is now low"*) miss "person calls off: a marked policy is told the test rule is now low" ;; esac
case "$(pc_notes "$TMP/pc-up-own")" in *'high no longer names **/.claude/**'*) ;; *) miss "person calls off: a policy marked at the test rule is not told .claude/ left high, though that line moved" ;; esac
# a policy whose owner narrowed .claude/ itself (as onehub-inventory did) is marked there, and still
# told that the test rule, which moved outside the markers, is off
pc_up "$TMP/pc-up-narrow" 's|^  - "\*\*/\.claude/\*\*"$|  - ".claude/settings*"|'
[ "$(cat "$TMP/pc-up-narrow.rc")" = 1 ] && grep -q '^<<<<<<<' "$TMP/pc-up-narrow/governance/autonomy.yaml" \
  || miss "person calls off: a policy that narrowed .claude/ itself is not marked ($(cat "$TMP/pc-up-narrow.rc"))"
pc_n=$(pc_notes "$TMP/pc-up-narrow")
case "$pc_n" in *"rules.test_deletions_raise_to is now low"*) ;; *) miss "person calls off: a policy marked at .claude/ is not told the test rule is off: '$pc_n'" ;; esac
case "$pc_n" in *"no longer names"*) miss "person calls off: a policy that narrowed .claude/ itself is told .claude/ left high" ;; esac
out=$(python3 -c "
import sys; sys.path.insert(0, sys.argv[1])
from policy_notes import policy_notes
assert policy_notes('README.md', b'', b'') == []
" "$S" 2>&1) || miss "person calls off: policy_notes speaks of a file that is not the policy: $out"


# 69f. the replay of a repository's merges counts the tiers a policy gives them: three merges, one of
#      them a rule change and one a removed test case, which only the policy with the test rule on raises
rp="$TMP/pc-replay"; rm -rf "$rp"; mkdir -p "$rp/src" "$rp/governance" "$rp/tests"; git -C "$rp" init -q -b main
rp_git() { git -C "$rp" -c user.name=t -c user.email=t@t "$@"; }
echo a > "$rp/src/a.py"; echo x > "$rp/governance/x.yaml"; printf 'def test_a():\n    assert 1\n\n\ndef test_b():\n    assert 2\n' > "$rp/tests/test_a.py"
rp_git add -A && rp_git commit -qm init
rp_merge() { # <branch> <file> <python edit>
  rp_git checkout -q -b "$1" main && ( cd "$rp" && python3 -c "$3" ) && rp_git commit -qam "$1" \
    && rp_git checkout -q main && rp_git merge -q --no-ff -m "merge $1" "$1"
}
rp_merge product src/a.py "open('src/a.py', 'a').write('b\n')"
rp_merge rules governance/x.yaml "open('governance/x.yaml', 'a').write('y\n')"
rp_merge tests tests/test_a.py "open('tests/test_a.py', 'w').write('def test_a():\n    assert 1\n')"
out=$(python3 "$ROOT/tests/replay_tiers.py" --repo "$rp" --policy "$pc/governance/autonomy.yaml" 2>&1 | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
assert d['merges'] == 3 and d['unreadable'] == 0, d
assert d['tiers'] == {'low': 2, 'medium': 0, 'high': 1}, d
" 2>&1) || miss "person calls off: the replay under the born policy: $out"
out=$(python3 "$ROOT/tests/replay_tiers.py" --repo "$rp" --policy "$TMP/pc-on.yaml" 2>&1 | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
assert d['tiers'] == {'low': 1, 'medium': 1, 'high': 1}, d
assert d['reasons'].get('removes or disables a test') == 1, d
" 2>&1) || miss "person calls off: the replay under the policy with the test rule on: $out"

# 69g. the principles, the seam and the changelog say it: a changed test calls no one, the owner can
#      put a person back, and a person's word merges a held pull request
out=$(python3 - "$ROOT" <<'PY' 2>&1
import re, sys
root = sys.argv[1]
def flat(path):
    return " ".join(open(f"{root}/{path}", encoding="utf-8").read().split())
page = flat("docs/setup-principles.md")
bad = []
if "test bị bỏ" in page:
    bad.append("the page still says a dropped test calls a person")
row = re.search(r"\| Máy thấy rào bị nới:[^|]*\|", page)
if not row or "thứ `check` chạy bị bớt" not in row.group(0):
    bad.append("the row of a loosened guard does not name CI or make check running less")
row = re.search(r"\| Chủ kho đã cấu hình thêm[^|]*\|", page)
if not row or "`rules.test_deletions_raise_to`" not in row.group(0):
    bad.append("the row of what the owner configured does not name the test rule")
gaps = page.split("## Chỗ còn hở", 1)[-1].split("## Nguồn", 1)[0]
if "Một test bị nới không gọi ai lúc gộp" not in gaps:
    bad.append("the gaps do not say a loosened test calls no one")
raw = open(f"{root}/docs/setup-principles.md", encoding="utf-8").read().splitlines()
row = next((line for line in raw if line.startswith("| 3 |")), "")
if not re.search(r"\b69\b", row.rstrip(" |").rsplit("|", 1)[-1]):
    bad.append("rule 3 of the code table does not name section 69")
row = next((line for line in raw if line.startswith("| Pull request đổi luật chơi")), "")
if "lời gộp" not in row:
    bad.append("the row of a rule change does not say the one owner's word to merge decides")
if "Lời gộp" not in flat("docs/seam-contracts.md"):
    bad.append("docs/seam-contracts.md has no section on the merge word")
log = open(f"{root}/CHANGELOG.md", encoding="utf-8").read()
# from Unreleased down to 0.11.0: the entry stays found once its release is dated
since = log.split("## Unreleased", 1)[-1].split("\n## 0.11.0 ", 1)[0]
entry = next((e for e in since.split("\n### ") if "test_deletions_raise_to" in e), "")
if "What breaks on upgrade" not in entry:
    bad.append("CHANGELOG.md has no entry since 0.11.0 on the test rule with what breaks on upgrade")
print("\n".join(bad)); sys.exit(1 if bad else 0)
PY
) || miss "person calls off: the docs: $out"

echo "ok  person calls off by default (or misses reported above)"
