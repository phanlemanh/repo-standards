# 65. Automation by default (docs/superpowers/specs/2026-12-01-automation-by-default-design.md, step 4a):
#     a team repository is born with `default: low`. No person checks by default: product code merges
#     once the required checks pass, and a person comes in where something is decided, where the
#     machine sees a guard loosened, or where the owner adds one (rule 2 of docs/setup-principles.md).
#     `proof.check` is no longer the condition for low; it names a stronger check the owner wants.
#     Sourced by tests/run.sh; uses its ROOT, S, TMP, json, subst and miss.

dl="$TMP/default-low"; rm -rf "$dl"; mkdir -p "$dl"; git -C "$dl" init -q -b main
python3 "$S/apply.py" --target "$dl" --preset python --level team --var project_name=A --var description=x --var owner=acme >/dev/null
dl_policy="$dl/governance/autonomy.yaml"
dl_gov() { ( cd "$dl" && python3 -B tools/autonomy.py --write-codeowners >/dev/null && python3 -B tools/autonomy.py --check-codeowners >/dev/null 2>"$TMP/dl-gov.err" ); }
dl_tier() { ( cd "$dl" && python3 -B tools/autonomy.py --files "$1" 2>/dev/null | json 'd["tier"]' ); }
dl_card() { python3 "$dl/tools/autonomy_card.py" --root "$dl" --json 2>&1; }

# 65a. the policy a team repository is born with: default low, no proof needed, dependency updates
#      low up to minor; it is accepted, and only the rules of the game keep an owner
grep -q '^default: low$' "$dl_policy" || miss "default low: the policy is not born with default: low: $(grep '^default:' "$dl_policy")"
grep -q '^  check: ""$' "$dl_policy" || miss "default low: the policy names a proof at birth"
out=$(python3 - "$dl_policy" <<'PY' 2>&1
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
dep = dict(re.findall(r"(?m)^    (patch|minor|major): (\w+)$", text))
assert dep == {"patch": "low", "minor": "low", "major": "medium"}, dep
assert "without a proof is refused" not in text, "the policy still says default low is refused without a proof"
PY
) || miss "default low: the policy: $out"
dl_gov || miss "default low: make governance refuses the policy a repository is born with: $(cat "$TMP/dl-gov.err")"
if grep -q '^\*  ' "$dl/.github/CODEOWNERS"; then miss "default low: CODEOWNERS still gives every path an owner: $(grep '^\*' "$dl/.github/CODEOWNERS")"; fi
grep -q '^/governance/\*\*  @acme$' "$dl/.github/CODEOWNERS" || miss "default low: the rules of the game lost their owner"
[ "$(dl_tier src/app.py)" = low ] || miss "default low: product code is $(dl_tier src/app.py), want low"
[ "$(dl_tier governance/autonomy.yaml)" = high ] || miss "default low: the policy is $(dl_tier governance/autonomy.yaml), want high"
out=$(dl_card | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
assert not [r for r in d['called'] if r['when'] == 'Product code merges'], d['called']
assert [m for m in d['machine'] if m['what'].startswith('product code merge once the checks')], d['machine']
" 2>&1) || miss "default low: the card still calls a person for product code, or does not say it merges: $out"

# 65b. the owner tightens: default medium is accepted without a proof, product code gets its owner
#      back, and the card names the line that calls the person and the switch to call them less
subst 's/^default: low$/default: medium/' "$dl_policy"
dl_gov || miss "default low: default medium is refused: $(cat "$TMP/dl-gov.err")"
grep -q '^\*  @acme$' "$dl/.github/CODEOWNERS" || miss "default low: default medium does not give product code an owner"
[ "$(dl_tier src/app.py)" = medium ] || miss "default low: with default medium, product code is $(dl_tier src/app.py)"
out=$(dl_card | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
r = [r for r in d['called'] if r['when'] == 'Product code merges']
assert len(r) == 1 and r[0]['why'] == 'default: medium' and r[0]['switch'] == 'default: low', r
assert 'no machine proof' not in json.dumps(d), d['called']
" 2>&1) || miss "default low: the card of a tightened policy: $out"
subst 's/^default: medium$/default: low/' "$dl_policy"

# 65c. proof.check names a stronger check: one of the setup's own is still refused, another one is
#      accepted and handed on as the proof
for dl_own in check autonomy; do
  subst "s/^  check: .*\$/  check: $dl_own/" "$dl_policy"
  if dl_gov; then miss "default low: the setup's own check $dl_own was accepted as the proof"; fi
done
subst 's/^  check: .*$/  check: evidence/' "$dl_policy"
dl_gov || miss "default low: a proof named evidence is refused: $(cat "$TMP/dl-gov.err")"
[ "$(cd "$dl" && python3 -B tools/autonomy.py --files src/app.py 2>/dev/null | json 'd["proof"]')" = evidence ] \
  || miss "default low: the proof is not handed on"
subst 's/^  check: .*$/  check: ""/' "$dl_policy"

# 65d. the upgrade says it: a repository whose policy came with default: medium and was left as it
#      was gets default: low and a note of its own; one that set the line itself is marked, no note.
#      0.0.1 stands for a release whose template said default: medium, 0.0.2 for this one.
dl_rel() { # <dir> <version> [medium]
  mkdir -p "$(dirname "$1")"; cp -R "$ROOT/plugins/repo-setup" "$1"
  find "$1" -name __pycache__ -prune -exec rm -rf {} +
  subst "s/\"version\": \"[^\"]*\"/\"version\": \"$2\"/" "$1/.claude-plugin/plugin.json"
  [ -z "${3:-}" ] || subst 's/^default: low$/default: medium/' "$1/presets/_core/team/governance/autonomy.yaml.tmpl"
}
dl_old="$TMP/dl-arch/repo-setup-v0.0.1"; dl_rel "$dl_old" 0.0.1 medium
dl_new="$TMP/dl-arch/repo-setup-v0.0.2"; dl_rel "$dl_new" 0.0.2
dl_up() { # <repo> [sed of the policy before the upgrade]: <repo>.json and <repo>.rc
  local r="$1" rc=0; rm -rf "$r"; mkdir -p "$r"; git -C "$r" init -q -b main
  python3 "$dl_old/scripts/apply.py" --target "$r" --preset python --level team --var project_name=U --var description=x --var owner=acme >/dev/null
  [ -z "${2:-}" ] || subst "$2" "$r/governance/autonomy.yaml"
  python3 "$dl_new/scripts/apply.py" --target "$r" --json --base-from "$TMP/dl-arch" > "$r.json" 2> "$r.err" || rc=$?
  echo "$rc" > "$r.rc"
}
dl_note() { python3 -c "
import json, sys
d = json.load(open(sys.argv[1]))
print(' | '.join(n for n in d.get('notes', []) if 'default' in n and 'autonomy.yaml' in n))" "$1.json" 2>/dev/null; }
dl_up "$TMP/dl-up"
grep -q '^default: low$' "$TMP/dl-up/governance/autonomy.yaml" || miss "default low: an untouched policy did not move to default: low on upgrade"
dl_n=$(dl_note "$TMP/dl-up")
case "$dl_n" in *"default is now low"*"default: medium"*) ;; *) miss "default low: the upgrade does not say the policy moved to low, and how to keep a person: '$dl_n' ($(head -c 300 "$TMP/dl-up.err"))" ;; esac
dl_up "$TMP/dl-up-edited" 's/^required_checks: \[\]$/required_checks: [browser]/'
grep -q '^default: low$' "$TMP/dl-up-edited/governance/autonomy.yaml" || miss "default low: a policy edited elsewhere did not move to default: low on upgrade"
[ -n "$(dl_note "$TMP/dl-up-edited")" ] || miss "default low: a policy merged on upgrade gets no note"
dl_up "$TMP/dl-up-own" 's/^default: medium$/default: high/'
grep -q '^default: high$' "$TMP/dl-up-own/governance/autonomy.yaml" && grep -q '^<<<<<<<' "$TMP/dl-up-own/governance/autonomy.yaml" \
  || miss "default low: the upgrade did not keep, between conflict markers, a default the repository set itself"
[ "$(cat "$TMP/dl-up-own.rc")" = 1 ] || miss "default low: a policy whose default the repository set is not marked ($(cat "$TMP/dl-up-own.rc"))"
[ -z "$(dl_note "$TMP/dl-up-own")" ] || miss "default low: a marked policy is told it is now low"

# 65e. the principle says it: rule 2 is the new one, and the row of the medium default is gone
out=$(python3 - "$ROOT/docs/setup-principles.md" <<'PY' 2>&1
import sys
page = open(sys.argv[1], encoding="utf-8").read()
flat = " ".join(page.split())
bad = []
if "Mặc định không có người kiểm" not in flat:
    bad.append("rule 2 is not the new one")
if "Người rời đi khi có bằng chứng máy thế chỗ, không rời trước" in flat:
    bad.append("the old rule 2 is still there")
if "Chưa có bằng chứng máy (hạng medium mặc định)" in flat:
    bad.append("the table of where a person appears still has the medium default")
print("\n".join(bad)); sys.exit(1 if bad else 0)
PY
) || miss "default low: docs/setup-principles.md: $out"

echo "ok  automation by default: default low (or misses reported above)"
