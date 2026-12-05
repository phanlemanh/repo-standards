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
    ("other: a doc that names describe.skip(", "tests/README.md", "", 'describe.skip("x"\n', False),
]
bad = [name for name, path, old, new, want in CASES if autonomy.weakens_tests(path, old, new) is not want]
print("; ".join(bad))
sys.exit(1 if bad else 0)
PY
out=$(python3 "$TMP/nt-cases.py" "$nt/tools" 2>&1) || miss "narrow test rule: weakens_tests is wrong for: $out"
