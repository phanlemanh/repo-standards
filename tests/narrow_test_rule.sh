# 70. With the test rule on, the gate reads test cases, not lines
#     (docs/superpowers/specs/2026-12-04-person-calls-off-by-default-design.md, section 5.2, step 3):
#     a removed test file that moved nowhere, fewer test cases, or an unconditional skip raises the
#     tier; a rewritten line and a skip with a condition do not.
#     Sourced by tests/run.sh; uses its ROOT, S, TMP, json, subst and miss.

nt="$TMP/narrow-test-rule"; rm -rf "$nt"; mkdir -p "$nt"; git -C "$nt" init -q -b main
python3 "$S/apply.py" --target "$nt" --preset python --level team --var project_name=A --var description=x --var owner=acme >/dev/null
git -C "$nt" add -A && git -C "$nt" -c user.name=t -c user.email=t@t commit -qm init

# 70a. weakens_tests compares a test file with itself: fewer live cases or more unconditional
#      switches-off weaken it; a rewritten line, a skip with a condition and other files do not
cat > "$TMP/nt-cases.py" <<'PY'
import sys
sys.path.insert(0, sys.argv[1])
import autonomy
JS, PY = "tests/a.test.ts", "tests/test_a.py"
TWO = 'describe("a", () => {\n  it("one", () => { expect(1).toBe(1); });\n  it("two", () => {});\n});\n'
PLAY = 'test.skip(test.info().project.name !== "360", "the phone width of the record");\n'
WRAP = 'test.skip(\n  test.info().project.name !== "360",\n  "the phone width of the record",\n);\n'
PY2 = "def test_a():\n    assert 1\n\ndef test_b():\n    assert 2\n"
CASES = [
    ("js: an assertion rewritten", JS, TWO, TWO.replace("toBe(1)", "toBe(2)"), False),
    ("js: a case removed", JS, TWO, TWO.replace('  it("two", () => {});\n', ""), True),
    ("js: it turned into it.skip", JS, TWO, TWO.replace('it("two"', 'it.skip("two"'), True),
    ("js: it turned into it.todo", JS, TWO, TWO.replace('it("two", () => {})', 'it.todo("two")'), True),
    ("js: a case commented out", JS, TWO, TWO.replace('  it("two"', '  // it("two"'), True),
    ("js: it turned into it.skipIf", JS, TWO, TWO.replace('it("two"', 'it.skipIf(isCI)("two"'), False),
    ("js: describe.skip added", JS, TWO, TWO + 'describe.skip("off", () => {});\n', True),
    ("js: test.only added", JS, TWO, TWO + 'test.only("x", () => {});\n', True),
    ("js: xit added", JS, TWO, TWO + 'xit("x", () => {});\n', True),
    ("js: test.fixme added", JS, TWO, TWO + 'test.fixme("x", () => {});\n', True),
    ("js: test.skip() with no argument added", JS, TWO, TWO + "test.skip();\n", True),
    ("js: a skip with a condition added", JS, TWO, TWO + PLAY, False),
    ("js: a wrapped skip with a condition added", JS, TWO, TWO + WRAP, False),
    ("js: a skip with a condition removed", JS, TWO + PLAY, TWO, False),
    ("js: a skipped case renamed", JS, 'it.skip("a", f);\n', 'it.skip("b", f);\n', False),
    ("js: it.each kept", JS, 'it.each([1, 2])("n %s", f);\n', 'it.each([1, 2, 3])("n %s", f);\n', False),
    ("js: test.describe removed", "e2e/a.spec.ts", 'test.describe("a", f);\ntest("b", f);\n', 'test("b", f);\n', True),
    ("js: a new file born with a skipped case", JS, "", 'it.skip("x", f);\n', True),
    ("js: model.xit( is not xit(", JS, TWO, TWO + "model.xit(1);\n", False),
    ("py: an assertion rewritten", PY, PY2, PY2.replace("assert 2", "assert 3"), False),
    ("py: a case removed", PY, PY2, PY2.replace("\ndef test_b():\n    assert 2\n", ""), True),
    ("py: pytest.mark.skip added", PY, PY2, PY2.replace("def test_b", "@pytest.mark.skip\ndef test_b"), True),
    ("py: pytest.mark.skipif added", PY, PY2, PY2.replace("def test_b", '@pytest.mark.skipif(WIN, reason="x")\ndef test_b'), False),
    ("py: pytest.mark.xfail added", PY, PY2, PY2.replace("def test_b", "@pytest.mark.xfail\ndef test_b"), True),
    ("py: unittest.skip added", PY, PY2, PY2.replace("def test_b", '@unittest.skip("x")\ndef test_b'), True),
    ("py: unittest.skipIf added", PY, PY2, PY2.replace("def test_b", '@unittest.skipIf(WIN, "x")\ndef test_b'), False),
    ("py: pytest.skip() in a body added", PY, PY2, PY2 + '\ndef test_c():\n    if not DB:\n        pytest.skip("no db")\n', False),
    ("py: collect_ignore_glob in a new conftest", "tests/conftest.py", "", 'collect_ignore_glob = ["*"]\n', True),
    ("other: a line removed from a shell test", "tests/run.sh", "a\nb\n", "a\n", False),
    ("py: collect_ignore extended", "tests/conftest.py", 'collect_ignore = ["a.py"]\n', 'collect_ignore = ["a.py", "test_b.py"]\n', True),
    ("py: collect_ignore narrowed", "tests/conftest.py", 'collect_ignore = ["a.py", "b.py"]\n', 'collect_ignore = ["a.py"]\n', False),
    ("py: an empty collect_ignore in a new conftest", "tests/conftest.py", "", "collect_ignore = []\n", False),
    ("py: a conditional collect_ignore.append", "tests/conftest.py", "", 'import sys\ncollect_ignore = []\nif sys.version_info < (3, 12):\n    collect_ignore.append("test_new.py")\n', False),
    ("py: @mark.skip after from pytest import mark", PY, PY2, PY2.replace("def test_b", "@mark.skip\ndef test_b"), True),
    ("py: @skip after from unittest import skip", PY, PY2, PY2.replace("def test_b", '@skip("x")\ndef test_b'), True),
    ("py: @skipIf after from unittest import skipIf", PY, PY2, PY2.replace("def test_b", '@skipIf(WIN, "x")\ndef test_b'), False),
    ("py: a module-level pytest.skip", PY, PY2, 'import pytest\npytest.skip("x", allow_module_level=True)\n' + PY2, True),
    ("js: test.skip(true) under an if added", JS, TWO, TWO + 'if (verdict && !verdict.run) test.skip(true, verdict.skip);\n', False),
    ("other: a doc that names describe.skip(", "tests/README.md", "", 'describe.skip("x"\n', False),
]
bad = [name for name, path, old, new, want in CASES if autonomy.weakens_tests(path, old, new) is not want]
print("; ".join(bad))
sys.exit(1 if bad else 0)
PY
out=$(python3 "$TMP/nt-cases.py" "$nt/tools" 2>&1) || miss "narrow test rule: weakens_tests is wrong for: $out"

# 70b. on git history: the gate reads each test file against itself where the branch started, and a
#      file git sees moved to another test path is read against the path it left
nt_on="$TMP/nt-on.yaml"; nt_high="$TMP/nt-high.yaml"
sed 's/^  test_deletions_raise_to: low$/  test_deletions_raise_to: medium/' "$nt/governance/autonomy.yaml" > "$nt_on"
sed 's/^  test_deletions_raise_to: low$/  test_deletions_raise_to: high/' "$nt/governance/autonomy.yaml" > "$nt_high"
grep -q '^  test_deletions_raise_to: medium$' "$nt_on" && grep -q '^  test_deletions_raise_to: high$' "$nt_high" \
  || miss "narrow test rule: the policies with the test rule on were not written"
python3 - "$nt" <<'PY'
import pathlib, sys
root = pathlib.Path(sys.argv[1])
cases = [
    ("counts the items that arrived today", 'count("in")).toBe(3)'),
    ("counts the items that left today", 'count("out")).toBe(1)'),
    ("keeps the count of yesterday", 'count("yesterday")).toBe(7)'),
    ("rounds nothing", "count(0.5)).toBe(0.5)"),
    ("refuses a negative count", "() => count(-1)).toThrow()"),
    ("names the warehouse", 'name()).toBe("Kho 1")'),
]
body = "".join(f'  it("{n}", () => {{ expect({e}; }});\n' for n, e in cases)
files = {
    "tests/a.test.ts": f'describe("the stock of one warehouse", () => {{\n{body}}});\ndescribe.skip("old", f);\n',
    "tests/b.test.ts": 'it("lists one warehouse", () => { expect(list()).toHaveLength(1); });\n',
    "tests/test_a.py": "def test_a():\n    assert 1\n\n\ndef test_b():\n    assert 2\n",
    "tests/snap.txt": "one\ntwo\nthree\n",
    "tests/thử nghiệm/test_x.py": "def test_x():\n    assert 1\n\n\ndef test_y():\n    assert 2\n",
}
for name, text in files.items():
    (root / name).parent.mkdir(parents=True, exist_ok=True)
    (root / name).write_text(text, encoding="utf-8")
(root / "tests/bytes.test.ts").write_bytes(b'it("reads bytes", () => {});\n// \xff\xfe\n')
PY
nt_git() { git -C "$nt" -c user.name=t -c user.email=t@t "$@"; }
nt_git add -A && nt_git commit -qm fixtures
nt_case() { # <branch> <shell run in the repository>
  nt_git checkout -q -B "$1" main && ( cd "$nt" && eval "$2" ) && nt_git add -A && nt_git commit -qm "$1"
}
nt_tier() { ( cd "$nt" && python3 -B tools/autonomy.py ${1:+--policy "$1"} --base main --head HEAD 2>/dev/null | json 'd["tier"]' ); }
nt_expect() { # <what changed> <tier by default> <tier with the rule on>
  local off on
  off=$(nt_tier ""); on=$(nt_tier "$nt_on")
  [ "$off" = "$2" ] || miss "narrow test rule: $1: by default got '$off', want $2"
  [ "$on" = "$3" ] || miss "narrow test rule: $1: with the rule on got '$on', want $3"
}
nt_case nt-assert "subst 's/assert 2/assert 3/' tests/test_a.py"
nt_expect "an assertion rewritten" low low
nt_case nt-delete "rm tests/test_a.py"
nt_expect "a test file deleted" low medium
[ "$(nt_tier "$nt_high")" = high ] || miss "narrow test rule: a deleted test file is not high under a policy that says high"
nt_case nt-move "mkdir -p tests/unit && mv tests/a.test.ts tests/unit/a.test.ts"
nt_expect "a test file moved" low low
nt_case nt-move-drop "mkdir -p tests/unit && mv tests/a.test.ts tests/unit/a.test.ts && subst '/rounds nothing/d' tests/unit/a.test.ts"
nt_expect "a test file moved and a case dropped" low medium
out=$( cd "$nt" && python3 -B tools/autonomy.py --policy "$nt_on" --base main --head HEAD 2>&1 | python3 -c "
import json, sys
f = {e['path']: e for e in json.load(sys.stdin)['files']}
assert f['tests/a.test.ts']['status'] == 'D' and f['tests/a.test.ts']['weakens_tests'] is False, f
assert f['tests/unit/a.test.ts']['weakens_tests'] is True, f
" 2>&1) || miss "narrow test rule: a moved file is not read against the path it left: $out"
nt_case nt-move-names "mkdir -p 'tests/kiểm thử' && mv 'tests/thử nghiệm/test_x.py' 'tests/kiểm thử/test_x.py'"
nt_expect "a test file with spaces and marks in its path moved" low low
nt_case nt-move-out "mkdir -p docs && mv tests/test_a.py docs/old.txt"
nt_expect "a test file moved out of the tests" low medium
nt_case nt-case-moved "subst '/names the warehouse/d' tests/a.test.ts && printf '%s\n' 'it(\"names the warehouse\", () => { expect(name()).toBe(\"Kho 1\"); });' >> tests/b.test.ts"
nt_expect "a case moved to another test file" low medium
nt_case nt-conditional "printf '%s\n' 'test.skip(test.info().project.name !== \"360\", \"the phone width of the record\");' >> tests/a.test.ts"
nt_expect "a skip with a condition added" low low
nt_case nt-bytes "printf '%s\n' 'it(\"reads more bytes\", () => {});' >> tests/bytes.test.ts"
nt_expect "a case added to a file that is not UTF-8" low low
nt_case nt-snap-line "subst '/two/d' tests/snap.txt"
nt_expect "a line removed from a file with no test cases" low low
nt_case nt-snap-gone "rm tests/snap.txt"
nt_expect "a file with no test cases deleted" low medium
nt_case nt-bak "mv tests/test_a.py tests/test_a.py.bak"
nt_expect "a test file renamed to a name pytest does not collect" low medium
nt_case nt-unnamed "mv tests/b.test.ts tests/b.ts"
nt_expect "a test file renamed to a name the runner does not collect" low medium
# a submodule (a gitlink) under tests/ is no file the gate can read: added or bumped, it is judged as before
nt_git checkout -q -B nt-sub-base main
# the commits of a submodule are in its own repository, not in this one
nt_git update-index --add --cacheinfo "160000,0123456789abcdef0123456789abcdef01234567,tests/vendored"
nt_git commit -qm "nt-sub-base"
nt_git checkout -q -B nt-sub nt-sub-base
nt_git update-index --cacheinfo "160000,89abcdef0123456789abcdef0123456789abcdef,tests/vendored"
nt_git commit -qm "nt-sub"
for nt_pol in "" "$nt_on"; do
  for nt_span in "main:nt-sub-base" "nt-sub-base:nt-sub"; do
    nt_b=${nt_span%%:*}; nt_h=${nt_span#*:}
    nt_out=$( cd "$nt" && python3 -B tools/autonomy.py ${nt_pol:+--policy "$nt_pol"} --base "$nt_b" --head "$nt_h" 2>&1 | json 'd["tier"]' 2>&1 ) || nt_out="crashed: $nt_out"
    [ "$nt_out" = low ] || miss "narrow test rule: a submodule under tests/ ($nt_b..$nt_h${nt_pol:+, rule on}): $nt_out"
  done
done
nt_git checkout -q main
[ "$( cd "$nt" && python3 -B tools/autonomy.py --policy "$nt_on" --files tests/test_a.py 2>/dev/null | json 'd["tier"]' )" = low ] \
  || miss "narrow test rule: --files raised a test file it cannot read"

# 70c. the gate, the card, the policy and the skill say what the rule reads: a removed or disabled
#      test, never "rewrites"; the comment line next to the key is the one of step 1, so an upgrade
#      of a policy that switched the rule on merges without markers (70d)
cat > "$TMP/nt-words.py" <<'PY'
import json, pathlib, subprocess, sys
nt, plugin = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
sys.path.insert(0, str(nt / "tools"))
import autonomy
bad = []
if autonomy.REASON_TESTS != "removes or disables a test":
    bad.append(f"REASON_TESTS is {autonomy.REASON_TESTS!r}")
run = subprocess.run(
    [sys.executable, "-B", "tools/autonomy.py", "--policy", sys.argv[3], "--base", "main", "--head", "nt-delete"],
    cwd=nt, capture_output=True, text=True, check=False,
)
out = json.loads(run.stdout)
reasons = {f["reason"] for f in out["files"] if f["tier"] != "low"}
if reasons != {"removes or disables a test"}:
    bad.append(f"the reason of a deleted test is {reasons}")
if (out.get("card") or {}).get("when") != "A change removes or disables a test":
    bad.append(f"the card row of a deleted test is {out.get('card')}")
old = [str(p) for p in plugin.rglob("*") if p.is_file() and p.suffix in {".py", ".md", ".tmpl", ".yaml", ".yml"}
       and "rewrites or disables" in p.read_text(encoding="utf-8", errors="replace")]
if old:
    bad.append(f"files still say 'rewrites or disables': {old}")
tmpl = (plugin / "presets/_core/team/governance/autonomy.yaml.tmpl").read_text(encoding="utf-8")
for words in ("counts test cases, not lines", "Python", "TypeScript"):
    if words not in tmpl:
        bad.append(f"the policy template does not say {words!r}")
lines = tmpl.splitlines()
key = lines.index("  test_deletions_raise_to: low")
if lines[key - 1] != "  # out of a test file, or adds a skip.":
    bad.append(f"the line above the key changed: {lines[key - 1]!r}")
skill = (plugin / "presets/_core/team/dot.claude/skills/autonomy-change/SKILL.md").read_text(encoding="utf-8")
if "| a removed or disabled test waits for a person" not in skill or "a changed test waits for a person" in skill:
    bad.append("the autonomy-change skill does not name a removed or disabled test")
print("; ".join(bad))
sys.exit(1 if bad else 0)
PY
out=$(python3 "$TMP/nt-words.py" "$nt" "$ROOT/plugins/repo-setup" "$nt_on" 2>&1) || miss "narrow test rule: the words: $out"

# 70d. a repository that switched the test rule on upgrades to this template with no conflict: the
#      template's comment changes two lines above the key, the repository's own line is the key.
#      0.0.3 stands for a release with the comment of step 1, 0.0.4 for this one.
nt_rel() { # <dir> <version> [old]
  pc_rel "$1" "$2"
  [ -z "${3:-}" ] || python3 - "$1/presets/_core/team/governance/autonomy.yaml.tmpl" <<'PY'
import pathlib, re, sys
p = pathlib.Path(sys.argv[1]); t = p.read_text(encoding="utf-8")
new = re.compile(r"  # set this to medium\. The rule then counts test cases.*?or takes a test case\n", re.S)
assert len(new.findall(t)) == 1, "the comment of step 3 is not in the template"
t = new.sub("  # set this to medium. The rule reads lines, not meaning: it raises every change that takes a line\n", t)
p.write_text(t, encoding="utf-8")
PY
}
nt_arch="$TMP/nt-arch"
nt_rel "$nt_arch/repo-setup-v0.0.3" 0.0.3 old || miss "narrow test rule: the stand-in for the old release was not written"
nt_rel "$nt_arch/repo-setup-v0.0.4" 0.0.4
nu="$TMP/nt-up"; rm -rf "$nu"; mkdir -p "$nu"; git -C "$nu" init -q -b main
python3 "$nt_arch/repo-setup-v0.0.3/scripts/apply.py" --target "$nu" --preset python --level team --var project_name=U --var description=x --var owner=acme >/dev/null
grep -q 'The rule reads lines, not meaning' "$nu/governance/autonomy.yaml" || miss "narrow test rule: the old release did not write the old comment"
subst 's/^  test_deletions_raise_to: low$/  test_deletions_raise_to: medium/' "$nu/governance/autonomy.yaml"
nu_rc=0; python3 "$nt_arch/repo-setup-v0.0.4/scripts/apply.py" --target "$nu" --json --base-from "$nt_arch" > "$nu.json" 2> "$nu.err" || nu_rc=$?
[ "$nu_rc" = 0 ] || miss "narrow test rule: the upgrade of a policy with the test rule on exited $nu_rc ($(head -c 300 "$nu.err"))"
[ "$(json 'd.get("marked")' < "$nu.json")" = "[]" ] || miss "narrow test rule: the upgrade marked $(json 'd.get("marked")' < "$nu.json")"
! grep -q '^<<<<<<<' "$nu/governance/autonomy.yaml" || miss "narrow test rule: the upgraded policy has conflict markers"
grep -q '^  test_deletions_raise_to: medium$' "$nu/governance/autonomy.yaml" || miss "narrow test rule: the upgrade lost the repository's test rule"
grep -q 'counts test cases, not lines' "$nu/governance/autonomy.yaml" || miss "narrow test rule: the upgrade did not bring the new comment"
echo "ok  narrow test rule: words and upgrade (or misses reported above)"

# 70e. the principles, the design and the changelog say what the rule reads once it is on
cat > "$TMP/nt-docs.py" <<'PY'
import pathlib, re, sys
root = pathlib.Path(sys.argv[1])
bad = []
principles = (root / "docs/setup-principles.md").read_text(encoding="utf-8")
item = re.search(r"(?ms)^- \*\*Một test bị nới không gọi ai lúc gộp\*\*.*?(?=^- \*\*)", principles)
text = " ".join(item.group(0).split()) if item else ""
if not text:
    bad.append("the principles lost the item on a loosened test")
for words in ("đếm ca test", "Python", "TypeScript"):
    if words not in text:
        bad.append(f"the principles item does not say {words!r}")
if "đọc dòng, không đọc nghĩa" in text:
    bad.append("the principles item still says the rule reads lines")
changelog = (root / "CHANGELOG.md").read_text(encoding="utf-8")
# from Unreleased down to 0.11.0: the entry stays found once its release is dated
since = changelog.split("\n## Unreleased\n", 1)[1].split("\n## 0.11.0 ", 1)[0]
entry = next((e for e in since.split("\n### ") if "fewer test cases" in e), "")
if "test_deletions_raise_to" not in entry or "What breaks on upgrade" not in entry:
    bad.append("CHANGELOG.md has no entry since 0.11.0 on fewer test cases with what breaks on upgrade")
design = (root / "docs/superpowers/specs/2026-12-04-person-calls-off-by-default-design.md").read_text(encoding="utf-8")
if "Nhịp 3 đã dựng" not in design or "Số đo sau nhịp 3" not in design:
    bad.append("the design does not record step 3 and its measure")
print("; ".join(bad))
sys.exit(1 if bad else 0)
PY
out=$(python3 "$TMP/nt-docs.py" "$ROOT" 2>&1) || miss "narrow test rule: the docs: $out"
echo "ok  narrow test rule: docs (or misses reported above)"
