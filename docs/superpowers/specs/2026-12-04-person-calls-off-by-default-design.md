# Mặc định không gọi người ở lớp hạng gộp

Ngày 2026-12-04. Trạng thái: chủ kho đã duyệt, chốt cả tám điều ở mục 10 theo khuyến nghị. Nhịp 1 đã
dựng và gộp (#129). Nhịp 2 đã chốt cùng ngày: giữ nguyên, không đổi mã (mục 5.1). Nhịp 3 đã dựng
ngày 2026-12-05 (mục 8). Điều 9 của mục 10 đã dựng cùng ngày theo
[2026-12-05-ci-rule-pins-and-time-limits-design.md](2026-12-05-ci-rule-pins-and-time-limits-design.md).
Một người đọc độc lập đã soát bản này ở vai người dựng; các chỗ phiên tự chốt sau lượt soát ấy ghi
«phiên chốt».

**Sửa sau khi duyệt, cùng ngày.** Bản chủ kho duyệt được đo trên nhánh `main` ở máy, cũ hơn
`origin/main` 13 pull request. Trong số đó, #116 (ngày 2026-12-02) đã dựng bước 5 của bản 01/12: thu
`high` và máy thấy việc bớt check. Các mục 2.1, 2.2, 2.7, 3, 4, 5.1, 5.5, 7, 8 và 9 đã viết lại theo
`origin/main` tại `2a42e46`, với số đo lại. Tám điều chủ kho chốt giữ nguyên nội dung; phần đã có sẵn
và một điều mới chưa quyết ghi ở mục 10.

Trang này đi tiếp [thiết kế tự động là mặc định](2026-12-01-automation-by-default-design.md) (gọi tắt là
«bản 01/12»), mà bước 5 (thu `high`, mục 4.4) đã dựng ở #116. Trang này đề nghị đổi hai điều bản ấy đã
chốt: nhóm G1 của mục 4.4 (phần `**/.claude/**` và `**/.mcp.json`), và chữ «test bị bỏ» trong bảng
«Người xuất hiện ở đâu» của [nguyên tắc setup](../../setup-principles.md). Đổi bảng ấy là đổi nguyên
tắc: chủ kho quyết (mục 10 điều 1).

## 1. Ý định

Chủ kho dùng kit (delivery-loop) cùng repo-setup ở `onehub-inventory` và nói, ngày 2026-12-04 (lời chủ
kho, chỉ sửa lỗi gõ):

- «Kit khi sử dụng với Repo Standards khi setup thì quá trình sử dụng có làm cho người xuất hiện nhiều
  hơn do lớp quyền ở Agents. Thực tế trước đây các hạng mục này trên claude code kiểm soát khá tốt gần
  như không có sự cố ngoài ý muốn và kit giữ chữ ký của người cũng là lớp an toàn.»
- «Rủi ro khi model không thông minh và tuân thủ, tôi thấy điều này có thể không đúng với chính claude
  code và thực tế tôi chưa gặp hoặc rất thấp với claude code. Việc tốn chi phí cho một việc giá trả
  thấp liệu có đáng không?»
- «Trước khi có repo standards tôi rất hài lòng với Kit. Từ khi có Repo Standards sự hài lòng tụt giảm
  vì các loại quyền đòi tôi xuất hiện.»
- «Viết thiết kế tắt mặc định phần gọi người.»

Mốc so sánh vì thế là **kit chạy một mình**, không phải bản repo-setup trước. Kit cần một chữ ký ở Cổng
Bằng chứng, hoặc không chữ ký nào ở làn V, rồi gộp theo lời người đã ghi. Mỗi lượt gọi người mà setup
thêm lên trên đó là lùi so với North Star của kit.

Xong là:

- một kho `team` vừa dựng không gọi người vì **tên đường dẫn** của tệp bị sửa, trừ tệp quyết ai gộp,
  tệp chấm hạng, và các tệp bản 01/12 đã chốt giữ lại;
- sửa một dòng trong tệp test không gọi người;
- khi một người đã nói «gộp» cho một pull request, bằng lời trong phiên hay bằng chữ ký mà vòng làm
  việc đã ghi, máy gộp nó; không ai phải sang GitHub bấm thêm lần nữa;
- mọi chỗ vừa tắt là một dòng cấu hình mà chủ kho bật lại được, và `make autonomy` in dòng ấy.

## 2. Hiện trạng và số đo

### 2.1. Cách đo

Chạy lại 150 pull request đã gộp vào `main` của `onehub-inventory` từ 2026-11-10 00:00 đến 2026-12-04
00:00 (lịch sử git ở máy, chỉ đọc) qua `tools/autonomy.py` của plugin tại `origin/main` (`2a42e46`).
Với mỗi lần gộp `m` trên đường cha thứ nhất của `main`:

```
python3 <plugin>/presets/_core/team/tools/autonomy.py --root <kho> --policy <bản chính sách> \
  --base m^1 --head m^2
```

Bản chính sách là mẫu `governance/autonomy.yaml.tmpl` của `origin/main`, chỉ đổi danh sách `high` và
khoá `test_deletions_raise_to`. «Cần người» là pull request ra hạng `medium` hay `high`. Ghi cả giờ ở
hai mốc: `git log --since=2026-11-10` lấy giờ lúc chạy, nên số pull request lệch theo giờ chạy.

Các script của lượt đo này nằm ở thư mục tạm của phiên và không còn sau phiên. Người dựng viết lại một
script nhỏ cho phép đo (đầu vào: đường dẫn một kho, một tệp chính sách), đặt ở chỗ họ chọn trong kho
này; nó không thuộc bộ kiểm, vì bộ kiểm không có lịch sử của `onehub-inventory` (phiên chốt).

Giới hạn: một kho, một chủ, ba tuần rưỡi. Kho ấy chưa có `autonomy-gate.yml` (bản repo-setup của nó cũ
hơn), nên đây là số của mẫu nếu kho ấy nâng bản, không phải số kho ấy đang chịu.

### 2.2. Bốn bản chính sách trên cùng lịch sử

| # | Bản chính sách | `high` | `medium` | Cần người |
| --- | --- | --- | --- | --- |
| Q0 | Mẫu của `origin/main` hôm nay (sau #116) | 35 | 60 | 95 (63%) |
| Q1 | Q0, tắt luật test | 35 | 0 | 35 (23%) |
| Q2 | Sau nhịp 1 của trang này: Q1, và `**/.claude/**` thu về `**/.claude/settings*` | 27 | 0 | 27 (18%) |
| Q3 | Sau nhịp 2, nếu `**/.claude/settings*` và `**/.mcp.json` rời `high` | 22 | 0 | 22 (15%) |

Ba điều đọc được:

- **Luật test là 60 trên 95 lượt gọi người.** #116 đã gỡ `tools/**`, `.github/**`, `mk/**` và
  `Makefile` khỏi `high`; việc ấy làm lộ ra luật test, vốn bị `high` che.
- **Trong 27 pull request còn lại ở Q2:** luật bớt check gọi người ở 15 (mục 2.7), `.claude/settings.json`
  ở 11, phần còn lại là `AGENTS.md`, `governance/`, `.github/CODEOWNERS` và bảy công cụ giữ hạng.
- **5 pull request là `high` chỉ vì `.claude/settings.json`**: đó là khoảng cách giữa Q2 và Q3. Chủ kho
  chốt giữ ở nhịp 2 (mục 5.1), nên Q3 không dựng và con số dừng ở 27.

Bản chủ kho duyệt ghi 112 pull request cần người cho «mẫu hiện tại». Đó là mẫu trước #116; số của mẫu
hôm nay là 95.

`onehub-inventory` đã tự thu `high` về ba mẫu ngày 2026-12-01 (`governance/**`, `.claude/settings*`,
`.github/workflows/**`). Với chính sách của chính nó và công cụ trước #116, kho ấy có 90 trên 151 pull
request cần người (25 `high`, 65 `medium`); tắt luật test thì còn 25.

### 2.3. Luật test: 65 lần báo, không lần nào là nới thật

Luật hiện tại (`tools/autonomy.py`, hàm `classify`) chỉ xét tệp khớp danh sách `low` của chính sách
(`tests/**`, `**/*.test.ts`, `**/*.spec.ts`, `**/test_*.py`…). Trong các tệp ấy, một tệp khớp
`TEST_PATH` có **một dòng bị xoá**, bị xoá cả tệp, hay thêm một dòng khớp `TEST_DISABLED`, thì lên
`test_deletions_raise_to` (mặc định `medium`). Một tệp test nằm ngoài danh sách `low` thì theo hạng mặc
định và không bao giờ bị nâng.

Phép kiểm dưới đây làm trên 65 pull request `medium` của lượt đo đầu (chính sách của chính kho ấy, công
cụ trước #116). Lượt đo lại ở mục 2.2 ra 60; phiên chưa kiểm lại từng cái trong 60. Ba dấu hiệu:

| Dấu hiệu | Số pull request |
| --- | --- |
| Xoá một tệp test | 0 |
| Số ca test giảm (đếm `it(`, `test(`, `describe(`, `def test_` thêm và bớt) | 0. Tổng: thêm 2.641, bớt 102 |
| Thêm một dòng khớp `skip`/`only` | 37, tất cả là `test.skip(<điều kiện>, "<lý do>")` của Playwright: chọn bề rộng màn hình để chạy |

Dòng thứ ba cho thấy `TEST_DISABLED` cũng báo sai: `\.skip\b` khớp cả lời gọi có điều kiện. Giới hạn của
phép kiểm: nó không đọc nghĩa từng assertion.

Trên `main` của kho ấy không có lần revert nào trong cùng khoảng.

### 2.4. Hạng `medium` và `high` ở kho một chủ chỉ giữ bằng lời

Mục «Chỗ còn hở» của nguyên tắc đã ghi: GitHub không phân biệt chủ kho với agent dùng chung danh tính,
nên luật nhánh không đòi code owner; thứ giữ một pull request `medium` hay `high` là job `autonomy` tắt
tự gộp, và câu «đừng tự gộp» trong `AGENTS.md`.

Hệ quả: lớp này không chặn được đúng thứ nó nghi. Một model không tuân thủ chạy `gh pr merge` là qua.
Một model tuân thủ thì không cần nó. Thứ nó tạo ra chắc chắn là lượt người bấm gộp, và lượt bấm ấy
không phải lưới đỡ (nguồn của nguyên tắc: 12 trên 22 hồ sơ đã ký vẫn đỏ khi kiểm chéo).

### 2.5. Câu «đừng tự gộp» trái với lệnh gộp của kit

Bốn chỗ trong thứ plugin sinh ra nói cùng một điều:

| Chỗ | Câu |
| --- | --- |
| `presets/_core/team/+AGENTS.md/55-autonomy.md`, mục «Do not merge…» | «a `medium` or `high` merge is a person's decision» |
| cùng tệp, mục về `.github/workflows/` và `governance/` | «draft it in a pull request of its own […] and never merge it yourself» |
| cùng tệp, mục về tự gộp | «Where the policy says `auto_merge: false`, turn nothing on: a person presses merge» |
| `presets/_core/team/dot.claude/skills/autonomy-change/SKILL.md`, dòng 104 | «Never merge it and never turn on auto-merge for it» |

Kit có «lời gộp»: người gõ «gộp: khi CI xanh» trong cùng câu ký Cổng Bằng chứng, lệnh ký chép câu ấy
vào sổ cùng commit với chữ ký, rồi `dieu-phoi.mjs gop <số PR> --theo-loi` đọc lại câu ấy trên đầu nhánh
và gộp (delivery-loop, `CONTEXT.md`, mục «Lời gộp»; ADR 0029). Người đã quyết, bằng lời có ghi lại.

Với một pull request bị giữ, phiên có hai lời dặn trái nhau. Nó hoặc dừng lại hỏi (thêm một lượt gọi
người), hoặc làm theo kit và trái `AGENTS.md`. Luật 3 của nguyên tắc nói chỉ vòng làm việc quyết khi
nào cần người; các câu trên không nhận quyết định mà vòng ấy đã ghi.

### 2.6. `.claude/settings.json` đổi vì điều gì

11 pull request của kho ấy đổi `.claude/settings.json`:

| Thay đổi | Số pull request |
| --- | --- |
| Đổi `ref` của plugin kit (nâng bản kit) | 5 |
| Bật, tắt hay khai một plugin | 4 |
| Thêm hook `SessionStart` (nâng repo-setup) | 1 |
| Sửa danh sách `ask` | 1 |

Cả 11 là việc chủ kho ra lệnh («nâng kit lên 3.5.0»). Quyết định có ở lúc ra lệnh; lượt bấm gộp là lần
thứ hai cho cùng quyết định.

### 2.7. Luật bớt check (dựng ở #116) gọi người ở 15 pull request

`rules.ci_guard_removals_raise_to: high` nâng một pull request khi một workflow hay `make check` chạy
ít đi. Luật đọc chữ: một dòng của job bị bỏ **hay bị đổi** đều tính, trừ phiên bản của một action. Đọc
cả 15 lần:

| Thay đổi | Số pull request | Có bớt thứ check chạy không |
| --- | --- | --- |
| Đổi `KIT_TAG: vX` thành `vY` trong `ci.yml` (nâng bản kit) | 6 | Không |
| Lượt nâng repo-setup viết lại workflow | 3 | Không: thêm nhiều hơn bớt |
| Tăng `timeout-minutes` từ 40 lên 60 | 1 | Không |
| Thu hẹp thật: thêm `if:` cho một job, bỏ một `needs`, cho tầng nặng bỏ qua thêm đường dẫn | 5 | Có |

8 trong 15 là `high` chỉ vì luật này. Cả 15 đều do chủ kho ra lệnh. Luật bắt được đủ 5 lần thu hẹp
thật, và báo thêm 10 lần không phải là bớt. Trang này không sửa luật ấy. Điều 9 của mục 10 đã sửa
ngày 2026-12-05 (trang 2026-12-05-ci-rule-pins-and-time-limits-design.md): một giá trị ghim mới và
một `timeout-minutes` dài hơn thôi bị báo. Đo lại trên cùng 150 lần gộp: 27 lần bị giữ còn 24, lý do
«bớt check» từ 15 lần còn 9; năm lần thu hẹp thật vẫn bị báo.

## 3. Năm loại chỗ gọi người

| Loại | Gồm | Máy đã thấy gì | Đề nghị |
| --- | --- | --- | --- |
| 1. Đoán theo tên đường dẫn | Phần `**/.claude/**` không phải cấu hình (`skills/`, `rules/`, `commands/`, `agents/`). Các mẫu khác của loại này (`tools/**`, `tsconfig*.json`, `**/conftest.py`…) đã rời `high` ở #116 | Không gì: chỉ biết tệp nằm ở đâu | Tắt: theo hạng mặc định |
| 2. Bộ phát hiện báo sai | `test_deletions_raise_to: medium`; và một phần của luật bớt check (2.7) | Một dòng bị xoá trong tệp test; một dòng của job bị đổi | Luật test: tắt mặc định, thu hẹp bộ phát hiện cho ai bật. Luật bớt check: điều 9, chưa quyết |
| 3. Ai quyết việc gộp, và thứ chấm hạng | `governance/**`; `.github/CODEOWNERS`; `.github/workflows/autonomy-gate.yml`, `.github/workflows/pr-pipeline.yml`; `tools/autonomy.py`, `tools/repo_ontology.py`, `tools/ci_verdict.py`, `tools/ci_inputs.py`, `tools/github_setup.py`, `tools/github_check.py`, `tools/outside.py` | Tệp chính là luật | Giữ `high`, như #116 đã dựng |
| 4. Máy thấy một rào bị bớt | `agent:` nới ra; thứ `check` chạy bị bớt (#116) | So từng thứ với chính nó ở nhánh gốc | Giữ |
| 5. Quyền của máy trong Claude Code | `**/.claude/settings*`, `**/.mcp.json` | Không gì | Giữ `high` (chủ kho chốt ngày 2026-12-04, mục 5.1): ở phần lớn thay đổi Claude Code không hỏi người |

Loại 3 phải ở lại vì một lý do của chính hướng «người vào bằng cấu hình»: chủ kho siết bằng cách sửa
`governance/autonomy.yaml`. Nếu tệp ấy không phải `high`, máy tự gỡ được chỗ siết. #116 giữ bảy công cụ,
không phải bốn như bản chủ kho duyệt ghi: ba công cụ thêm (`github_setup.py`, `github_check.py`,
`outside.py`) đặt luật nhánh và chạy bản trong cây làm việc. Trang này giữ nguyên bảy (phiên chốt): chúng
gọi người ở 6 pull request, và gỡ chúng là mở lại một điều #116 vừa đóng.

`**/AGENTS.md`, `**/CLAUDE.md` và G3b (`.coveragerc`, `.pre-commit-config.yaml`, `.gitleaks*`) giữ
`high` như bản 01/12 đã chốt.

## 4. Các cách đã cân

| | A. Chỉ đổi mẫu chính sách | B. Ba nhịp, kèm câu gộp | C. Bỏ hẳn hạng |
| --- | --- | --- | --- |
| Làm gì | Sửa `autonomy.yaml.tmpl`: `test_deletions_raise_to: low`, bỏ `**/.claude/**` và `**/.mcp.json` khỏi `high` | Nhịp 1: tắt luật test, thu `**/.claude/**` về phần cấu hình, sửa câu gộp. Nhịp 2: kiểm Claude Code, rồi quyết loại 5. Nhịp 3: thu hẹp bộ phát hiện test | Xoá `medium` và `high`, bỏ job `autonomy` |
| Người bị gọi (mục 2.2) | 22 | 27 sau nhịp 1; 22 đến 27 sau nhịp 2 | 0 |
| Mã phải viết | Gần như không | Bộ phát hiện test hẹp | Xoá nhiều |
| Mất gì | Quyền của máy rời `high` khi chưa ai kiểm Claude Code có hỏi người không. Câu gộp vẫn trái kit. Ai bật lại luật test nhận toàn báo sai | Chậm hơn A hai nhịp | Người chuyên nghiệp mất chỗ siết (trái lời chủ kho ngày 01/12); kho nhiều người quyết mất code owner |

**Khuyến nghị: B.** A nhanh nhưng bỏ lại đúng chỗ đang làm chủ kho khó chịu nhất khi dùng kit (câu gộp),
và gỡ quyền của máy khỏi `high` trước khi có kết quả kiểm. C trái hướng «cấu hình để siết» và bảng
«Không làm» của bản 01/12.

## 5. Thiết kế

Đường dẫn tính từ `plugins/repo-setup/`.

### 5.1. Danh sách `high` của mẫu

`presets/_core/team/governance/autonomy.yaml.tmpl`, sau nhịp 1. So với `origin/main`, chỉ một dòng đổi:
`**/.claude/**` thành `**/.claude/settings*`.

```yaml
high:
  - "governance/**"
  - "**/.claude/settings*"
  - "**/.mcp.json"
  - "**/AGENTS.md"
  - "**/CLAUDE.md"
  - ".github/CODEOWNERS"
  - ".github/workflows/autonomy-gate.yml"
  - ".github/workflows/pr-pipeline.yml" # with agent workflows
  - "tools/autonomy.py"
  - "tools/repo_ontology.py"
  - "tools/ci_verdict.py"
  - "tools/ci_inputs.py"
  - "tools/github_setup.py"
  - "tools/github_check.py"
  - "tools/outside.py"
  - ".coveragerc"
  - ".pre-commit-config.yaml"
  - ".gitleaks*"
```

Ở nhịp 2, hai dòng `**/.claude/settings*` và `**/.mcp.json` ở lại hay rời đi theo kết quả phép kiểm
dưới đây. `.github/CODEOWNERS.tmpl` đổi cùng dòng, để khớp với thứ `make codeowners` sinh ra.

**Loại 5: phép kiểm trước khi quyết.** Lý do đề nghị cho `.claude/settings*` và `.mcp.json` rời `high`
là luật 7 của nguyên tắc: câu «máy được làm gì trong phiên» là của Claude Code, và hạng `high` ở đây
trả lời lại câu ấy. Lý do ấy chỉ đứng được ở những chỗ Claude Code thật sự hỏi người. Phiên viết trang
này chưa kiểm điều đó trên bản Claude Code hiện tại. Người dựng kiểm trên một kho thử **mà máy đã tin
thư mục từ trước**, đổi tệp qua một lần gộp rồi mở phiên mới, và ghi kết quả vào bảng này:

| Thay đổi đến qua một lần gộp | Claude Code có hỏi người trước khi nó có hiệu lực không | Căn cứ |
| --- | --- | --- |
| Thêm một máy chủ vào `.mcp.json` | Có | Trang `mcp`: phiên tương tác hỏi trước khi dùng máy chủ của `.mcp.json` |
| Đổi lệnh của một máy chủ MCP đã được chấp nhận | Không rõ | Từ 2.1.323 việc chấp nhận gắn theo đúng tên máy chủ; tài liệu không nói có hỏi lại khi lệnh đổi |
| Bật một plugin, khai một marketplace mới | Không | Trang `plugins/loading`: marketplace mới khai được tải về ngầm rồi plugin được nạp lại; plugin khai bằng đường dẫn tương đối trong một marketplace git nạp được mà không cần cài (`/reload-plugins`). Chỉ plugin có nguồn ngoài mới chờ người cài |
| Đổi `ref` của một plugin đã cài | Không | Trang `plugins/loading`: marketplace được tải lại từ nguồn mới. Plugin đã cài chỉ tự cập nhật khi auto-update bật (mặc định tắt với marketplace bên ngoài), nhưng chính tệp này đặt được `autoUpdate` |
| Thêm hay đổi một hook | Không | Trang `hooks`: có hiệu lực ngay; `/hooks` chỉ để xem |
| Thêm một mục vào `permissions.allow` | Không | Trang `permissions`: chỉ hỏi ở hộp tin thư mục lần đầu |
| Gỡ một mục khỏi `permissions.deny` | Không | Trang `permissions` và `settings`: có hiệu lực ngay |

**Bảng điền ngày 2026-12-04 từ tài liệu, không từ kho thử.** Nguồn là tài liệu chính thức của Claude Code
(`code.claude.com/docs/en/`: `mcp`, `plugins/loading`, `plugins/install`, `hooks`, `permissions`,
`settings`) và nhật ký thay đổi của nó, đọc ở bản 2.1.332. Phép kiểm trên kho thử mà đoạn trên đòi chưa
chạy: nó cần người mở phiên và bấm hộp tin thư mục. Chủ kho chốt giữ, là chiều không cần phép kiểm ấy;
muốn cho một phần rời `high` thì phải chạy nó trước.

Ba điều thấy thêm khi kiểm, ngoài bảy hàng:

- **Một khoá trong chính tệp này gỡ được hàng duy nhất trả lời «có».** `enableAllProjectMcpServers` hay
  `enabledMcpjsonServers` trong `.claude/settings.json` chấp nhận máy chủ của `.mcp.json` mà không hỏi.
- **Tắt một plugin không phải lúc nào cũng làm máy yếu đi.** Cổng bằng chứng của kit là một hook
  `PreToolUse` của plugin `acceptance-gate`, và plugin `dispatch` có hook chặn của nó. Một pull request
  đặt `"acceptance-gate@delivery-loop": false` gỡ cổng ấy.
- **Trên máy của chủ kho, một plugin chỉ được bật ở cấu hình của kho đã về bộ đệm mà không có dòng cài
  nào.** `design-assembly` (bật ở `onehub-inventory` #163) có ở `~/.claude/plugins/cache/`, không có trong
  `installed_plugins.json`, và không cấu hình riêng nào của người bật nó. Cả ba marketplace của kho ấy
  (`delivery-loop`, `design-assembly`, `knowledge-work-plugins`) khai plugin bằng đường dẫn tương đối.
  Chưa chứng minh được hook của nó đã chạy.

Năm pull request của khoảng cách Q2 và Q3 (`onehub-inventory`): #109 đổi `ref` của kit; #163 và #168 khai
một marketplace mới và bật plugin của nó; #91 tắt sáu plugin của marketplace cũ; #7 sửa danh sách `ask`.

Chủ kho quyết điều 2 của mục 10 khi bảng đã điền. Luật đề nghị để đọc bảng:

- hàng nào trả lời «có» thì thay đổi ấy không cần hạng `high`;
- hàng nào trả lời «không» là một thay đổi về quyền mà không ai được hỏi: nó nâng pull request lên
  `high`, bằng một tín hiệu so tệp với chính nó ở nhánh gốc. Nếu số hàng «không» nhiều tới mức tín hiệu
  phải đọc gần hết tệp, giữ nguyên mẫu đường dẫn ở `high` (bản Q2, 27 pull request);
- hàng «gỡ một mục `permissions.deny`» nâng lên `high` dù kết quả thế nào: các dòng chặn đọc khoá nằm ở
  đó.

**Chủ kho chốt ngày 2026-12-04: giữ `**/.claude/settings*` và `**/.mcp.json` ở `high`** (lời chủ kho:
«Giữ ở high»). Đọc theo luật trên: năm trên bảy hàng là «không», và tín hiệu muốn bắt riêng từng loại sẽ
phải đọc gần hết tệp (hook, `permissions`, plugin, marketplace, các khoá chấp nhận MCP), nên mẫu đường dẫn
ở lại. Mẫu, `CODEOWNERS.tmpl` và thẻ tự chủ không đổi; nhịp 2 không có mã.

Một hướng hẹp đã cân rồi bỏ: giữ mẫu ở `high` nhưng hạ pull request chỉ tắt plugin, hay chỉ khai một
marketplace mới và bật plugin của nó (27 xuống 24). Hai điều thấy thêm ở trên bác nó: tắt plugin gỡ được
cổng của kit, và plugin bật ở cấu hình của kho về máy mà không qua bước người cài.

Đứng từ North Star của kit: người ra quyết định ở ít khoảnh khắc thật, và thứ còn lại phải có đường đảo
rẻ. Thay đổi ở hai tệp này đổi quyền của máy mà Claude Code không hỏi ai, và một khoá đã lộ hay một cổng
đã tắt không có đường đảo rẻ. Hạng `high` ở đây vì thế là lần hỏi duy nhất, không phải lần thứ hai. Cái
giá: 5 trên 150 pull request, mỗi lần một lời gộp trong phiên (5.3).

### 5.2. Luật test

- **Mặc định:** mẫu ghi `test_deletions_raise_to: low`, và `TEST_RAISE_TIER` trong `tools/autonomy.py`
  thành `low`. Khoá ở lại làm công tắc: `medium` hay `high` bật luật.
- **Câu trong `AGENTS.md`.** Mục cuối của `55-autonomy.md` hiện gộp hai luật dưới một dấu
  `kept: autonomy-gate`: «Never delete or weaken a test to get green» và «never loosen an `agent:`
  setting». Tách thành hai mục: mục test mang `kept: word` (khi luật tắt, không máy nào giữ nó; luật
  10), mục `agent:` giữ `kept: autonomy-gate`.
- **Bộ phát hiện, cho kho bật luật** (nhịp 3). Phạm vi như hiện nay: tệp khớp danh sách `low` và
  `TEST_PATH`. So từng tệp với chính nó ở điểm rẽ nhánh. Nâng hạng khi:
  - tệp bị xoá và không tệp test nào trong cùng thay đổi mang nội dung của nó đi (một lần đổi tên hay
    chuyển thư mục không phải xoá);
  - số khai báo ca test trong tệp giảm;
  - một dòng thêm vào tắt test **không điều kiện**: `describe.skip(`, `it.skip("tên"`, `test.only(`,
    `xit(`, `@pytest.mark.skip`, `@pytest.mark.xfail`, `unittest.skip`, `collect_ignore`.

  Không nâng hạng khi: sửa hay xoá dòng mà số ca không giảm; và `test.skip(<biểu thức>, "<lý do>")`,
  tức lời gọi mà đối số đầu không phải chuỗi, ví dụ `test.skip(test.info().project.name !== "360",
  "the phone width of the record")`.

  Cách nhận ra một khai báo ca test trong mỗi ngôn ngữ để người dựng chọn. Ca mẫu của bài kiểm do
  người dựng tự viết theo các dạng ở mục 2.3; không chép tệp của `onehub-inventory` vào kho này (phiên
  chốt).

### 5.3. Các câu gộp nhận lời người mà vòng làm việc đã ghi

Bốn chỗ ở mục 2.5 đổi cùng một ý. Dưới đây là ý, không phải chữ cuối cùng; mẫu viết bằng tiếng Anh.

- **Luật chung** (thay «Do not merge a pull request yourself […]»): không tự mình gộp, hay bật lại tự
  gộp cho, một pull request mà cổng đã giữ lại: đó là quyết định của một người. Lời của người là quyết
  định ấy, dù họ nói với phiên hay vòng làm việc đang dẫn phiên đã ghi lại (một chữ ký có vế nói gộp):
  khi có lời ấy cho đúng pull request này, gộp bằng cách gộp của kho. Chưa có lời ấy thì ghi trong pull
  request điều người phải quyết, và làm việc khác.
- **Pull request đổi luật chơi** (`.github/workflows/`, `governance/`; cả dòng 104 của kỹ năng
  `autonomy-change`): vẫn là pull request riêng, không lẫn thứ khác. «Never merge it yourself» thành
  cùng luật chung ở trên: gộp khi người đã nói gộp cho đúng pull request ấy. Đây là điều 8 của mục 10.
- **`auto_merge: false`:** «a person presses merge» thành «việc gộp chờ lời của một người, theo cùng
  cách».
- **Agent chạy trên GitHub không đổi.** Câu «never merge it» trong prompt của `agent-implement.yml` và
  `agent-ci-fix.yml` ở lại nguyên: ở đó không có người trong phiên, và lời đến qua issue hay bình luận
  có thể là của người ngoài (phiên chốt).

Điều không đổi:

- **Tường vẫn là tường.** Ở kho có từ hai người quyết, luật nhánh vẫn đòi code owner duyệt; lời trong
  phiên không vượt được nó.
- **Không thêm điểm dừng.** Câu mới không bảo máy hỏi; nó nói khi nào máy được gộp.
- **Dấu vẫn là `kept: word`**, như hiện nay.

Lời của người phải nói về đúng pull request này, sau khi pull request đã nêu hàng của thẻ tự chủ gây ra
việc giữ (`+AGENTS.md/50-autonomy-card.md` đã dặn điều này). Một chữ ký cho tính năng, đặt trước khi
pull request có thêm thay đổi ở `governance/`, không phải lời cho thay đổi ấy: vòng làm việc lo việc
chữ ký cũ so với mã (kit: bằng chứng ghim commit).

[Hợp đồng mối nối](../../seam-contracts.md) thêm một dòng: lệnh gộp của vòng làm việc, chạy theo lời
người đã ghi, là quyết định của người theo nghĩa của `AGENTS.md`.

### 5.4. Thẻ tự chủ và kỹ năng đổi mức tự chủ

- `tools/autonomy_card.py`: dòng của luật test đã tự chuyển sang phần «máy tự làm» khi hạng là `low`
  (`_policy_pairs` và `_person_switch`); không cần mã mới cho nó. Điều phải thêm: `make autonomy` in,
  cho các đường dẫn vừa rời `high`, một dòng «To have a person here» với công tắc «thêm mẫu vào
  `high`». In một dòng chung hay mỗi nhóm một dòng để người dựng chọn.
- `.claude/skills/autonomy-change/SKILL.md`: bảng lời nói thường thêm hai hàng theo chiều siết: «sửa
  test phải chờ một người», «đổi cấu hình của Claude phải chờ một người».

### 5.5. Trang nguyên tắc

`docs/setup-principles.md`, cùng pull request với mã giữ luật:

- **Bảng «Người xuất hiện ở đâu»:** hàng «Máy thấy rào bị nới» bỏ chữ «test bị bỏ» và thêm «thứ `check`
  chạy bị bớt» (#116 đã dựng luật ấy mà chưa ghi vào hàng này). Hàng «Chủ kho đã cấu hình thêm» thêm
  «luật test». Phần của loại 5 đổi ở nhịp 2, theo kết quả phép kiểm.
- **Bảng «Luật nằm ở đâu trong mã»:** hàng luật 3 thêm câu gộp mới; hàng luật 5 ghi luật test tắt mặc
  định.
- **«Chỗ còn hở»:** thêm «một test bị nới không gọi ai lúc gộp; thứ bắt nó là bằng chứng của vòng làm
  việc và hai số đối trọng». Câu «một `conftest.py` tắt bài test vẫn bị luật test nâng lên» thành «chỉ
  khi chủ kho bật luật test». Mục về hạng `medium` «vì bỏ một bài test» đổi ví dụ.

## 6. Khi nâng bản

- **Kho chưa sửa danh sách `high` và khoá luật test:** lượt nâng đổi cả hai (như phép đo ở mục 2.4 của
  bản 01/12). Pull request nâng bản đổi `governance/`, nên là `high`: chủ kho gộp nó là quyết.
- **Kho đã tự sửa:** gộp ba chiều; trùng dòng thì đánh dấu xung đột, chủ kho chọn. `onehub-inventory`
  thuộc ca này.
- **Lượt nâng nói ra**, mỗi thứ một dòng riêng như bản 01/12 đã làm cho `default`: những đường dẫn nào
  thôi gọi người, luật test tắt, và dòng cần sửa để giữ như cũ.
- **`AGENTS.md`:** các câu gộp đổi ở lượt nâng như mọi mảnh `+AGENTS.md`.
- Mỗi pull request ở mục 8 ghi «What breaks on upgrade» của nó dưới `## Unreleased` của `CHANGELOG.md`.

## 7. Bài kiểm phải đổi

Mỗi mục được viết lại thành bài đỏ trước khi sửa mã. Tính trên `origin/main` tại `2a42e46`.

| Mục và tệp | Hiện khẳng định | Sau khi đổi |
| --- | --- | --- |
| 17, `tests/run.sh` (`expect_tier`) | «test moved with a line removed», «describe.skip added», «pytest skip marker added», «conftest.py added» ra `medium`; «nested .mcp.json» ra `high` | Nhịp 1: bốn ca ấy ra `low` với chính sách mặc định, và ra `medium` với một chính sách ghi `test_deletions_raise_to: medium`. Ca `.mcp.json` theo nhịp 2. Nhịp 3: thêm các dạng của 5.2, và ca Playwright có điều kiện ra `low` |
| 43a, `tests/run.sh` | `governance/autonomy.yaml`, `autonomy-gate.yml`, `.claude/settings.json`, `tools/autonomy.py`, `tools/github_setup.py`, `AGENTS.md` là `high` | Nhịp 1: giữ; thêm `.claude/skills/x/SKILL.md` và `.claude/rules/x.md` ra `low`. Nhịp 2: `.claude/settings.json` theo kết quả |
| 68a, `tests/narrow_high.sh` | danh sách `high` có `**/.claude/**` | có `**/.claude/settings*`, không còn `**/.claude/**` |
| 43g, `tests/run.sh` | lời dặn sinh ra không thêm điểm dừng | giữ; áp cho các câu gộp mới |
| 43k, `tests/run.sh` | mỗi luật có một hàng trong bảng | giữ; bảng đổi theo 5.5 |
| 50m và 50n, `tests/rule_kinds.sh` | mỗi mục của `AGENTS.md` có một loại, mỗi máy có bài kiểm gắn nhãn | mục test tách ra mang `kept: word`; mục `agent:` giữ `kept: autonomy-gate`. Nhãn `# rule-check: autonomy-gate` ở ca «describe.skip added» của mục 17 bỏ đi; 43a và 43d vẫn mang nhãn ấy |
| `rule-checks.toml`, `[checks.autonomy-gate]` | `catches` bắt đầu bằng «a deleted or weakened test» | bỏ vế test; thêm vế «CI hay `make check` chạy ít đi» |
| `tests/autonomy_card.sh` | một test bị xoá ra hàng «a guard was loosened» với chính sách mặc định | ra hàng ấy với chính sách bật luật; với mặc định thì không có hàng |
| `tests/core_automerge.sh`, mục 64d | `AGENTS.md` có chuỗi «Do not merge a pull request yourself» | chuỗi của câu mới |
| `tests/autonomy_change.sh`, mục 53b | `AGENTS.md` có chuỗi «never merge it yourself» | chuỗi của câu mới |
| `tests/tighten_keys.sh` | thẻ in «To have a person here: default: medium» | giữ; thêm dòng cho luật test và cho `.claude/` ngoài phần cấu hình (5.4) |
| mới | | một thay đổi mẫu của vòng tính năng (sửa `src/`, sửa một dòng test, thêm một tệp trong `tools/`, thêm một tệp `.claude/skills/`) ra `low` với chính sách mặc định |
| mới (nhịp 2) | | mỗi hàng «không» của bảng ở 5.1 một ca nâng hạng, và ca «gỡ một mục deny ra `high`, thêm một mục thì không» |
| mới | | lượt nâng: ba ca A, B, C của bản 01/12 cho dòng `**/.claude/**` và khoá luật test, và các dòng báo |

## 8. Thứ tự làm

Mỗi nhịp một pull request trở lên; nhịp sau không cần nhịp trước. Việc «máy thấy bớt check», nhịp 3 của
bản chủ kho duyệt, đã có ở #116 và không còn là một nhịp.

1. **Nhịp 1: tắt thứ không cần máy mới.** `test_deletions_raise_to: low`; `**/.claude/**` thu về
   `**/.claude/settings*`; các câu gộp (5.3) và dòng hợp đồng mối nối; thẻ và kỹ năng (5.4); trang
   nguyên tắc (5.5); lượt nâng (mục 6). Dự kiến trên lịch sử của mục 2.1: từ 95 xuống 27 pull request
   cần người.
2. **Nhịp 2: loại 5.** Điền bảng ở 5.1, chủ kho quyết điều 2, rồi dựng theo luật đọc bảng. Dự kiến: 22
   nếu cả hai mẫu rời `high`. **Kết quả (2026-12-04):** bảng đã điền từ tài liệu, chủ kho chốt giữ cả
   hai mẫu ở `high`. Không có gì để dựng; con số ở lại 27.
3. **Nhịp 3: bộ phát hiện test hẹp** (5.2), cho kho bật luật. Làm sau cùng; không nhịp nào cần nó.
   Kế hoạch: [2026-12-05-person-calls-off-step-3.md](../plans/2026-12-05-person-calls-off-step-3.md).

Sau mỗi nhịp, chạy lại phép đo của mục 2.1 và ghi số vào trang này. Kế hoạch dựng nhịp 1:
[2026-12-04-person-calls-off-step-1.md](../plans/2026-12-04-person-calls-off-step-1.md).

**Số đo sau nhịp 1** (ngày 2026-12-04, nhánh `feat/person-calls-off-step-1`): `tests/replay_tiers.py`
chạy 150 pull request của mục 2.1 qua mẫu của nhánh này (hai chỗ giữ chỗ thay bằng giá trị bất kỳ, không
đổi hạng). Kết quả: 27 pull request cần người, cả 27 ở hạng `high`; 123 `low`; 0 `medium`; 0 không đọc
được. Đúng con số dự kiến (27 trên 150). Lý do nâng: 19 pull request vì đường dẫn được giữ, 15 vì CI hay
`make check` chạy bị bớt (một pull request có thể có cả hai).

**Số đo sau nhịp 3** (ngày 2026-12-05, nhánh `feat/person-calls-off-step-3`): cùng 150 pull request
của mục 2.1, ba lượt `tests/replay_tiers.py`.

| Lượt | Chính sách | Bộ phát hiện | Cần người | Vì luật test |
| --- | --- | --- | --- | --- |
| A | mẫu của nhánh, luật tắt | nhánh này | 27 (27 `high`) | 0 |
| B | luật bật `medium` | `origin/main` (đọc dòng) | 90 (27 `high`, 63 `medium`) | 63 |
| C | luật bật `medium` | nhánh này (đếm ca) | 28 (27 `high`, 1 `medium`) | 1 |

Lượt A đúng con số sau nhịp 1: kho chưa bật luật không thấy gì khác. Ở lượt C, bộ phát hiện nâng tệp
test ở hai pull request:

- #40 (`medium`) tách `tests/e2e/screens/screens.spec.ts` (10 dòng khai báo) sang hai tệp mới (7 và 1
  dòng). Git không ghép một lần tách thành đổi tên, nên tệp nguồn tính là mất ca. Đếm theo dòng, tổng
  giảm từ 10 xuống 8; máy không biết đó là bớt test hay gộp hai khối `describe`. Đây là chỗ hở «ca
  chuyển sang tệp khác» của 5.2.
- #1 (đã `high` vì đường dẫn được giữ) xoá `tests/greet.test.ts` cùng `src/greet.ts`: xoá thật.

Lượt B ra 63, không phải 60 như mục 2.2: mục ấy đo bằng chính sách của chính kho, lượt này bằng mẫu.

## 9. Chỗ còn hở và cái giá

- **Một test bị nới thật không dừng ở đâu lúc gộp.** Thứ bắt nó là bằng chứng của vòng làm việc (ở
  máy, trước pull request) và hai số đối trọng. Mọi thay đổi vào nhánh chính revert được; việc khó đảo
  đã có cổng `production`.
- **Hai số đối trọng khó đọc.** Ngày 2026-12-04, `python3 tools/sdlc_metrics.py --days 14` trên
  `onehub-inventory` chạy hơn hai phút, hết hạn mức API của GitHub ở lượt thứ hai, và không đọc được
  «đỏ sau gộp»; dòng «Autonomy tier mix (merged)» ghi `unknown: 76`. Đối trọng đứng thay lượt bấm gộp,
  nên một đối trọng không đọc được là chỗ hở thật. Trang này không sửa nó (mục 11).
- **Loại 5 chưa có kết quả kiểm** (5.1). Tới khi có, hai mẫu ấy ở lại `high`.
- **Luật bớt check báo 10 lần không phải là bớt, trên 15** (2.7). Sau nhịp 1 nó là lý do gọi người lớn
  nhất còn lại. Mỗi lần nâng bản kit gọi chủ kho vì dòng `KIT_TAG`. Trang này không sửa; điều 9 của mục
  10, đã dựng ngày 2026-12-05: hai loại báo sai ấy (giá trị ghim, giới hạn giờ được nới) thôi gọi người.
- **Lời trong phiên là lời.** Các câu gộp mới (5.3) giữ bằng lời, như câu cũ. Chúng không yếu hơn: ở
  kho một chủ câu cũ cũng không có tường (2.4).
- **Nội dung lạ chen lệnh.** Kho bật `github-agents` và cho agent đọc issue hay bình luận của người
  ngoài thì có một nguồn lệnh không phải chủ kho. Trang này giữ nguyên câu «never merge» cho các agent
  ấy và không thêm rào nào; khoá `review: agent` và `auto_merge: false` là hai công tắc đã có.
- **Phép đo là một kho.** Số ở mục 2.2 không nói gì về một kho nhiều người quyết.

## 10. Điều chủ kho quyết

Chủ kho chốt cả tám điều theo khuyến nghị ngày 2026-12-04 (lời chủ kho: «Chốt theo khuyến nghị»). Điều 2
khi ấy còn mở, chờ bảng ở 5.1. Bảng điền xong cùng ngày, và chủ kho chốt điều 2: `**/.claude/settings*`
và `**/.mcp.json` ở lại `high` (lời chủ kho: «Giữ ở high»; lý do ở 5.1).

| # | Câu hỏi | Khuyến nghị | Lý do |
| --- | --- | --- | --- |
| 1 | Bỏ «test bị bỏ» khỏi hàng «Máy thấy rào bị nới» của bảng người, tức luật test tắt mặc định | Có | 65 lần báo, 0 lần đúng (2.3). Bật lại bằng một dòng |
| 2 | `**/.claude/settings*` và `**/.mcp.json` rời `high` (đổi nhóm G1 của bản 01/12) | Quyết sau khi bảng ở 5.1 đã điền; khuyến nghị theo luật đọc bảng ở đó. **Đã chốt 2026-12-04: không, giữ `high`** | Luật 7 chỉ đứng được ở chỗ Claude Code thật sự hỏi người. 11 pull request, đều do chủ kho ra lệnh (2.6) |
| 3 | `tools/**` (trừ các tệp cổng), nhóm G3a, và `.claude/` ngoài phần cấu hình rời `high` ngay ở nhịp 1. #116 đã làm hai phần đầu, và giữ bảy công cụ thay vì bốn; còn lại phần `.claude/` | Có | Bản 01/12 đã chốt `tools/**` và G3a theo hạng mặc định; bộ phát hiện của nhịp 3 không xét nội dung công cụ, nên chờ nó không thêm gì. `tools/` gọi người ở 56 pull request |
| 4 | Câu gộp nhận lời người mà vòng làm việc đã ghi (5.3, luật chung) | Có | Hết hai lời dặn trái nhau (2.5); người quyết một lần |
| 5 | `**/AGENTS.md`, `**/CLAUDE.md` và G3b | Giữ `high`, như đã chốt ngày 01/12 | Lượt đo đầu: 3 trên 151 pull request là `high` chỉ vì các tệp này |
| 6 | Dựng bộ phát hiện test hẹp (nhịp 3) | Có, sau cùng. **Đã dựng 2026-12-05** (mục 8) | Không có nó, công tắc trên thẻ tự chủ là một công tắc báo sai. Bỏ nhịp này thì phải ghi điều ấy cạnh công tắc |
| 7 | Kho đang có đổi theo khi nâng bản | Có, kèm dòng báo riêng (mục 6) | Như điều 2 của bản 01/12 |
| 8 | Lời người trong phiên cũng đủ để máy gộp một pull request đổi luật chơi (`governance/`, workflow) | Có, cho phiên ở máy; agent trên GitHub giữ «never merge» | Sau trang này gần như mọi pull request bị giữ là loại ấy; không đổi thì mâu thuẫn ở 2.5 còn nguyên. Ở kho nhiều người quyết, luật nhánh vẫn đòi code owner |
| 9 | **Đã dựng.** Luật bớt check coi một dòng của job bị đổi là bị bớt: đổi `KIT_TAG`, tăng `timeout-minutes` (2.7) | Chủ kho chọn ngày 2026-12-05 cách «máy đọc đúng hơn»: một giá trị ghim đủ ba phần số và một `timeout-minutes` tăng hay bị gỡ không còn tính là bớt; một ngưỡng hạ xuống vẫn tính. Thiết kế: [2026-12-05-ci-rule-pins-and-time-limits-design.md](2026-12-05-ci-rule-pins-and-time-limits-design.md) | 10 trên 15 lần báo không phải là bớt; 6 lần là nâng bản kit |

## 11. Không làm

- Không bỏ `medium` và `high`, không bỏ job `autonomy`: đó là chỗ người chuyên nghiệp siết.
- Không dựng hai mặc định theo loại người dùng hay theo số người quyết.
- Không thêm luật `ask`, hook chặn, hay deny theo mẫu lệnh Bash.
- Không đụng tới cổng của vòng làm việc, việc duyệt môi trường `production`, và việc nhập khoá.
- Không sửa `tools/sdlc_metrics.py` ở đây. Việc đọc hai số đối trọng rẻ hơn là một thiết kế riêng.
- Không sửa luật bớt check của #116 ở đây (điều 9 của mục 10).
- Không ghi vào `onehub-inventory`. Kho ấy nhận thay đổi qua lượt nâng bản, do chủ kho quyết.
- Không đổi cách pull request của Dependabot hay pull request mở trên web được bật tự gộp (bản 01/12,
  mục 4.2: cần một danh tính khác, để sau).
