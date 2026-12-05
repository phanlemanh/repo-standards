# Luật bớt check thôi báo phiên bản ghim và giới hạn giờ được nới: kế hoạch dựng

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `loosens_workflow` thôi coi việc đổi một giá trị ghim phiên bản, hay nới `timeout-minutes`, là bớt thứ CI chạy.

**Architecture:** Hai ngoại lệ trong `tools/autonomy.py` của mức team. Giá trị ghim được gỡ khỏi dòng trong `_workflow_parts`, như phiên bản sau `@` của một action đã được gỡ. Giới hạn giờ được xét theo từng job trong `loosens_workflow`: khi không bị siết thì các dòng `timeout-minutes:` ra khỏi phép so. Bài kiểm ở mục 68 (`tests/narrow_high.sh`): một bảng gọi thẳng hàm thuần, cộng hai ca chạy trên lịch sử git thật.

**Tech Stack:** Python 3 (thư viện chuẩn), bash 3.2 cho bài kiểm.

**Spec:** `docs/superpowers/specs/2026-12-05-ci-rule-pins-and-time-limits-design.md` (chủ kho duyệt ngày 2026-12-05).

## Global Constraints

- Mặc định `rules.ci_guard_removals_raise_to` vẫn là `high`. Không đổi `loosens_make`, câu lời gộp trong `AGENTS.md` sinh ra, hay `docs/seam-contracts.md`.
- `loosens_workflow(old: str, new: str) -> bool` giữ chữ ký và vẫn là hàm thuần.
- Là phiên bản ghim: giá trị đủ ba phần số; chữ `v` đầu và dấu nháy quanh là tuỳ; sau ba phần số được có một đuôi gồm chữ, số, `.`, `+`, `-`. Không là: `80`, `0.8`, `20`, `main`, `latest`, `postgres:16.2.0`. Khoá nào cũng được, ở ngoài `jobs:` cũng như trong job.
- Giới hạn giờ được bỏ khỏi phép so chỉ khi: bản mới không còn dòng `timeout-minutes:` nào trong job, hoặc số dòng bằng nhau, mọi giá trị là số nguyên, và theo thứ tự mỗi giá trị mới ≥ giá trị cũ. Mọi trường hợp khác so như hiện nay.
- Dòng ngay trên khoá trong `autonomy.yaml.tmpl` giữ nguyên từng byte: `  # not. The rule reads text: a recipe emptied in place is not seen.`
- Tài liệu trong `docs/` viết tiếng Việt; mã, khuôn, chú thích, `CHANGELOG.md` viết tiếng Anh.
- `CHANGELOG.md`: thêm dòng mới ngay dưới `## Unreleased`, không sửa chữ của mục khác.
- `git commit` chạy thành một lệnh riêng (hook chặn lệnh có cả `commit` và `-n`). Thân commit kết bằng `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- `bash tests/run.sh` xanh trước khi nói một task xong.

## Review Focus

1. Một dòng `KIT_TAG: v3.5.0` nằm trong khối `with:` của một bước (không phải `env:`): phải được bỏ qua như ở `env:`. Ca «a pinned version in a step's with» ở Task 1.
2. Một dòng trong lệnh nhiều dòng (`run: |`). Dòng `echo x: 1.2.3` không khớp mẫu (khoá không chứa khoảng trắng), nên đổi nó vẫn bị báo như hiện nay; ca «a version-like line inside a run block» ở Task 1 ghim điều đó. Một dòng chỉ gồm `x: 1.2.3` trong thân lệnh thì bị gỡ giá trị: chấp nhận, vì luật đọc chữ, và đổi một phiên bản không bớt bước nào.
3. Một job có `timeout-minutes` ở cả mức job lẫn mức bước, một tăng một giảm: phải báo. Ca ở Task 2.
4. `timeout-minutes: 60` thành `"90"` (có nháy): không phải số nguyên theo cách đọc, nên vẫn báo. Ca ở Task 2. Chấp nhận báo dư ở đây hơn là đọc sai.
5. Một pull request đổi giá trị ghim và cùng lúc bỏ một bước: phải báo, vì bước bị bỏ. Ca ở Task 1.

---

### Task 1: Giá trị ghim phiên bản

**Files:**
- Modify: `plugins/repo-setup/presets/_core/team/tools/autonomy.py` (hằng gần `ACTION_VERSION`, dòng ~332; `_workflow_parts`, dòng ~340)
- Test: `tests/narrow_high.sh` (mục 68b và mục mới 68e)

**Interfaces:**
- Produces: hằng `PINNED_VERSION: re.Pattern` ở mức module; `_workflow_parts` gỡ giá trị ghim của mọi dòng, ở phần ngoài `jobs:` và trong job. Task 2 dùng lại bảng 68e và hàm `wf` của nó.

- [ ] **Step 1: Viết mục 68e, bảng hàm thuần, đỏ trước**

Thêm vào `tests/narrow_high.sh`, sau 68d và trước dòng `echo "ok  high is…"`. Ghi bảng ra `$TMP/nh-cases.py` rồi chạy bằng `python3 -B` với `sys.path` trỏ tới `$nh/tools`, như 70a của `tests/narrow_test_rule.sh` làm (bash 3.2 không đọc được heredoc trong `$(...)` có ngoặc). Mỗi ca sai thì `miss "narrow high: 68e <tên ca>: got <x>, want <y>"`.

```python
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
    ("an image tag changed", wf("    container:\n      image: postgres:16.2.0\n"), wf("    container:\n      image: postgres:16.1.0\n"), True),
    ("a pin bumped and a step dropped", wf("    env:\n      KIT_TAG: v3.0.0\n", steps="      - run: make check\n      - run: make e2e\n"),
        wf("    env:\n      KIT_TAG: v3.1.0\n"), True),
]
```

Ca «a version-like line inside a run block» mong `True`: cách viết `echo x: 1.2.3` có thụt lề và bắt đầu bằng `echo`, nên khoá trước dấu `:` chứa khoảng trắng và không khớp mẫu khoá. Nếu bản dựng cho ra `False` ở ca này thì mẫu khoá đang nhận khoảng trắng: sửa mẫu, không sửa ca.

- [ ] **Step 2: Thêm ca chạy trên git vào 68b, đỏ trước**

`nh_case` so với `main`, nên `main` của `$nh` phải có sẵn thứ để đổi. Ngay trước 68b, một commit lên `main` của `$nh` làm hai việc trong `$ci`:
- thêm `  KIT_TAG: v3.0.0` ngay dưới dòng `env:` đầu tiên (khối của workflow, dòng 17 của `presets/python/starter/dot.github/workflows/ci.yml`);
- thay `$'  quick:\n    runs-on: ubuntu-latest'` bằng `$'  quick:\n    runs-on: ubuntu-latest\n    timeout-minutes: 30'` (Task 2 dùng). Chuỗi cũ vẫn còn là phần đầu của chuỗi mới, nên các ca 68c đang tìm nó vẫn chạy.

Rồi thêm vào 68b:

```bash
nh_want low "a kit pin bumped in the workflow's env" "$(nh_sub "$ci" 'KIT_TAG: v3.0.0' 'KIT_TAG: v3.1.0')"
```

- [ ] **Step 3: Chạy, thấy đỏ**

Run: `bash tests/run.sh > "$TMPDIR/t1-red.log" 2>&1; grep -n "narrow high" "$TMPDIR/t1-red.log"`
Expected: dòng `miss` cho 68e «a pin bumped in a job's env», «a quoted pin bumped», «a single-quoted pin bumped», «a pin with a suffix», «a pin outside the jobs», «a pinned version in a step's with», và cho 68b «a kit pin bumped in the workflow's env». Các ca mong `True` đã xanh từ trước.

- [ ] **Step 4: Dựng `PINNED_VERSION` và dùng nó trong `_workflow_parts`**

Mẫu một dòng dạng `<thụt lề><khoá>:<khoảng trắng><giá trị>`, khoá là `[A-Za-z_][A-Za-z0-9_-]*`, giá trị đúng như Global Constraints; thay bằng nhóm đầu (giữ khoá, bỏ giá trị), sau bước gỡ `ACTION_VERSION`. Sửa chuỗi tài liệu của `_workflow_parts`: «…or the version of an action or a pinned version: a new version takes nothing away.»

- [ ] **Step 5: Chạy, thấy xanh**

Run: `bash tests/run.sh > "$TMPDIR/t1-green.log" 2>&1; tail -3 "$TMPDIR/t1-green.log"; grep -c "narrow high" "$TMPDIR/t1-green.log"`
Expected: dòng tổng kết của `tests/run.sh` báo mọi bài qua; `0` dòng `narrow high`.

- [ ] **Step 6: Commit**

```bash
git add plugins/repo-setup/presets/_core/team/tools/autonomy.py tests/narrow_high.sh
```
```bash
git commit -m "feat: the CI rule reads a new pinned version as taking nothing away"
```

### Task 2: Giới hạn giờ được nới

**Files:**
- Modify: `plugins/repo-setup/presets/_core/team/tools/autonomy.py` (`loosens_workflow`, dòng ~365, và một hàm phụ mới ngay trên nó)
- Test: `tests/narrow_high.sh` (bảng 68e, mục 68c)

**Interfaces:**
- Consumes: `wf` và `CASES` của 68e (Task 1).
- Produces: `TIME_LIMIT: re.Pattern` (dòng `timeout-minutes:` trong job) và `_time_limits_kept(old: list[str], new: list[str]) -> bool`: True khi giới hạn giờ của một job không bị siết theo Global Constraints. `loosens_workflow` bỏ các dòng `TIME_LIMIT` khỏi cả hai bên của một job khi hàm này trả True.

- [ ] **Step 1: Thêm ca vào bảng 68e, đỏ trước**

```python
CASES += [
    ("a time limit raised", wf("    timeout-minutes: 40\n"), wf("    timeout-minutes: 60\n"), False),
    ("a time limit removed", wf("    timeout-minutes: 40\n"), wf(), False),
    ("a job and a step limit both raised", wf("    timeout-minutes: 40\n", steps="      - run: make e2e\n        timeout-minutes: 10\n"),
        wf("    timeout-minutes: 60\n", steps="      - run: make e2e\n        timeout-minutes: 20\n"), False),
    ("a time limit lowered", wf("    timeout-minutes: 60\n"), wf("    timeout-minutes: 1\n"), True),
    ("a time limit made an expression", wf("    timeout-minutes: 60\n"), wf("    timeout-minutes: ${{ inputs.t }}\n"), True),
    ("a time limit quoted", wf("    timeout-minutes: 60\n"), wf('    timeout-minutes: "90"\n'), True),
    ("one limit raised and one lowered", wf("    timeout-minutes: 40\n", steps="      - run: make e2e\n        timeout-minutes: 20\n"),
        wf("    timeout-minutes: 60\n", steps="      - run: make e2e\n        timeout-minutes: 10\n"), True),
    ("one of two limits removed", wf("    timeout-minutes: 40\n", steps="      - run: make e2e\n        timeout-minutes: 20\n"),
        wf("    timeout-minutes: 40\n", steps="      - run: make e2e\n"), True),
    ("a time limit raised and a step dropped", wf("    timeout-minutes: 40\n", steps="      - run: make check\n      - run: make e2e\n"),
        wf("    timeout-minutes: 60\n"), True),
]
```

Và hai ca chạy trên git, dùng `timeout-minutes: 30` mà Task 1 đã đặt vào job `quick` trên `main` của `$nh`:

```bash
# 68b
nh_want low "a time limit raised in the workflow" "$(nh_sub "$ci" 'timeout-minutes: 30' 'timeout-minutes: 45')"
# 68c
nh_want high "a time limit cut" "$(nh_sub "$ci" 'timeout-minutes: 30' 'timeout-minutes: 1')"
```

- [ ] **Step 2: Chạy, thấy đỏ**

Run: `bash tests/run.sh > "$TMPDIR/t2-red.log" 2>&1; grep -n "narrow high" "$TMPDIR/t2-red.log"`
Expected: `miss` cho «a time limit raised», «a time limit removed», «a job and a step limit both raised» và «a time limit raised in the workflow». Các ca mong `True` và ca «a time limit cut» đã xanh.

- [ ] **Step 3: Dựng `TIME_LIMIT`, `_time_limits_kept` và dùng chúng trong `loosens_workflow`**

So từng job: khi `_time_limits_kept(lines_old, lines_new)` là True, lọc các dòng khớp `TIME_LIMIT` khỏi cả hai danh sách trước phép `Counter`. Giá trị đọc bằng `int()` sau khi bỏ khoảng trắng; `ValueError` thì trả False. Sửa chuỗi tài liệu của `loosens_workflow`: thêm «A longer or removed `timeout-minutes` takes nothing away; a shorter one does.»

- [ ] **Step 4: Chạy, thấy xanh**

Run: `bash tests/run.sh > "$TMPDIR/t2-green.log" 2>&1; tail -3 "$TMPDIR/t2-green.log"; grep -c "narrow high" "$TMPDIR/t2-green.log"`
Expected: mọi bài qua; `0` dòng `narrow high`.

- [ ] **Step 5: Commit**

```bash
git add plugins/repo-setup/presets/_core/team/tools/autonomy.py tests/narrow_high.sh
```
```bash
git commit -m "feat: the CI rule reads a longer or removed time limit as taking nothing away"
```

### Task 3: Chữ, số đo và tài liệu

**Files:**
- Modify: `plugins/repo-setup/presets/_core/team/governance/autonomy.yaml.tmpl:109-113`
- Modify: `tests/narrow_high.sh` (chú thích đầu tệp, 68a)
- Modify: `CHANGELOG.md` (dưới `## Unreleased`)
- Modify: `docs/superpowers/specs/2026-12-04-person-calls-off-by-default-design.md` (dòng trạng thái 4-5, cuối mục 2.7, gạch đầu dòng ở dòng ~472, hàng 9 của mục 10)
- Không đổi: `docs/setup-principles.md`. Dòng 85 chỉ nêu tên `loosens_workflow`, không tả chi tiết luật (đã đọc lúc lập kế hoạch).

**Interfaces:**
- Consumes: hành vi của Task 1 và Task 2.

- [ ] **Step 1: Thêm kiểm chữ vào 68a, đỏ trước**

Trong khối python của 68a, thêm:

```python
if "  # not. The rule reads text: a recipe emptied in place is not seen.\n  ci_guard_removals_raise_to: high\n" not in text:
    bad.append("the line above ci_guard_removals_raise_to changed: a policy that set the key would not merge cleanly")
above = text.split("  agent_guard_removals_raise_to: high\n", 1)[1].split("  ci_guard_removals_raise_to: high", 1)[0]
for said in ("pinned version", "timeout-minutes"):
    if said not in above:
        bad.append(f"the comment on ci_guard_removals_raise_to does not name {said}")
```

- [ ] **Step 2: Chạy, thấy đỏ**

Run: `bash tests/run.sh > "$TMPDIR/t3-red.log" 2>&1; grep -n "narrow high" "$TMPDIR/t3-red.log"`
Expected: `miss` cho «does not name pinned version» và «does not name timeout-minutes»; không có `miss` cho dòng giữ nguyên từng byte.

- [ ] **Step 3: Sửa lời chú thích của khuôn**

Chỉ sửa dòng 112; dòng 113 và khoá giữ nguyên. Dòng 112 thay bằng hai dòng:

```yaml
  # `continue-on-error` to a job. Adding a job, a step or a target, a new action version or
  # pinned version (v1.2.3), or a longer or removed `timeout-minutes`, is
```

- [ ] **Step 4: Sửa chú thích đầu `tests/narrow_high.sh`**

Trong câu «Adding is never a reason.» thêm rằng một phiên bản ghim mới và một `timeout-minutes` dài hơn hay bị gỡ cũng không phải lý do; nêu 68e là bảng hàm thuần.

- [ ] **Step 5: Thêm mục `CHANGELOG.md`**

Ngay dưới `## Unreleased`, một mục mới tiêu đề `### The CI rule no longer raises a new pinned version or a longer time limit`. Thân nói: luật `rules.ci_guard_removals_raise_to` bỏ qua giá trị đủ ba phần số (`KIT_TAG: v3.0.0` thành `v3.1.0`) và `timeout-minutes` dài hơn hay bị gỡ; một ngưỡng (`80`, `0.8`), một phiên bản chuyển thành tên nhánh và một giới hạn giờ ngắn hơn vẫn bị báo; đo lại trên 150 lần gộp của một kho: 27 pull request chờ người trước, 24 sau. Mục «What breaks on upgrade» chép theo mục 8 của thiết kế: kho nâng bản được gọi ít hơn; pull request nâng bản còn được chấm theo cách đọc cũ vì CI chạy bản công cụ ở nhánh gốc; lời chú thích trên khoá đổi, chính sách đã tự đặt khoá gộp sạch. Thêm một dòng về lỗ hổng: hạ một giá trị ghim xuống bản cũ hơn không bị báo, như phiên bản action.

- [ ] **Step 6: Chạy lại số đo**

```bash
T=$(mktemp -d); git -C "$T" init -q -b main
python3 plugins/repo-setup/scripts/apply.py --target "$T" --preset python --level team --var project_name=A --var description=x --var owner=acme >/dev/null
python3 tests/replay_tiers.py --repo ~/dev/onehub-inventory --policy "$T/governance/autonomy.yaml" --since "2026-11-10 00:00" --until "2026-12-04 00:00"
```

Expected: `"merges": 150`, `"tiers": {"high": 24, "low": 126, "medium": 0}`, `"reasons"` có `"weakens what CI or make check runs": 9` và `"protected path": 19`, `"unreadable": 0`. Lệnh chỉ đọc onehub-inventory. Số khác thì dừng và tìm nguyên do trước khi ghi.

- [ ] **Step 7: Sửa trang 2026-12-04**

- Dòng trạng thái (4-5): nối «Điều 9 đã dựng ngày 2026-12-05 theo [2026-12-05-ci-rule-pins-and-time-limits-design.md](2026-12-05-ci-rule-pins-and-time-limits-design.md).»
- Cuối mục 2.7: thay «Trang này không sửa luật ấy: đó là điều 9 của mục 10, chưa quyết.» bằng câu nói điều 9 đã dựng, với số đo của Step 6 (27 → 24 lần bị giữ; lý do «bớt check» 15 → 9).
- Gạch đầu dòng «Luật bớt check báo 10 lần không phải là bớt…» (dòng ~472): thêm rằng trang 2026-12-05 bỏ hai loại báo sai ấy.
- Hàng 9 của mục 10: cột đầu bắt đầu bằng «**Đã dựng.**» thay cho «**Mới, chưa quyết.**»; cột hai trỏ sang trang 2026-12-05 và cách 1 chủ kho chọn.

- [ ] **Step 8: Chạy, thấy xanh**

Run: `bash tests/run.sh > "$TMPDIR/t3-green.log" 2>&1; tail -3 "$TMPDIR/t3-green.log"`
Expected: mọi bài qua, kể cả mục 43 (`tests/run.sh`, luật «người quyết, máy kiểm») và mục 68.

- [ ] **Step 9: Commit**

```bash
git add plugins/repo-setup/presets/_core/team/governance/autonomy.yaml.tmpl tests/narrow_high.sh CHANGELOG.md docs/superpowers/specs/2026-12-04-person-calls-off-by-default-design.md docs/superpowers/specs/2026-12-05-ci-rule-pins-and-time-limits-design.md
```
```bash
git commit -m "docs: the CI rule's words, the measure and the changelog for item 9"
```

Sau Task 3: `bash tests/e2e.sh` (cần mạng) chạy một lượt trên cả nhánh trước khi xin gộp.
