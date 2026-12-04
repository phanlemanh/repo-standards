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

echo "ok  person calls off by default (or misses reported above)"
