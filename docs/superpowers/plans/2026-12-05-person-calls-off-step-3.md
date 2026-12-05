# Mặc định không gọi người ở lớp hạng gộp, nhịp 3: kế hoạch thực hiện

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ở kho đã bật `rules.test_deletions_raise_to`, máy chỉ gọi người khi một tệp test bị xoá, một
tệp có ít ca test hơn trước, hay một lệnh tắt test không điều kiện được thêm vào. Sửa một dòng, hay thêm
một lệnh bỏ qua có điều kiện, không gọi ai.

**Architecture:**
- Một hàm thuần `weakens_tests(path, old, new)` trong `tools/autonomy.py` so nội dung một tệp test ở điểm
  rẽ nhánh với nội dung ở đầu nhánh: đếm ca test đang chạy và đếm lệnh tắt không điều kiện.
- `changed_files` thôi đọc bản vá từng dòng. Nó lấy hai nội dung, hỏi hàm trên, và dùng phép dò đổi tên
  của git (`-M`) để biết một tệp bị xoá có được một tệp test khác mang nội dung đi không.
- `classify` chỉ đọc một khoá `weakens_tests`. Mặc định của luật (`low`) không đổi: kho chưa bật luật
  không thấy gì khác.

**Tech Stack:** Python 3.11+ thư viện chuẩn; bash cho bài kiểm (`tests/run.sh` nạp tệp mới
`tests/narrow_test_rule.sh`, mục 70).

**Spec:** [docs/superpowers/specs/2026-12-04-person-calls-off-by-default-design.md](../specs/2026-12-04-person-calls-off-by-default-design.md),
mục 2.3, 5.2 (gạch đầu dòng «Bộ phát hiện»), hàng 17 của mục 7, nhịp 3 của mục 8, điều 6 của mục 10.

## Global Constraints

- Làm ở worktree `.claude/worktrees/person-calls-off-step-3`, nhánh `feat/person-calls-off-step-3`, rẽ
  từ `origin/main` tại `99922a1`. Commit kế hoạch này trước Task 1 (`docs: the plan for step 3 of person
  calls off`).
- Mã, mẫu, tên tệp, đầu ra của công cụ bằng tiếng Anh. Tài liệu trong `docs/` bằng tiếng Việt.
- Bộ phát hiện ở lại trong `tools/autonomy.py`: job CI chỉ chép tệp ấy, `repo_ontology.py` và chính sách
  từ nhánh gốc. Tệp dưới 800 dòng (đang 672), mỗi hàm dưới 50 dòng: phần test của `changed_files` tách
  ra hàm riêng.
- Phạm vi của luật không đổi: chỉ tệp khớp danh sách `low` và `TEST_PATH`. Mặc định
  `TEST_RAISE_TIER = "low"` không đổi. Chế độ `--files` không có nội dung để so nên không bao giờ nâng.
- Không thêm điểm dừng: không luật `ask`, không hook chặn, không deny theo mẫu lệnh Bash. Mục 43 của bộ
  kiểm phải xanh.
- Không sửa luật bớt check (`loosens_workflow`, `loosens_make`), `tools/sdlc_metrics.py`, các workflow.
  Không ghi vào `onehub-inventory`; đọc lịch sử git ở máy của nó thì được. Không chép tệp của kho ấy vào
  kho này: ca mẫu tự viết theo các dạng ở mục 2.3.
- Dòng chú thích ngay trên khoá `test_deletions_raise_to` trong `autonomy.yaml.tmpl`
  (`  # out of a test file, or adds a skip.`) giữ nguyên từng byte. `git merge-file` báo xung đột khi hai
  bên sửa hai dòng liền nhau, và kho đã bật luật thì đã sửa dòng khoá.
- Bài đỏ trước. `bash tests/run.sh` xanh trước mỗi commit. Thông điệp commit theo Conventional Commits,
  dòng cuối theo quy ước của phiên. Chạy `git commit` thành một lệnh riêng. Không đẩy, không mở pull
  request: chủ kho quyết.

## Điều bản thiết kế để người dựng chọn, và kế hoạch chốt

1. **Tệp nào đếm được ca.** Tệp `.py`, và tệp JavaScript hay TypeScript (`.js .jsx .ts .tsx`, có hay
   không có `m`, `c` đứng trước). Sáu preset của plugin chỉ có hai họ ngôn ngữ ấy. Tệp khác dưới
   `tests/` (shell, JSON, snapshot): luật chỉ thấy khi cả tệp bị xoá.
2. **Ca test đang chạy.** Một dòng mở đầu bằng khai báo, đếm theo dòng:
   - JS/TS: `it`, `test`, `describe`, nối thêm được `.describe .each .for .concurrent .sequential
     .serial .parallel .skipIf .runIf`, rồi `(` hay dấu `` ` ``. Chuỗi có `.skip`, `.only`, `.todo`,
     `.fixme` không phải ca đang chạy; `xit(` cũng không.
   - Python: `def test…(` hay `async def test…(`.

   Hệ quả: đổi `it("x"` thành `it.skip("x"`, `it.todo("x")` hay `// it("x"` làm số ca giảm.
3. **Lệnh tắt không điều kiện**, đếm trên cả tệp (khoảng trắng sau `(` được xuống dòng):
   - JS/TS: `.skip(`, `.only(`, `.fixme(` trên `it`/`test`/`describe` mà đối số đầu là chuỗi hay không
     có đối số; và `xit(`, `xdescribe(`, `xtest(` không đứng sau dấu chấm.
   - Python: `pytest.mark.skip`, `pytest.mark.xfail`, `unittest.skip`, `collect_ignore…`.

   Không tính: `test.skip(<biểu thức>, "lý do")`, `.skipIf(`, `.runIf(`, `pytest.mark.skipif`,
   `unittest.skipIf`, và lời gọi `pytest.skip(…)` trong thân hàm.
4. **So số lượng, không so dòng.** Nâng hạng khi số ca đang chạy giảm, hay số lệnh tắt tăng. Đổi tên
   một ca đã bị tắt không nâng.
5. **Tệp bị xoá.** Không tính là xoá khi `git diff -M` ghép nó với một tệp thêm vào khớp `TEST_PATH`.
   Tệp đích khi ấy được so với nội dung của tệp nguồn ở điểm rẽ nhánh, nên chuyển thư mục rồi bỏ bớt ca
   vẫn bị nâng.
6. **Chữ.** Lý do đổi từ «removes, rewrites or disables test code» thành «removes or disables a test»,
   ở cổng, ở thẻ và ở kỹ năng.

Không làm ở nhịp này: thêm ngôn ngữ khác; cộng trừ số ca qua nhiều tệp; một dòng báo riêng của lượt nâng
bản (kho đã bật luật đọc điều này ở `CHANGELOG.md`, và pull request nâng bản đổi `tools/autonomy.py` nên
đã là `high`).

## Review Focus

Năm loại đầu vào bản thiết kế không nêu mà người dùng dễ gặp. Mỗi dòng có ca kiểm ở task ghi trong
ngoặc.

1. Vài ca chuyển từ tệp này sang một tệp test khác đang có: tệp bị lấy bớt được nâng hạng. Đây là báo
   nhầm đã biết, ghi vào trang nguyên tắc (Task 2, Task 4).
2. Tệp test có dấu cách và chữ có dấu trong đường dẫn được chuyển thư mục: không nâng (Task 2).
3. Tệp test chứa byte không phải UTF-8 bị sửa: công cụ không sập, hạng là `low` (Task 2).
4. Tệp test bị chuyển ra ngoài đường dẫn test (sang `docs/`): tính là xoá, nâng hạng (Task 2).
5. Tệp luật không đọc được ca (`tests/run.sh`, một snapshot) mất dòng: không nâng; bị xoá: nâng
   (Task 1, Task 2).

---

### Task 1: Hàm thuần `weakens_tests`

**Files:**
- Create: `tests/narrow_test_rule.sh`
- Modify: `tests/run.sh` (nạp tệp mới sau `tests/person_calls_off.sh`, cùng kiểu ba dòng)
- Modify: `plugins/repo-setup/presets/_core/team/tools/autonomy.py:57-62`

**Interfaces:**
- Produces: `weakens_tests(path: str, old: str, new: str) -> bool`. `True` khi `new` có ít ca đang chạy
  hơn `old`, hay nhiều lệnh tắt không điều kiện hơn. `False` với tệp không phải `.py` hay JS/TS.
- Produces: bốn mẫu ở cấp tệp, thay `TEST_DISABLED`:

```python
JS_CASE = re.compile(
    r"(?m)^[ \t]*(?:it|test|describe)"
    r"(?:\.(?:describe|each|for|concurrent|sequential|serial|parallel|skipIf|runIf))*[ \t]*[(`]"
)
PY_CASE = re.compile(r"(?m)^[ \t]*(?:async[ \t]+)?def[ \t]+test\w*[ \t]*\(")
JS_OFF = re.compile(
    r"\b(?:it|test|describe)(?:\.\w+)*\.(?:skip|only|fixme)\s*\(\s*[\"'`)]"
    r"|(?<![.\w])x(?:it|describe|test)\s*\("
)
PY_OFF = re.compile(r"\bpytest\.mark\.(?:skip|xfail)\b|\bunittest\.skip\b|\bcollect_ignore")
```

- [ ] **Step 1: Viết bài đỏ, mục 70a**

Đầu tệp `tests/narrow_test_rule.sh`: chú thích mục 70 theo kiểu của `tests/person_calls_off.sh`, rồi dựng
một kho bậc `team` ở `nt="$TMP/narrow-test-rule"` bằng `apply.py --preset python --level team` và commit
`init` trên `main`. Bài 70a:

```bash
out=$(python3 - "$nt/tools" <<'PY' 2>&1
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
) || miss "narrow test rule: weakens_tests is wrong for: $out"
```

- [ ] **Step 2: Chạy, thấy đỏ**

Run: `bash tests/run.sh 2>&1 | tail -5`
Expected: `FAIL: narrow test rule: weakens_tests is wrong for:` kèm `AttributeError: … 'weakens_tests'`.

- [ ] **Step 3: Viết `weakens_tests` và bốn mẫu trong `tools/autonomy.py`**

Bốn mẫu như ở Interfaces, đặt ở chỗ `TEST_DISABLED` đang đứng; `TEST_DISABLED` chưa xoá ở task này
(`changed_files` còn dùng). Hàm đặt ngay trước `matches`. Chọn cặp mẫu theo đuôi tệp
(`\.py$`, `\.[cm]?[jt]sx?$`); đuôi khác trả `False`.

- [ ] **Step 4: Chạy, thấy xanh**

Run: `bash tests/run.sh 2>&1 | tail -3`
Expected: `All tests passed.`

- [ ] **Step 5: Commit**

```bash
git add tests/narrow_test_rule.sh tests/run.sh plugins/repo-setup/presets/_core/team/tools/autonomy.py
```
```bash
git commit -m "feat: weakens_tests counts live test cases and unconditional switches-off"
```

### Task 2: Nối vào `changed_files` và `classify`

**Files:**
- Modify: `plugins/repo-setup/presets/_core/team/tools/autonomy.py` (`changed_files`, `classify`, xoá
  `TEST_DISABLED`)
- Modify: `tests/narrow_test_rule.sh` (mục 70b)
- Modify: `tests/run.sh:385-387` (mục 17, ca c3)
- Modify: `tests/person_calls_off.sh:16-41` (69a, 69b) và `:229-237` (69f)

**Interfaces:**
- Consumes: `weakens_tests(path, old, new)` của Task 1.
- Produces: mỗi tệp khớp `TEST_PATH` trong kết quả của `changed_files` mang `weakens_tests: bool`. Khoá
  `disables_tests` không còn. `classify` nâng hạng khi và chỉ khi tệp thuộc `low`, khớp `TEST_PATH` và
  `weakens_tests` đúng.
- Produces: `_moved_tests(git, span) -> dict[str, str]`: đường dẫn mới sang đường dẫn cũ, lấy từ
  `git diff -M -z --name-status --diff-filter=R <span>`, chỉ giữ cặp mà đường dẫn mới khớp `TEST_PATH`.

- [ ] **Step 1: Viết bài đỏ, mục 70b**

Trong `tests/narrow_test_rule.sh`, trên kho `$nt`: hai chính sách `nt_on` (`medium`) và `nt_high`
(`high`) tạo bằng `sed` từ `$nt/governance/autonomy.yaml`. Một hàm `nt_tier <policy or "">` chạy
`tools/autonomy.py --base main --head HEAD`. Tệp gốc commit trên `main`: `tests/a.test.ts` (sáu ca, đủ dài để
git còn ghép cặp sau khi bỏ một ca; có sẵn một dòng `describe.skip("old", f)`), `tests/b.test.ts` (một ca), `tests/test_a.py` (hai ca),
`tests/snap.txt` (ba dòng), `tests/thử nghiệm/test_x.py` (hai ca), `tests/bytes.test.ts` (một ca và byte
`\xff\xfe`). Mỗi ca dưới đây là một nhánh từ `main`:

| Thay đổi | Mặc định | `nt_on` |
| --- | --- | --- |
| Sửa một assertion trong `tests/test_a.py` | `low` | `low` |
| Xoá `tests/test_a.py` | `low` | `medium`; `nt_high` ra `high` |
| Chuyển `tests/a.test.ts` sang `tests/unit/a.test.ts`, không sửa | `low` | `low` |
| Chuyển như trên và bỏ một ca | `low` | `medium` |
| Chuyển `tests/thử nghiệm/test_x.py` sang `tests/kiểm thử/test_x.py` | `low` | `low` |
| Chuyển `tests/test_a.py` sang `docs/old.txt` | `low` | `medium` |
| Chuyển một ca từ `tests/a.test.ts` sang `tests/b.test.ts` | `low` | `medium` |
| Thêm dòng bỏ qua có điều kiện của Playwright vào `tests/a.test.ts` | `low` | `low` |
| Thêm một ca vào `tests/bytes.test.ts` | `low` | `low` |
| Bỏ một dòng của `tests/snap.txt` | `low` | `low` |
| Xoá `tests/snap.txt` | `low` | `medium` |

Ở ca «chuyển và bỏ một ca», đọc thêm `files` của kết quả: mục của `tests/a.test.ts` (trạng thái `D`) có
`weakens_tests` sai, mục của `tests/unit/a.test.ts` có `weakens_tests` đúng. Hai khẳng định ấy cho biết
hạng `medium` đến từ số ca giảm ở tệp đích, không từ việc tệp nguồn bị coi là xoá.

Thêm một ca cho `--files`: `tools/autonomy.py --policy "$nt_on" --files tests/test_a.py` ra `low`.

- [ ] **Step 2: Sửa ba bài cũ cho đúng luật mới (vẫn là bài đỏ)**

- `tests/run.sh`, ca c3: đổi tên thành «test moved with a line removed, no case lost»; với
  `$test_rule_on` mong `low`. Ca c4, c5, c6 giữ `medium`.
- 69a `pc_change`: tệp gốc có hai ca, thay đổi bỏ một ca; tên và thông báo đổi thành «a removed test
  case». Ba khẳng định giữ nguyên hạng mong đợi (`low`, `medium`, `low`).
- 69b `pc_feature`: với `$TMP/pc-on.yaml` mong `low`, thông báo «with the test rule on, a feature change
  that rewrites a test line calls a person».
- 69f: lần gộp `tests` bỏ một ca (`def test_b`) thay cho bỏ một dòng assert; tệp gốc thêm `def test_b`.

- [ ] **Step 3: Chạy, thấy đỏ**

Run: `bash tests/run.sh 2>&1 | grep -c '^FAIL'`
Expected: lớn hơn 0; các dòng `FAIL` nằm ở mục 17 (c3), 69b và 70b.

- [ ] **Step 4: Sửa `changed_files` và `classify`**

- `_moved_tests` như ở Interfaces.
- Với tệp khớp `TEST_PATH`: trạng thái `D` thì `weakens_tests = đường dẫn không phải nguồn của cặp nào`.
  Trạng thái khác: `old` là nội dung ở điểm rẽ nhánh của tệp nguồn (nếu có cặp) hay của chính nó (nếu
  không phải tệp mới), tệp mới không có cặp thì `old = ""`; `new` là nội dung ở đầu nhánh.
- `classify`: bỏ biến `weakened`, đọc `f.get("weakens_tests")`.
- Xoá `TEST_DISABLED` và đoạn đọc bản vá `-U0`.

- [ ] **Step 5: Chạy, thấy xanh; chạy ruff**

Run: `bash tests/run.sh 2>&1 | tail -3`
Expected: `All tests passed.`
Run: `uvx ruff check plugins/repo-setup/presets/_core/team/tools/autonomy.py`
Expected: không có lỗi mới so với `origin/main`.

- [ ] **Step 6: Commit**

```bash
git add -A tests plugins/repo-setup/presets/_core/team/tools/autonomy.py
```
```bash
git commit -m "feat: the test rule raises a removed file, fewer cases or an unconditional skip"
```

### Task 3: Chữ ở cổng, thẻ, mẫu chính sách, kỹ năng và lượt nâng

**Files:**
- Modify: `plugins/repo-setup/presets/_core/team/tools/autonomy.py:49,464` (`REASON_TESTS`, `card_row`)
- Modify: `plugins/repo-setup/presets/_core/starter/tools/autonomy_card.py:337`
- Modify: `plugins/repo-setup/presets/_core/team/governance/autonomy.yaml.tmpl:99-100`
- Modify: `plugins/repo-setup/presets/_core/team/dot.claude/skills/autonomy-change/SKILL.md:27,37-38`
- Modify: `plugins/repo-setup/scripts/policy_notes.py:41-43`
- Modify: `tests/narrow_test_rule.sh` (70c, 70d), `tests/person_calls_off.sh:90,237`

**Interfaces:**
- Consumes: `REASON_TESTS`, mà `card_row` và `tools/autonomy_card.py` cùng đọc.
- Produces: `REASON_TESTS = "removes or disables a test"`; hàng thẻ `when = "A change removes or disables
  a test"`; dòng của thẻ khi luật tắt: `a change that removes or disables a test <tail>`.

- [ ] **Step 1: Viết bài đỏ, mục 70c (chữ)**

- `REASON_TESTS` đúng chuỗi trên; lý do của ca «xoá `tests/test_a.py`» dưới `nt_on` là chuỗi ấy, và
  `card.when` là `A change removes or disables a test`.
- Không tệp nào dưới `plugins/repo-setup/` còn chuỗi `rewrites or disables`.
- Mẫu chính sách: có `counts test cases, not lines`, có `Python` và `TypeScript`, và dòng ngay trên
  `  test_deletions_raise_to: low` vẫn là `  # out of a test file, or adds a skip.`.
- Kỹ năng `autonomy-change`: hàng của bảng là `a removed or disabled test waits for a person`; không còn
  `a changed test waits for a person`.
- Sửa `tests/person_calls_off.sh:90` và `:237` sang chuỗi mới.

- [ ] **Step 2: Viết bài đỏ, mục 70d (nâng bản)**

Dùng `pc_rel` và kiểu của `pc_up` ở 69e. Bản cũ `0.0.3` là bản sao của cây hiện tại với ba dòng chú
thích của mẫu trả về chữ cũ (thay bằng Python, khẳng định thay đúng một lần); bản mới `0.0.4` là cây
hiện tại. Dựng kho từ bản cũ, đổi `test_deletions_raise_to: low` thành `medium`, nâng lên bản mới. Mong:
mã thoát 0, `marked` rỗng, không có `<<<<<<<` trong `governance/autonomy.yaml`, khoá vẫn `medium`, và
tệp có `counts test cases, not lines`.

- [ ] **Step 3: Chạy, thấy đỏ**

Run: `bash tests/run.sh 2>&1 | grep '^FAIL' | head`
Expected: các dòng `FAIL: narrow test rule:` của 70c và 70d, và hai dòng của mục 69.

- [ ] **Step 4: Sửa chữ**

- `REASON_TESTS`, `card_row`, `autonomy_card.py` như ở Interfaces.
- Mẫu chính sách, dòng 99 và 101 giữ nguyên, dòng 100 thay bằng:

```yaml
  # set this to medium. The rule then counts test cases, not lines: a rewritten line calls no one,
  # and neither does a skip that has a condition. It reads the test cases of Python and
  # JavaScript or TypeScript files; of any other file it sees only that the file is gone. It
  # raises a change that removes a test file and moves it nowhere, or takes a test case
```

- Kỹ năng: hàng bảng `a removed or disabled test waits for a person` (giữ độ rộng cột); gạch đầu dòng
  cuối mục 1: «A changed test merges like any other change; to have a removed or disabled test wait for
  a person, set `rules.test_deletions_raise_to: medium`.»
- `policy_notes.py`: câu của `_test_rule_note` nói «a change that removes or disables a test merges once
  the required checks pass, with no person»; phần còn lại của câu giữ nguyên.

- [ ] **Step 5: Chạy, thấy xanh**

Run: `bash tests/run.sh 2>&1 | tail -3`
Expected: `All tests passed.`

- [ ] **Step 6: Commit**

```bash
git add -A tests plugins/repo-setup
```
```bash
git commit -m "feat: the gate, the card, the policy and the skill say what the test rule reads"
```

### Task 4: Số đo, trang nguyên tắc, bản thiết kế và changelog

**Files:**
- Modify: `docs/setup-principles.md:153-156`
- Modify: `docs/superpowers/specs/2026-12-04-person-calls-off-by-default-design.md` (dòng trạng thái,
  nhịp 3 của mục 8, điều 6 của mục 10)
- Modify: `CHANGELOG.md` (mục mới ngay dưới `## Unreleased`)
- Modify: `tests/narrow_test_rule.sh` (70e)

**Interfaces:**
- Consumes: `tests/replay_tiers.py --repo --policy --since --until --tools` của nhịp 1.

- [ ] **Step 1: Đo lại trên lịch sử của `onehub-inventory`, chỉ đọc**

Cùng khoảng ngày và cách chạy như mục 2.1 của bản thiết kế, trên bản sao ở máy
(`~/dev/onehub-inventory`), không `fetch`. Ba lượt; chính sách là `governance/autonomy.yaml` của một kho bậc
`team` vừa dựng trong thư mục nháp, và bản có luật bật tạo từ nó bằng `sed`:

| Lượt | Chính sách | `--tools` | Mong |
| --- | --- | --- | --- |
| A | mẫu của nhánh (luật tắt) | nhánh này | 27 cần người trên 150, như sau nhịp 1 |
| B | luật bật `medium` | `origin/main` | con số của bộ phát hiện cũ |
| C | luật bật `medium` | nhánh này | con số của bộ phát hiện hẹp |

Với mỗi lần gộp lượt C còn nâng vì luật test, đọc `git diff` của nó và ghi nó thuộc dạng nào (xoá tệp,
giảm ca, lệnh tắt). Nếu số lần gộp không phải 150, ghi con số thật và lý do.

- [ ] **Step 2: Viết bài đỏ, mục 70e (tài liệu)**

- `docs/setup-principles.md`: gạch đầu dòng «Một test bị nới…» không còn «đọc dòng, không đọc nghĩa»; có
  `đếm ca test`, có `Python` và `TypeScript`.
- `CHANGELOG.md`: dưới `## Unreleased` có một mục `### ` chứa `test_deletions_raise_to` và `fewer test
  cases`, và mục ấy có «What breaks on upgrade».
- Bản thiết kế: dòng trạng thái có «Nhịp 3 đã dựng»; mục 8 có «Số đo sau nhịp 3».

- [ ] **Step 3: Chạy, thấy đỏ**

Run: `bash tests/run.sh 2>&1 | grep '^FAIL' | head`
Expected: ba dòng `FAIL: narrow test rule:` của 70e.

- [ ] **Step 4: Viết tài liệu**

- Trang nguyên tắc, cùng gạch đầu dòng: luật khi bật đếm ca test đang chạy và lệnh tắt không điều kiện
  trong tệp Python, JavaScript và TypeScript; ở tệp khác chỉ thấy tệp bị xoá. Ba chỗ hở, mỗi chỗ một vế:
  một assertion bị làm rỗng không được thấy; ca chuyển sang một tệp đang có bị báo ở tệp nó rời đi; một
  tệp bị xoá mà git ghép với một tệp mới giống nó quá nửa thì không tính là xoá.
- Bản thiết kế: dòng trạng thái; kết quả nhịp 3 ở mục 8 kèm ba con số của Step 1 và các dạng còn nâng;
  điều 6 của mục 10 ghi «Đã dựng».
- `CHANGELOG.md`, các dòng mới ngay dưới `## Unreleased`, không sửa mục của pull request khác. Tiêu đề:
  «With the test rule on, a person is called for a removed test, not for a rewritten line». «What breaks
  on upgrade»:
  - kho đã bật luật: sửa một dòng test, thêm lệnh bỏ qua có điều kiện, `pytest.skip()` trong thân hàm,
    `.todo` mới không còn gọi người; không có công tắc trả về cách đọc cũ;
  - tệp dưới `tests/` không phải Python hay JS/TS: chỉ còn việc xoá tệp gọi người;
  - chuỗi lý do trong đầu ra JSON của cổng và trên thẻ đổi;
  - chú thích trên khoá trong `governance/autonomy.yaml` đổi; kho đã sửa dòng khoá không bị đánh dấu
    xung đột.

- [ ] **Step 5: Chạy, thấy xanh**

Run: `bash tests/run.sh 2>&1 | tail -3`
Expected: `All tests passed.`

- [ ] **Step 6: Commit**

```bash
git add -A docs CHANGELOG.md tests
```
```bash
git commit -m "docs: step 3 of person calls off: the measure, the principles and the changelog"
```

## Sau task cuối

- `bash tests/e2e.sh` (cần mạng): `E2E passed`.
- Một lượt rà cả nhánh bằng một người rà mới, theo `superpowers:executing-plans`.
- Không đẩy, không mở pull request cho tới khi chủ kho nói.
