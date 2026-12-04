# Mặc định không gọi người ở lớp hạng gộp, nhịp 1: kế hoạch thực hiện

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Một kho bậc `team` vừa dựng không gọi người khi một tệp test bị sửa hay một tệp trong
`.claude/skills/` đổi, và máy gộp một pull request bị giữ khi một người đã nói gộp cho nó.

**Architecture:**
- Hai dòng của mẫu chính sách đổi: `rules.test_deletions_raise_to: low`, và `**/.claude/**` trong
  `high` thu về `**/.claude/settings*`. Không có máy mới: `tools/autonomy.py` chỉ đổi một hằng số.
- Các câu «đừng tự gộp» trong `AGENTS.md` sinh ra và trong kỹ năng `autonomy-change` nhận lời của người
  là quyết định. Agent chạy trên GitHub giữ nguyên «never merge».
- Thẻ tự chủ in công tắc bật lại cho cả hai chỗ vừa tắt; lượt nâng bản nói riêng mỗi chỗ một dòng.

**Tech Stack:** Python 3.11+ thư viện chuẩn; bash cho bài kiểm (`tests/run.sh` nạp
`tests/person_calls_off.sh`, mục 69).

**Spec:** [docs/superpowers/specs/2026-12-04-person-calls-off-by-default-design.md](../specs/2026-12-04-person-calls-off-by-default-design.md),
mục 5.1 đến 5.5, 6, 7 và nhịp 1 của mục 8. Nhịp 2 (quyền của máy trong Claude Code) và nhịp 3 (bộ phát
hiện test hẹp) có kế hoạch riêng, không dựng ở đây. Điều 9 của mục 10 (luật bớt check) chưa quyết: không
đụng tới.

## Global Constraints

- **Làm trên `origin/main`, không trên `main` ở máy.** Nhánh `main` ở máy đang cũ hơn 13 pull request.
  Mở một worktree từ `origin/main`, nhánh `feat/person-calls-off-step-1`. Bản thiết kế và kế hoạch này
  đang là tệp chưa theo dõi ở thư mục chính: chép cả hai sang worktree và commit chúng trước Task 1
  (`docs: the design and the plan for person calls off by default`).
- Mã, mẫu, tên tệp, đầu ra của công cụ bằng tiếng Anh. Tài liệu trong `docs/` bằng tiếng Việt.
- Không thêm điểm dừng: không luật `ask`, không hook chặn, không deny theo mẫu lệnh Bash, không câu nào
  bảo máy hỏi trước khi làm. Mục 43g của bộ kiểm phải xanh với mọi câu mới.
- Không sửa `agent-implement.yml`, `agent-ci-fix.yml`, `autonomy-gate.yml`, luật bớt check
  (`loosens_workflow`, `loosens_make`), `tools/sdlc_metrics.py`. Không ghi vào `onehub-inventory`.
- `**/.claude/settings*` và `**/.mcp.json` ở lại `high`. Bảy công cụ giữ hạng và `.github/CODEOWNERS`
  ở lại `high`.
- Mỗi tệp Python dưới 800 dòng (mục 45c). `scripts/apply.py` đang 697 dòng: mã mới của lượt nâng nằm ở
  tệp riêng.
- Bài đỏ trước. `bash tests/run.sh` xanh trước mỗi commit. Thông điệp commit theo Conventional
  Commits, không có dòng ghi công. Chạy `git commit` thành một lệnh riêng. Không đẩy, không mở pull
  request: chủ kho quyết.
- Thay đổi hành vi vào `CHANGELOG.md` dưới `## Unreleased`, thêm dòng mới ngay dưới tiêu đề ấy, không
  sửa dòng của pull request khác.

## Review Focus

Năm tình huống thiết kế hàm ý mà dễ sót; mỗi dòng có bài kiểm ở task ghi trong ngoặc.

1. Chính sách của một kho cũ không có khoá `rules.test_deletions_raise_to`: sau khi công cụ đổi hằng số,
   luật tắt mà tệp chính sách không đổi dòng nào, nên không có dòng báo nào của lượt nâng. Kho ấy phải
   ra `low`, và `CHANGELOG.md` phải nói điều này (Task 1, Task 7).
2. Kho đã tự đặt `test_deletions_raise_to: high`: lượt nâng giữ dòng của kho giữa dấu xung đột và không
   nói «is now low» (Task 5).
3. Một thư mục tên `settings` dưới `.claude/` (`.claude/skills/settings/SKILL.md`,
   `.claude/settings/x.md`) không phải cấu hình và ra `low`; `apps/web/.claude/settings.local.json` ra
   `high` (Task 2).
4. Chủ kho bật lại luật test (`medium`): thẻ chuyển dòng ấy từ «máy tự làm» sang «bạn được gọi», và bốn
   ca của mục 17 lại ra `medium` (Task 1, Task 3).
5. Chủ kho đặt lại `**/.claude/**` vào `high`: thẻ thôi in dòng của `.claude/`, và `make codeowners`
   vẫn khớp (Task 2, Task 3).

---

### Task 1: Luật test tắt theo mặc định

**Files:**
- Modify: `plugins/repo-setup/presets/_core/team/governance/autonomy.yaml.tmpl` (khối `rules:`)
- Modify: `plugins/repo-setup/presets/_core/team/tools/autonomy.py` (`TEST_RAISE_TIER`)
- Create: `tests/person_calls_off.sh`
- Modify: `tests/run.sh` (mục 17, các dòng `expect_tier`; nạp tệp mới sau `tests/narrow_high.sh`)
- Modify: `tests/autonomy_card.sh` (ca «the row of a removed test»)

**Interfaces:**
- Produces: `tests/person_calls_off.sh`, mục 69, dùng `ROOT`, `S`, `TMP`, `json`, `subst`, `miss` của
  `tests/run.sh`. Nó dựng một kho `team` ở `$TMP/person-calls-off` (biến `pc`) và hai hàm mà các task
  sau dùng lại: `pc_tier <path>...` (hạng của một danh sách tệp, qua `--files`) và
  `pc_card` (JSON của `tools/autonomy_card.py --root "$pc" --json`).

- [ ] **Step 1: Viết bài đỏ.** Tạo `tests/person_calls_off.sh` với đầu tệp theo mẫu của
  `tests/narrow_high.sh` (dựng kho bằng `apply.py --preset python --level team`, commit `init`), rồi:

```bash
# 69a. the policy a team repository is born with switches the test rule off, and a policy that
#      does not name the key is read the same way
grep -q '^  test_deletions_raise_to: low$' "$pc/governance/autonomy.yaml" || miss "person calls off: the born policy does not say test_deletions_raise_to: low"
pc_change() { # <policy or ""> : the tier of "one line of a test removed" against main
  git -C "$pc" checkout -q -B pc-test main
  mkdir -p "$pc/tests"; printf 'def test_a():\n    assert 1\n' > "$pc/tests/test_pc.py"
  git -C "$pc" add -A && git -C "$pc" -c user.name=t -c user.email=t@t commit -qm seed
  printf 'def test_a():\n    pass\n' > "$pc/tests/test_pc.py"
  git -C "$pc" -c user.name=t -c user.email=t@t commit -qam edit
  ( cd "$pc" && python3 -B tools/autonomy.py ${1:+--policy "$1"} --base HEAD~1 --head HEAD | json 'd["tier"]' )
  git -C "$pc" checkout -q main
}
[ "$(pc_change "")" = low ] || miss "person calls off: a rewritten test line calls a person by default"
sed 's/^  test_deletions_raise_to: low$/  test_deletions_raise_to: medium/' "$pc/governance/autonomy.yaml" > "$TMP/pc-on.yaml"
[ "$(pc_change "$TMP/pc-on.yaml")" = medium ] || miss "person calls off: the switch does not turn the test rule back on"
sed '/^  test_deletions_raise_to:/d' "$pc/governance/autonomy.yaml" > "$TMP/pc-nokey.yaml"
[ "$(pc_change "$TMP/pc-nokey.yaml")" = low ] || miss "person calls off: a policy without the key still raises a rewritten test"
```

  Trong `tests/run.sh`, mục 17: `expect_tier` nhận đối số thứ ba là đường dẫn chính sách (mặc định
  `$g/governance/autonomy.yaml`). Dựng `$TMP/tiers-test-rule.yaml` từ chính sách của `$g` với
  `test_deletions_raise_to: medium`. Bốn ca «test moved with a line removed», «describe.skip added»,
  «pytest skip marker added», «conftest.py added» mỗi ca khẳng định hai lần: `low` với chính sách mặc
  định, `medium` với `$TMP/tiers-test-rule.yaml`. Bỏ dòng `# rule-check: autonomy-gate` đứng trước ca
  «describe.skip added» (mục 43a và 43d vẫn mang nhãn ấy).

  Trong `tests/autonomy_card.sh`, ca «the row of a removed test»: với chính sách mặc định
  `json.load(sys.stdin)['card'] is None`; với một bản chính sách bật luật, `c['why'] == 'a guard was
  loosened'` như cũ.

- [ ] **Step 2: Chạy, thấy đỏ.** `bash tests/run.sh 2>&1 | grep '^FAIL'`. Đỏ đúng ở: 69a (ba dòng),
  bốn ca `low` của mục 17, và ca thẻ.

- [ ] **Step 3: Đổi mẫu và hằng số.** Trong `autonomy.yaml.tmpl`, thay hai dòng của luật test bằng:

```yaml
  # A change that removes or rewrites test code merges like any other. To have a person merge it,
  # set this to medium. The rule reads lines, not meaning: it raises every change that takes a line
  # out of a test file, or adds a skip.
  test_deletions_raise_to: low
```

  Trong `tools/autonomy.py`: `TEST_RAISE_TIER = "low"`.

- [ ] **Step 4: Chạy, thấy xanh.** `bash tests/run.sh`: không còn dòng `FAIL` nào.

- [ ] **Step 5: Commit.** `feat: the test rule is off by default; one line turns it back on`

### Task 2: `.claude/` ngoài phần cấu hình theo hạng mặc định

**Files:**
- Modify: `plugins/repo-setup/presets/_core/team/governance/autonomy.yaml.tmpl` (danh sách `high` và
  lời chú ngay trên nó)
- Modify: `plugins/repo-setup/presets/_core/team/dot.github/CODEOWNERS.tmpl`
- Modify: `tests/narrow_high.sh` (68a), `tests/run.sh` (43a), `tests/person_calls_off.sh`

**Interfaces:**
- Consumes: `pc`, `pc_tier` của Task 1.
- Produces: mẫu `"**/.claude/settings*"` trong `high`; Task 3 và Task 5 dựa vào đúng chuỗi này.

- [ ] **Step 1: Viết bài đỏ.** Thêm vào `tests/person_calls_off.sh`:

```bash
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
cp -R "$pc" "$TMP/pc-back"; subst 's|^  - "\*\*/.claude/settings\*"$|  - "**/.claude/**"|' "$TMP/pc-back/governance/autonomy.yaml"
[ "$(cd "$TMP/pc-back" && python3 -B tools/autonomy.py --files .claude/skills/x/SKILL.md | json 'd["tier"]')" = high ] || miss "person calls off: putting **/.claude/** back does not make a skill high"
( cd "$TMP/pc-back" && python3 -B tools/autonomy.py --write-codeowners >/dev/null && python3 -B tools/autonomy.py --check-codeowners >/dev/null 2>&1 ) || miss "person calls off: CODEOWNERS cannot follow the folder put back"
```

  Trong `tests/narrow_high.sh` (68a): danh sách `kept` đổi `"**/.claude/**"` thành
  `"**/.claude/settings*"`, và danh sách `gone` thêm `"**/.claude/**"`. Trong `tests/run.sh` (43a):
  vòng lặp `low` thêm `.claude/skills/x/SKILL.md` và `.claude/rules/x.md`.

- [ ] **Step 2: Chạy, thấy đỏ** ở 69b, 68a và 43a.

- [ ] **Step 3: Đổi hai mẫu.** Trong `autonomy.yaml.tmpl`: dòng `- "**/.claude/**"` thành
  `- "**/.claude/settings*"`; lời chú trên danh sách `high` thêm câu: «Under `.claude/` only the
  settings are named: skills, rules, commands and agents follow the default. To have a person there,
  add `"**/.claude/**"`.» Trong `CODEOWNERS.tmpl`: dòng `**/.claude/**  @{{owner_handle}}` thành
  `**/.claude/settings*  @{{owner_handle}}`.

- [ ] **Step 4: Chạy, thấy xanh.** `bash tests/run.sh`.

- [ ] **Step 5: Commit.** `feat: under .claude/ only the settings are high`

### Task 3: Thẻ tự chủ in công tắc cho `.claude/`

**Files:**
- Modify: `plugins/repo-setup/presets/_core/starter/tools/autonomy_card.py`
- Modify: `tests/person_calls_off.sh`

**Interfaces:**
- Consumes: `pc_card` của Task 1; `autonomy.matches(path: str, patterns: list[str]) -> bool` và
  `autonomy.default_tier(policy, own) -> str` đã có.
- Produces: `_claude_item(policy: dict[str, Any], autonomy: Any, own: tuple[str, ...], merges: bool | str) -> dict[str, str] | None`.

Dòng của luật test đã tự hiện đúng (`_policy_pairs` và `_person_switch`): khi hạng là `low`, thẻ in «a
change that removes, rewrites or disables test code merge once…» kèm «To have a person here:
rules.test_deletions_raise_to: medium». Không viết mã cho nó; chỉ ghim bằng bài kiểm.

- [ ] **Step 1: Viết bài đỏ.** Thêm vào `tests/person_calls_off.sh`:

```bash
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
out=$(python3 "$TMP/pc-back/tools/autonomy_card.py" --root "$TMP/pc-back" --json | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
assert not [m for m in d['machine'] if '.claude/' in m['what']], d['machine']
" 2>&1) || miss "person calls off: the card still says .claude/ merges alone after the owner put it back: $out"
cp -R "$pc" "$TMP/pc-on"; cp "$TMP/pc-on.yaml" "$TMP/pc-on/governance/autonomy.yaml"
out=$(python3 "$TMP/pc-on/tools/autonomy_card.py" --root "$TMP/pc-on" --json | python3 -c "
import json, sys
d = json.loads(sys.stdin.read())
assert not [m for m in d['machine'] if 'test code' in m['what']], d['machine']
r = [r for r in d['called'] if r['when'] == 'A change removes, rewrites or disables test code']
assert len(r) == 1 and 'rules.test_deletions_raise_to' in r[0]['keys'], d['called']
" 2>&1) || miss "person calls off: the card of a policy with the test rule on: $out"
case "$(python3 "$pc/tools/autonomy_card.py" --root "$pc")" in *'To have a person here: add "**/.claude/**" to high'*) ;; *) miss "person calls off: the printed card does not show the switch for .claude/" ;; esac
```

- [ ] **Step 2: Chạy, thấy đỏ** ở khối đầu và dòng cuối của 69c (hai khối giữa đã xanh).

- [ ] **Step 3: Viết `_claude_item` trong `autonomy_card.py`**, và gọi nó trong `team_policy` ngay sau
  vòng lặp `for tier, reason, key in pairs`, thêm kết quả (khi khác `None`) vào cuối `machine`. Nó trả
  về `None` khi `high` có một mẫu khớp `.claude/skills/x/SKILL.md`, hoặc khi
  `autonomy.default_tier(policy, own)` khác `low`. Ngược lại trả về
  `machine_item("changes to skills, rules, commands and agents under .claude/ " + _merge_words(merges), f"{POLICY}: high", 'add "**/.claude/**" to high')`.

- [ ] **Step 4: Chạy, thấy xanh.** `bash tests/run.sh`.

- [ ] **Step 5: Commit.** `feat: the autonomy card names the switch for .claude/`

### Task 4: Các câu gộp nhận lời của người

**Files:**
- Modify: `plugins/repo-setup/presets/_core/team/+AGENTS.md/55-autonomy.md`
- Modify: `plugins/repo-setup/presets/_core/team/dot.claude/skills/autonomy-change/SKILL.md`
- Modify: `plugins/repo-setup/capabilities/github-agents/team/+AGENTS.md/60-ai-native-sdlc.md` (dòng
  «Never delete or weaken a test to pass CI»)
- Modify: `plugins/repo-setup/rule-checks.toml` (`[checks.autonomy-gate]`, `catches`)
- Modify: `plugins/repo-setup/presets/_core/team/governance/autonomy.yaml.tmpl` (lời chú của
  `auto_merge`)
- Modify: `tests/core_automerge.sh` (64d), `tests/autonomy_change.sh` (53b), `tests/rule_kinds.sh`
  (các dòng khẳng định «a deleted or weakened test»), `tests/person_calls_off.sh`

**Interfaces:**
- Consumes: `pc` của Task 1.
- Produces: chuỗi `A pull request the gate held back is a person's decision` trong `AGENTS.md` sinh ra;
  Task 7 dẫn chuỗi này trong hợp đồng mối nối.

- [ ] **Step 1: Viết bài đỏ.** Thêm vào `tests/person_calls_off.sh`:

```bash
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
```

  Sửa các bài cũ theo câu mới: `tests/core_automerge.sh` (64d) thay chuỗi «Do not merge a pull request
  yourself» bằng «A pull request the gate held back is a person's decision», và lời chú «the session
  never merges» thành «the session merges a held one only on a person's word»;
  `tests/autonomy_change.sh` (53b) bỏ `'never merge it yourself'` khỏi danh sách `said`;
  `tests/rule_kinds.sh`, mục 50o: ba lần tìm `a deleted or weakened test` (vòng lặp của starter và hai
  dòng `rk_has "$rk_t"`, `rk_has "$rk_p"`) đổi thành tìm `a looser `agent:` setting`; dòng
  `rk_has "$rk_f" '^- a deleted or weakened test, a looser `agent:` setting,'` đổi thành
  `rk_has "$rk_f" '^- a looser `agent:` setting, a change to `governance/`'`.

- [ ] **Step 2: Chạy, thấy đỏ** ở 69d, 64d và các dòng của `rule_kinds.sh`.

- [ ] **Step 3: Viết lời.** Trong `55-autonomy.md`, ba mục cuối và mục «When the work needs such a
  change» thành (chữ chính xác; mục «When you open a pull request» chỉ đổi câu cuối):

```markdown
- When the work needs such a change, draft it in a pull request of its own, with nothing else in
  it. To change who decides a merge (`governance/autonomy.yaml`), follow
  `.claude/skills/autonomy-change/SKILL.md`. <!-- kept: word -->
```

  Câu cuối của mục «When you open a pull request»: `Where the policy says `auto_merge: false`, turn
  nothing on: the merge waits for a person's word, as below. <!-- kept: autonomy-gate -->`

```markdown
- A pull request the gate held back is a person's decision: on your own, do not merge it and do not
  turn auto-merge on again for it. A person's word is that decision, whether they say it to you in
  the session or the workflow that drives you recorded it (a sign-off that says to merge). Once
  that word is there for this pull request, given after the pull request named the row of the
  autonomy card that holds it, merge it with the repository's `merge_method`. Until then, say in
  the pull request what the person has to decide, and go on with other work. <!-- kept: word -->
- Never delete or weaken a test to get green. <!-- kept: word -->
- Never loosen an `agent:` setting in `ontology/` on your own. <!-- kept: autonomy-gate -->
```

  Trong `60-ai-native-sdlc.md`: `- Never delete or weaken a test to pass CI. <!-- kept: word -->`.

  Trong `SKILL.md` của `autonomy-change`:
  - bảng ở bước 1 thêm hai hàng: `| a change to tests waits for a person | `rules.test_deletions_raise_to: medium` |`
    và `| a change to Claude's skills, rules, commands or agents waits for a person | add `"**/.claude/**"` to `high` |`;
  - mục «`tests/**` and the test patterns in `low` stay: …» thành «`tests/**` and the test patterns in
    `low` stay. A changed test merges like any other change; to have it wait for a person, set
    `rules.test_deletions_raise_to: medium`.»;
  - đoạn cuối thành «Your part ends with the link to the pull request. On your own, do not merge it
    and do not turn on auto-merge for it: it is `high`, and the decision is the code owner's. When
    the person tells you to merge this pull request, that word is the decision: merge it with the
    repository's `merge_method`.»

  Trong `rule-checks.toml`, `catches` của `autonomy-gate` thành:
  «a looser `agent:` setting, a change to `governance/` or to a tool that holds the tier, CI or
  `make check` running less».

  Trong `autonomy.yaml.tmpl`, lời chú của `auto_merge`: «…the gate keeps it off, and a merge waits for
  a person's word, for a low change too.»

- [ ] **Step 4: Chạy, thấy xanh.** `bash tests/run.sh`. Mục 43g, 50m và 50n phải xanh mà không sửa
  chúng: câu mới không có cụm nào của 43g, và mỗi mục có một loại.

- [ ] **Step 5: Commit.** `feat: a person's word is the decision to merge a held pull request`

### Task 5: Lượt nâng bản nói riêng từng chỗ

**Files:**
- Create: `plugins/repo-setup/scripts/policy_notes.py`
- Modify: `plugins/repo-setup/scripts/apply.py` (bỏ `policy_default_note` và `POLICY_DEFAULT`; gọi mô-đun
  mới ở chỗ đang gọi `policy_default_note`)
- Modify: `tests/person_calls_off.sh`

**Interfaces:**
- Produces: `policy_notes(key: str, before: bytes, after: bytes) -> list[str]` trong
  `scripts/policy_notes.py`. Nó trả về `[]` khi `key` khác `governance/autonomy.yaml`. Dòng báo
  `default is now low` giữ nguyên chữ hiện có (mục 65d đọc nó); `apply.py` thêm từng dòng trả về vào
  `notes`.

Hai dòng báo mới, chữ chính xác (`{P}` là `governance/autonomy.yaml`, `{SKILL}` là
`.claude/skills/autonomy-change/SKILL.md`):

- khi `test_deletions_raise_to` đi từ `medium` sang `low`:
  `{P}: rules.test_deletions_raise_to is now low: a change that removes or rewrites test code merges once the required checks pass, with no person. To keep a person there, set rules.test_deletions_raise_to: medium, in a pull request of its own ({SKILL})`
- khi `before` có dòng `- "**/.claude/**"` còn `after` thì không, và `after` có `- "**/.claude/settings*"`:
  `{P}: high no longer names **/.claude/**: skills, rules, commands and agents under .claude/ follow the default tier, and .claude/settings* stays high. To keep a person there, put "**/.claude/**" back under high, in a pull request of its own ({SKILL})`

- [ ] **Step 1: Viết bài đỏ.** Thêm mục 69e vào `tests/person_calls_off.sh`, theo đúng khuôn của mục
  65d trong `tests/default_low.sh` (`dl_rel`, `dl_up`, `dl_note`): bản `0.0.1` là plugin hiện tại với
  mẫu chính sách và `CODEOWNERS.tmpl` đưa về cũ (`test_deletions_raise_to: medium`, `**/.claude/**`),
  bản `0.0.2` là plugin hiện tại. Ba ca:

  | Ca | Kho trước khi nâng | Sau khi nâng |
  | --- | --- | --- |
  | A | chính sách để nguyên | có `test_deletions_raise_to: low` và `"**/.claude/settings*"`; `notes` có một dòng chứa `rules.test_deletions_raise_to is now low` và một dòng chứa `high no longer names **/.claude/**`; `python3 -B tools/autonomy.py --check-codeowners` thoát 0 |
  | B | sửa chỗ khác (`required_checks: [browser]`, và thêm `- "infra/**"` vào cuối `high`) | như A; `required_checks: [browser]` và `"infra/**"` còn nguyên |
  | C | tự đặt `test_deletions_raise_to: high` | dòng `high` của kho còn, nằm giữa dấu `<<<<<<<`; mã thoát 1; không dòng nào trong `notes` chứa `is now low` |

  Và một lời gọi thẳng: `policy_notes("README.md", b"", b"") == []`.

- [ ] **Step 2: Chạy, thấy đỏ** ở 69e (ca A và B thiếu hai dòng báo).

- [ ] **Step 3: Viết `policy_notes`** và nối vào `apply.py`. Mỗi dòng báo là một phép so `before` với
  `after` bằng biểu thức chính quy trên byte, như `policy_default_note` đang làm.

- [ ] **Step 4: Chạy, thấy xanh.** `bash tests/run.sh`; mục 65d vẫn xanh.

- [ ] **Step 5: Commit.** `feat: an upgrade says which person calls it switched off`

### Task 6: Script đo lại trên lịch sử một kho

**Files:**
- Create: `tests/replay_tiers.py`
- Modify: `tests/person_calls_off.sh`

**Interfaces:**
- Produces: `python3 tests/replay_tiers.py --repo <dir> --policy <file> [--branch main] [--since "<ngày giờ>"] [--until "<ngày giờ>"] [--tools <dir chứa autonomy.py và repo_ontology.py>]`
  in một JSON: `{"merges": int, "tiers": {"low": int, "medium": int, "high": int}, "reasons": {"<reason>": int}, "unreadable": int}`.
  `--tools` mặc định là hai thư mục `presets/_core/team/tools` và `presets/_core/starter/tools` của
  plugin trong kho này (chép `autonomy.py` và `repo_ontology.py` vào một thư mục tạm). `reasons` đếm
  mỗi pull request không phải `low` một lần cho mỗi lý do của các tệp ở hạng cao nhất của nó.

Với mỗi lần gộp `m` của `git log --first-parent --merges <branch>`, script gọi
`autonomy.py --root <repo> --policy <file> --base m^1 --head m^2`. Nó chỉ đọc kho được đo. Nó không
thuộc bộ kiểm trên lịch sử thật; bài dưới đây dùng một lịch sử dựng tại chỗ.

- [ ] **Step 1: Viết bài đỏ.** Mục 69f: trong `$TMP/pc-replay`, dựng một kho có ba lần gộp
  `--no-ff` vào `main` (một lần đổi `src/a.py`, một lần đổi `governance/x.yaml`, một lần bỏ một dòng
  của `tests/test_a.py`); chạy script với chính sách của `$pc` và khẳng định
  `merges == 3`, `tiers == {"low": 2, "medium": 0, "high": 1}`, `unreadable == 0`; chạy lại với
  `$TMP/pc-on.yaml` và khẳng định `tiers == {"low": 1, "medium": 1, "high": 1}`.

- [ ] **Step 2: Chạy, thấy đỏ** (tệp chưa có).

- [ ] **Step 3: Viết `tests/replay_tiers.py`.** Thư viện chuẩn; lệnh là danh sách đối số; một lần gộp
  mà `autonomy.py` không đọc được tính vào `unreadable`, không dừng cả lượt.

- [ ] **Step 4: Chạy, thấy xanh.** `bash tests/run.sh`.

- [ ] **Step 5: Commit.** `test: replay a repository's merges through a policy`

### Task 7: Trang nguyên tắc, hợp đồng mối nối, nhật ký thay đổi, số đo

**Files:**
- Modify: `docs/setup-principles.md`
- Modify: `docs/seam-contracts.md`
- Modify: `CHANGELOG.md`
- Modify: `docs/superpowers/specs/2026-12-04-person-calls-off-by-default-design.md` (mục 8: số sau nhịp 1)
- Modify: `tests/person_calls_off.sh`

**Interfaces:**
- Consumes: chuỗi của Task 4; `tests/replay_tiers.py` của Task 6.

- [ ] **Step 1: Viết bài đỏ.** Mục 69g, theo khuôn của 65e (đọc `docs/setup-principles.md`, gộp khoảng
  trắng): trang không còn chuỗi «test bị bỏ»; hàng «Máy thấy rào bị nới» có «thứ `check` chạy bị bớt»;
  hàng «Chủ kho đã cấu hình thêm» có «`rules.test_deletions_raise_to`»; mục «Chỗ còn hở» có «Một test
  bị nới không gọi ai lúc gộp»; hàng luật 3 của bảng «Luật nằm ở đâu trong mã» nêu mục 69.
  `docs/seam-contracts.md` có chuỗi «Lời gộp». `CHANGELOG.md` có, dưới `## Unreleased`, một mục chứa
  «test_deletions_raise_to» và «What breaks on upgrade».

- [ ] **Step 2: Chạy, thấy đỏ** ở 69g.

- [ ] **Step 3: Sửa `docs/setup-principles.md`:**
  - Bảng «Người xuất hiện ở đâu»: hàng thứ tư thành «Máy thấy rào bị nới: `agent:` nới ra, thứ `check`
    chạy bị bớt»; hàng thứ năm thành «Chủ kho đã cấu hình thêm (`default: medium`, đường dẫn bỏ khỏi
    `low`, một check bắt buộc, luật test `rules.test_deletions_raise_to`, `**/.claude/**` trong
    `high`)».
  - Bảng «Luật nằm ở đâu trong mã»: hàng 3 thêm «câu gộp nhận lời của người là quyết định» và mục 69
    vào cột bài kiểm; hàng 5 ghi «luật test tắt mặc định (`low`)» và thêm mục 69.
  - «Chỗ còn hở»: thêm mục «**Một test bị nới không gọi ai lúc gộp** (từ nhịp 1 của
    [thiết kế mặc định không gọi người](superpowers/specs/2026-12-04-person-calls-off-by-default-design.md)).
    Thứ bắt nó là bằng chứng của vòng làm việc và hai số đối trọng. Chủ kho bật lại bằng
    `rules.test_deletions_raise_to: medium`; luật ấy đọc dòng, không đọc nghĩa.»; trong mục về luật
    phát hiện CI, câu «một `conftest.py` tắt bài test vẫn bị luật test nâng lên» thêm «khi chủ kho bật
    luật test»; trong mục «Hạng medium không có tường…», ví dụ «vì bỏ một bài test» thành «vì một
    luật `*_raise_to` chủ kho đặt ở `medium`»; trong mục «Repo một chủ», câu «máy không tự gộp một pull
    request `medium` hay `high`» thêm «khi chưa có lời của người».

- [ ] **Step 4: Sửa `docs/seam-contracts.md`:** thêm mục cuối «## 10. Lời gộp của vòng làm việc»: lệnh
  gộp của vòng làm việc, chạy theo lời người đã ghi cho đúng pull request ấy (kit: `gop --theo-loi`),
  là quyết định của người theo nghĩa của `AGENTS.md` sinh ra («A pull request the gate held back is a
  person's decision»); phía này hứa câu ấy nhận lời đã ghi; không bài nào chạy lệnh của bên kia. Bài
  kiểm: 69d.

- [ ] **Step 5: Thêm mục vào `CHANGELOG.md`** ngay dưới `## Unreleased`, tiêu đề «### No person is
  called for a changed test or a Claude skill, and a person's word merges a held pull request». Nêu:
  hai dòng của mẫu, các câu gộp, dòng mới của thẻ, và «What breaks on upgrade» với bốn ý: (1) chính
  sách chưa sửa hai dòng ấy đổi theo và lượt nâng in hai dòng báo; (2) chính sách đã tự sửa một trong
  hai dòng nhận dấu xung đột; (3) **chính sách không có khoá `rules.test_deletions_raise_to` cũng thôi
  nâng hạng một test bị sửa, mà không có dòng báo nào**; thêm khoá với `medium` để giữ như cũ; (4)
  `AGENTS.md` đổi các câu gộp ở lượt nâng.

- [ ] **Step 6: Đo lại và ghi số.** Chạy
  `python3 tests/replay_tiers.py --repo ~/dev/onehub-inventory --policy <mẫu đã thay hai chỗ giữ chỗ> --since "2026-11-10 00:00" --until "2026-12-04 00:00"`
  với mẫu của nhánh này. Ghi kết quả vào cuối mục 8 của bản thiết kế, cạnh con số dự kiến (27 trên
  150). Lệch thì ghi cả hai số và lý do, không sửa con số dự kiến.

- [ ] **Step 7: Chạy, thấy xanh.** `bash tests/run.sh` (43k và 65e vẫn xanh).

- [ ] **Step 8: Commit.** `docs: the principles, the seam and the changelog for person calls off`

## Sau Task 7

Chạy `bash tests/e2e.sh` nếu có mạng (cài thật và `make check` theo từng tổ hợp). Báo chủ kho: nhánh,
các commit, kết quả hai bộ kiểm, và con số đo lại. Đẩy nhánh và mở pull request là việc chủ kho ra
lệnh. Pull request này đổi mẫu của `governance/` và trang nguyên tắc: chủ kho gộp nó là quyết.
