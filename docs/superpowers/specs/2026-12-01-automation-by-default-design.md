# Tự động là mặc định, người vào bằng cấu hình

Ngày 2026-12-01. Trạng thái: chủ kho duyệt cùng ngày. Hướng đi do chủ kho nêu, ở ba câu trích trong mục 1.
Chủ kho chốt tám trong chín điều của mục 9 theo khuyến nghị của phiên («Chốt theo khuyến nghị»), rồi
điều 8 (e2e) sau khi phiên tìm ra gốc của nó. Bước 1 của mục 7 đã dựng (PR 109); các bước khác chưa.

Trang này viết lại luật 2 của [nguyên tắc setup](../../setup-principles.md) và bảng «Người xuất hiện ở
đâu» của nó. Theo chính trang ấy, đó là đổi nguyên tắc: chủ kho đã quyết (mục 9 điều 1). Trang nguyên
tắc đổi ở bước 4 của mục 7, cùng mã giữ luật ấy.

## 1. Ý định

Chủ kho dùng kit trên kho của mình và nêu ba điều khó chịu: phải gộp bằng tay, Claude không được sửa
workflow, và e2e chạy trên CI. Rồi nêu hướng, ở ba lượt nói (lời chủ kho, chỉ sửa lỗi gõ; chữ trong
ngoặc vuông là của người viết):

- «Điều này một phần đến từ autonomy.yaml không để mặc định là low, dẫn đến một người dùng cá nhân sự
  hiện diện của họ lại rất nhiều trái ngược hoàn toàn với kit? Hãy phân tích và đề xuất chế độ mặc
  định nên là tự động hoá cao nhất.»
- «Người dùng cá nhân thông thường starter là người trông đợi vào claude để hỗ trợ, chặn đường hỗ trợ
  từ claude là họ không thể tiếp tục.»
- «Và tôi nghĩ người dùng chuyên nghiệp mặc [định] cũng cần sự tự động hoá cao, đối với người chuyên
  nghiệp cho phép họ cấu hình mới là hướng tôi nghĩ tiếp cận đúng.»

Ngày 2026-11-22 chủ kho đã nói cùng ý: kit phải tự đặt mức ít gọi người nhất, và khi người dùng muốn đổi
thì đổi được dễ và nhìn thấy được
([thiết kế việc ngoài kho](2026-11-22-outside-work-and-autonomy-card-design.md), mục 1). Bản ấy dựng thẻ
tự chủ và kỹ năng đổi mức tự chủ, nhưng giữ `default: medium`.

Xong là:

- một kho vừa dựng, ở bậc nào cũng vậy, không có lớp nào chặn Claude làm việc người dùng nhờ, trừ việc
  đọc khoá bí mật;
- ở bậc `team`, một pull request không đổi luật chơi và không nới rào nào thì tự gộp khi các check xanh,
  không cần lớp `github-agents`, không cần khoá API;
- người chỉ được gọi ở các hàng của bảng trong mục 3, và mỗi hàng khác là một dòng cấu hình mà chủ kho
  tự thêm;
- lúc dựng kho, người dùng được nói một lần, bằng lời thường, rằng mã tự gộp khi check xanh và cách
  siết lại.

## 2. Hiện trạng, đọc trên `main` tại `edee1cc` (0.11.1.dev0)

Đường dẫn tính từ `plugins/repo-setup/`.

### 2.1. Vì sao phải gộp bằng tay

Bốn lớp chồng nhau. Gỡ một lớp thì ba lớp còn lại vẫn giữ người ở đó.

| # | Lớp | Nơi giữ |
| --- | --- | --- |
| 1 | `default: medium` | `presets/_core/team/governance/autonomy.yaml.tmpl` |
| 2 | `default: low` bị từ chối khi `proof.check` rỗng; ô `check` của setup không được tính là bằng chứng | `presets/_core/team/tools/autonomy.py`, hàm `policy_problems`; bài kiểm 43c |
| 3 | Tự gộp chỉ có trong lớp `github-agents`: job `automerge` của `pr-pipeline.yml`. `allow_auto_merge` chỉ được bật khi có lớp ấy | `capabilities/github-agents/team/dot.github/workflows/pr-pipeline.yml`; `tools/github_setup.py` |
| 4 | «Do not merge a pull request yourself» | `presets/_core/team/+AGENTS.md/55-autonomy.md` |

Lớp 3 là chỗ ít ai thấy. Việc tự gộp theo hạng (job `tier`, `gate`, `automerge`) không tốn token nào,
nhưng nằm chung tệp với job `review`, job duy nhất cần khoá API. Lớp `github-agents` tắt mặc định, và
`skills/github/SKILL.md` ghi rằng nó chưa chạy với một phiên Claude thật. Vì vậy một kho `team` thông
thường không có đường tự gộp nào, kể cả cho chín mẫu đường dẫn đã là `low` (`docs/**`, `tests/**`,
`wiki/**`…).

### 2.2. Vì sao Claude không sửa được workflow

- **Bậc `starter`:** `.claude/settings.json` có hai dòng deny, `Edit(./.github/workflows/**)` và
  `Edit(./governance/**)` (`scripts/apply_plan.py`, hằng `EDIT_WALLS`). Bản 0.10.5 gỡ hai dòng này ở
  `team` và giữ ở `starter`, với lý do: kho `starter` không có luật nhánh và code owner, nên không có
  lượt duyệt nào mang được quyết định.
- **Một kho `starter` có gì sau hai dòng ấy:** đúng một workflow, `ci.yml`, và không có thư mục
  `governance/` (thư mục ấy chỉ sinh ra ở `team`). Ở bậc này cũng không có luật nhánh, nên không gì
  buộc `ci.yml` phải xanh mới gộp được.
- **Bậc `team`:** không có deny, nhưng `.github/**` là hạng `high`: pull request riêng, máy không tự
  gộp.
- **Danh sách `high` có 16 mẫu.** Ngoài chính sách và cấu hình của máy, nó gồm `tools/**`, `mk/**`,
  `Makefile`, `tsconfig*.json`, `eslint.config.*`, `vitest.config.*`, `**/conftest.py`. Thêm một target
  vào `Makefile` hay một bí danh đường dẫn vào `tsconfig.json` cũng thành `high`.

### 2.3. E2E trên CI

Trong kho được dựng, tầng nặng của `ci.yml` chỉ có nội dung khi kho bật lớp `design`:
`capabilities/design/starter/mk/design.mk` thêm `ui-floor` (Playwright) vào `HEAVY_TARGETS`; ở các preset
khác biến ấy rỗng. `make check` ở máy chạy cả hai tầng, rồi CI chạy lại tầng nặng khi pull request rời
bản nháp.

Plugin không sinh job nào tên `e2e`. E2E mà chủ kho gặp trên GitHub Actions là của `onehub-inventory`,
và do chính kho ấy thêm sau khi setup: xem mục 9, điều 8.

### 2.4. Lượt nâng bản xử lý khoá `default` thế nào

Đo ngày 2026-12-01 trên ba kho dựng thử (`python`, `team`), với một bản plugin chỉ đổi mẫu từ
`default: medium` sang `default: low`:

| Kho | Kho đã làm gì với `governance/autonomy.yaml` | Kết quả của lượt nâng | `default` sau đó |
| --- | --- | --- | --- |
| A | để nguyên | `updated`, thoát 0 | `low` |
| B | sửa một khoá khác (`required_checks`) | `merged`, thoát 0 | `low` |
| C | tự sửa chính dòng `default` (thành `high`) | `marked`, thoát 1, có dấu xung đột | chờ người chọn |

Tức là đổi mẫu thì kho đang có cũng đổi theo ở lần nâng kế tiếp, trừ kho đã tự sửa chính dòng ấy.

### 2.5. Ba sự thật về GitHub, và mức chắc chắn

Đọc từ docs.github.com ngày 2026-12-01. Lượt thử ở mục 2.6 đã trả lời điều thứ nhất và một phần điều thứ ba.

- **Sự kiện do `GITHUB_TOKEN` gây ra không khởi động workflow mới** (trừ `workflow_dispatch` và
  `repository_dispatch`). Tài liệu nêu luật chung này, không nói riêng về tự gộp. Suy ra, chưa chắc:
  nếu một job bật tự gộp bằng `GITHUB_TOKEN`, lần đẩy vào nhánh chính sau khi gộp có thể không chạy
  `ci.yml`, `release.yml`, `deploy.yml`.
- **Tự gộp chỉ bật được trên pull request chưa gộp ngay được**, ví dụ khi luật nhánh đòi một check
  chưa xong, và kho phải bật «Allow auto-merge».
- **Luật nhánh trên kho riêng tư của tài khoản cá nhân gói Free:** tài liệu không nói rõ. Trang các gói
  liệt «Protected branches» trong kho riêng tư là thứ gói Pro thêm vào. Suy ra, chưa chắc: ở kho như
  vậy không có luật nhánh, nên cũng không có tự gộp.

### 2.6. Lượt thử ở `design-ci-probe`, ngày 2026-12-01

Bước 2 của mục 7, với sự cho phép của chủ kho. Kho riêng tư của tài khoản cá nhân, dựng bằng 0.10.3. Trong
lúc thử: bật «Allow auto-merge», thêm một ruleset tạm cho nhánh `trial/base` đòi một check `trial-check`
(xanh sau 150 giây), và ba pull request vào nhánh ấy, mỗi cái thêm một tệp trong `docs/`. Hai workflow thử
nằm trên `trial/base`: một chạy khi có lần đẩy vào nhánh ấy, một mang `trial-check` và hai job dùng
`GITHUB_TOKEN` với quyền `contents: write`, `pull-requests: write`, như job `gate`.

| Pull request | Ai bật tự gộp | Kết quả |
| --- | --- | --- |
| A (#26) | Phiên, bằng danh tính chủ kho | Bật được; PR chờ `trial-check`, gộp lúc nó xanh, «merged by» chủ kho. Lần đẩy vào `trial/base` chạy workflow đẩy (1 lượt) |
| B (#28) | Một job, bằng `GITHUB_TOKEN` | Bật được («enabled by» `app/github-actions`); gộp lúc `trial-check` xanh, «merged by» `app/github-actions`. Lần đẩy vào `trial/base` **không chạy workflow nào** (0 lượt). Nhánh của PR không tự xoá, dù kho bật `delete_branch_on_merge` |
| G (#27) | Phiên bật, rồi một job tắt bằng `GITHUB_TOKEN` | Trước: bật; lệnh tắt thoát 0; sau: tắt. PR không gộp; đóng tay khi xong |

Trả lời ba câu:

1. **Tự gộp bật được**, bằng danh tính người dùng và bằng `GITHUB_TOKEN`. Ruleset có hiệu lực trên kho
   riêng tư này: PR chờ check bắt buộc, không gộp ngay. Phiên không biết kho thuộc gói nào, nên điều này
   chưa nói gì về một kho riêng tư gói Free.
2. **Job `gate` tắt được tự gộp** với đúng quyền nó đang cầm.
3. **Gộp do `GITHUB_TOKEN` bật không khởi động workflow nào trên nhánh đích.** Với nhánh chính, đó là
   `ci.yml` (lần chạy trên `main` sau gộp), `release.yml` và `deploy.yml`. Cách B của mục 4.2 bị loại.

Sau lượt thử, kho trở lại như trước: ruleset tạm đã xoá, «Allow auto-merge» tắt lại, bốn nhánh `trial/*`
đã xoá, `main` vẫn ở `a4458ed3`, năm pull request đang mở vẫn là năm cái cũ. Ba pull request thử (#26,
#27, #28) còn trong lịch sử của kho: GitHub không xoá được pull request.

## 3. Nguyên tắc sau khi đổi

Phép thử của nguyên tắc giữ nguyên: người ở đó **quyết** hay **kiểm**. Điều đổi là chiều mặc định.

**Luật 2, hiện nay:** «Người rời đi khi có bằng chứng máy thế chỗ, không rời trước. Muốn mã sản phẩm tự
gộp thì phải nêu tên check chứng minh nó.»

**Luật 2, chốt:** «Mặc định không có người kiểm. Một thay đổi vào nhánh chính khi các check bắt buộc
xanh. Người vào ở ba chỗ: chỗ có điều phải quyết, chỗ máy thấy rào bị nới, và chỗ chủ kho đã tự thêm
bằng cấu hình. Muốn tin hơn thì thêm check, không thêm người.»

Lý do đổi, theo chính phép thử:

- **Ở kho một chủ, lần bấm gộp không phải tường.** Mục «Chỗ còn hở» của nguyên tắc đã ghi: GitHub không
  phân biệt chủ kho với agent dùng chung danh tính, nên câu «máy không tự gộp» chỉ giữ bằng lời.
- **Nó cũng không phải kiểm.** Chủ kho không đọc lại diff. Nguồn của nguyên tắc ghi: 12 trên 22 hồ sơ
  có chữ ký người vẫn đỏ khi kiểm chéo sau gộp.
- **Chỗ hở «tạm» đã thành mặc định.** Luật 2 hiện nay chờ một check bằng chứng từ vòng làm việc
  (RS5b). Check ấy chưa có, nên người đứng thay vô thời hạn.

**Bảng «Người xuất hiện ở đâu», chốt:**

| Khi nào | Người làm gì | Vai |
| --- | --- | --- |
| Pull request đổi `governance/` hay quyền của máy | Chủ kho gộp; kho nhiều người quyết: code owner duyệt | Quyết |
| Đưa ra production | Người duyệt môi trường `production` | Quyết |
| Đặt secret, cài GitHub App | Tự làm một lần | Quyết |
| Máy thấy rào bị nới: test bị bỏ, `agent:` nới ra, thứ `check` chạy bị bớt đi | Gộp hoặc từ chối | Quyết |
| Chủ kho đã cấu hình thêm (mục 4.6) | Theo cấu hình | Do chủ kho chọn |

Hàng «Chưa có bằng chứng máy (hạng medium mặc định)» bị bỏ.

**Thêm một câu vào phép thử, cho bậc `starter`:** trước khi giữ hay thêm một lớp chặn máy, hỏi người
dùng này có tự làm được việc ấy khi không có Claude không. Ở `starter` không có ai đứng sau người dùng,
nên một lớp chặn ở đó không chuyển quyết định cho người khác; nó là ngõ cụt.

## 4. Thiết kế

### 4.1. Gỡ hai dòng chặn ở `starter`

- Mẫu `settings.json.tmpl` bỏ chỗ giữ chỗ `{{settings_edit_walls}}`. Biến ấy ở lại trong
  `scripts/apply_plan.py` với giá trị cũ (hai dòng ở `starter`, rỗng ở `team`): các bản từ 0.10.5 đến
  0.11.0 có chỗ giữ chỗ này, và lượt nâng dựng lại mẫu của bản cũ bằng biến của bản đang chạy để tìm
  thứ plugin đã viết lần trước.
- **Sửa ngày 2026-12-01, khi dựng bước này.** Bản đầu của mục này đề nghị làm ngược lại: giữ chỗ giữ
  chỗ, cho biến rỗng ở cả hai bậc. Đo trên một kho `starter` do bản có chỗ giữ chỗ dựng, đã tự thêm
  một dòng deny: cách ấy không tìm lại được gốc («no matching base») và đánh dấu xung đột cả tệp, 75
  dòng; cách ở trên tìm được gốc và chỉ đánh dấu quanh danh sách deny.
- Các dòng deny đọc `.env`, `secrets/**` và `*.pem` giữ nguyên: khoá là thứ người tự nhập.
- Thay đổi này không đổi luật nào. Hàng luật 3 trong bảng «Luật nằm ở đâu trong mã» chỉ bỏ chữ «ở bậc
  `team`».
- Điều mất đi: không gì. Hai dòng ấy canh một workflow mà ở `starter` không ai bị buộc phải qua, và một
  thư mục không tồn tại.

### 4.2. Tự gộp nằm trong lõi của bậc `team`

Tách phần không tốn token ra khỏi `github-agents`:

- **Một workflow mới trong `presets/_core/team/`** mang job `tier` và job `gate` như đang viết trong
  `pr-pipeline.yml`: luật nạp từ nhánh gốc, `gate` không checkout, đỏ khi không biết hạng, và tắt tự
  gộp khi pull request không còn `low`. `gate` thành check bắt buộc của mọi kho `team`.
- **`tools/github_setup.py` bật `allow_auto_merge` ở mọi kho `team`**, không chỉ khi có agent.
- **`github-agents` còn lại phần cần khoá:** agent nhận issue, và job `review`. Job `review` chỉ chạy
  khi chủ kho cấu hình (mục 4.6): theo luật 6, một thay đổi đã có `check` làm bằng chứng thì không trả
  token cho một phán xét thứ hai.

**Ai bật tự gộp cho một pull request.** Hai cách; chốt cách A trước (mục 9 điều 3):

| | A. Phiên Claude bật | B. Một job bật |
| --- | --- | --- |
| Cách làm | Sau `gh pr create`, phiên chạy `gh pr merge --auto` với cách gộp của kho; `AGENTS.md` dặn điều này | Job `automerge` của `pr-pipeline.yml` chuyển vào lõi |
| Danh tính gộp | Người dùng | `GITHUB_TOKEN` |
| Pull request không do phiên mở (Dependabot, mở trên web) | Không được bật, chờ người | Được bật |
| Rủi ro | Giữ bằng lời; phiên quên thì pull request chờ, không gộp sai | Đo ở 2.6: lần đẩy vào nhánh chính không khởi động workflow nào, nên `ci.yml`, `release.yml`, `deploy.yml` không chạy sau gộp; nhánh của PR không tự xoá |

Ở cả hai cách, tường vẫn là job `gate`: phiên hay job chỉ **xin** tự gộp, `gate` nạp luật từ nhánh gốc
và tắt nó khi thay đổi không còn `low`. Lượt thử ở mục 2.6 cho thấy cách B làm nhánh chính không chạy
workflow nào sau gộp: cách B bị loại. Pull request không do phiên mở (Dependabot, mở trên web) vẫn chờ
một người bật tự gộp. Một đường cho chúng cần một danh tính khác `GITHUB_TOKEN` (một GitHub App, hay
một khoá của người), tức là thêm một khoá người phải tạo: để sau, chủ kho quyết.

Câu «Do not merge a pull request yourself» trong `AGENTS.md` đổi thành: bật tự gộp cho pull request
mình mở; không tự gộp một pull request mà `gate` đã giữ lại.

### 4.3. `default: low`, và `check` là bằng chứng mặc định

- **Mẫu `governance/autonomy.yaml`:** `default: low`; `owners.medium` rỗng; `owners.high` vẫn là chủ kho.
- **`policy_problems` bỏ hai luật:** «`default: low` cần `proof.check`» và «`proof.check` không được là
  check của chính setup». `proof.check` còn một nghĩa: tên một check mạnh hơn mà chủ kho muốn buộc thêm.
- **`render_codeowners`:** dòng `*` chỉ xuất hiện khi chủ kho đặt `default: medium` và nêu tên
  `owners.medium`.
- **Điều phải nói thẳng:** `check` chứng minh thay đổi không làm vỡ thứ đang có. Nó không chứng minh
  thay đổi đúng ý. Câu «hàng có đúng hợp đồng của nó không» thuộc về vòng làm việc, ở máy, trước khi mở
  pull request (luật 8). Đối trọng là hai số đã có trong nguyên tắc: tỉ lệ đỏ sau gộp và tỉ lệ revert.
  Hai số ấy tăng thì thêm check, không gọi người quay lại.
- **Cập nhật thư viện:** `rules.dependency_updates` thành `patch: low`, `minor: low`, `major: medium`
  (chốt, mục 9 điều 6). Hiện nay là `low`, `medium`, `high`.

### 4.4. Thu `high` về đúng luật chơi

Chia 16 mẫu thành ba nhóm:

| Nhóm | Mẫu | Chốt |
| --- | --- | --- |
| G1. Chính sách và quyền của máy | `governance/**`, `**/.claude/**`, `**/.mcp.json`, `**/AGENTS.md`, `**/CLAUDE.md` | Giữ `high` |
| G2. CI và thứ `check` chạy | `.github/**`, `tools/**`, `mk/**`, `Makefile` | Theo hạng mặc định; lên `high` khi máy thấy bị nới |
| G3a. Cấu hình mà tính năng hay chạm | `**/conftest.py`, `eslint.config.*`, `tsconfig*.json`, `vitest.config.*` | Theo hạng mặc định |
| G3b. Tệp chỉ để làm cổng | `.coveragerc`, `.pre-commit-config.yaml`, `.gitleaks*` | Giữ `high` |

Cách chia G3 (mục 9 điều 4): tệp ở G3a đổi theo tính năng (thêm fixture, thêm bí danh đường dẫn), nên để
`high` thì người bị gọi thường xuyên; tệp ở G3b hầu như không đổi khi làm tính năng, nên giữ `high` gần
như không tốn lần gọi người nào. Một dòng trong `eslint.config.*` tắt một luật thì không máy nào thấy:
phần ấy giữ bằng lời, như giới hạn của luật phát hiện nới dưới đây.

**Máy phát hiện việc nới ở nhóm G2.** Một luật mới cạnh hai luật đang có (`test_deletions_raise_to`,
`agent_guard_removals_raise_to`), cùng cách làm: so từng thứ với chính nó ở nhánh gốc, chỉ việc **bớt**
mới nâng hạng.

- Trong các workflow có job bắt buộc (`ci.yml`, và ở `team` là `security.yml`, `pr-title.yml`): một lệnh
  `run:` bị bỏ hay đổi, một `needs` của job `check` bị bỏ, một trigger bị thu hẹp, một `if:` hay
  `continue-on-error` được thêm vào job ấy.
- Trong `Makefile`: một target bị bỏ khỏi `CHECK_TARGETS` hay `HEAVY_TARGETS`.
- Bốn tệp mà cổng nạp từ nhánh gốc, hoặc quyết ô tổng và khoá của tầng nặng, luôn là `high`: `tools/autonomy.py`,
  `tools/repo_ontology.py`, `tools/ci_verdict.py`, `tools/ci_inputs.py`.
- Mọi thay đổi khác ở nhóm G2 theo hạng mặc định: một workflow mới, một job mới, một target mới, một
  công cụ mới.

**Giới hạn, nói trước.** Luật này xét cấu trúc, không xét nội dung: sửa công thức của một target đang
có thành rỗng thì nó không thấy. Phần ấy giữ bằng lời (`AGENTS.md`: không làm yếu một phép kiểm để được
xanh) và bằng hai số đối trọng. Theo luật 10, phải ghi rõ là giữ bằng lời.

Một job bắt buộc bị xoá hẳn thì không cần luật: check ấy không bao giờ báo, nên GitHub giữ pull request
lại.

### 4.5. Tầng nặng trên CI: không đổi trong plugin

Chốt (mục 9 điều 8): plugin giữ tầng nặng như hiện nay. Hướng thứ hai dưới đây là một cách cấu hình mà
kho nào muốn thì tự chọn, cho tầng nặng của plugin hay cho job e2e của riêng nó; plugin không dựng nó.

- **Giữ như hiện nay.** Tầng nặng chạy khi pull request rời bản nháp, dùng lại lượt xanh có cùng đầu
  vào, và chỉ chạy các màn mà thay đổi chạm tới.
- **Pull request chỉ chạy tầng nhẹ.** `ui-floor` chạy ở máy trước khi mở pull request và chạy lại trên
  nhánh chính sau gộp; đỏ thì máy mở pull request sửa. Nhánh chính có thể đỏ trong vài phút. Đây là
  đổi luật 8.

### 4.6. Cấu hình: cách người chuyên nghiệp siết lại

Không thêm cơ chế. `governance/autonomy.yaml` và kỹ năng `.claude/skills/autonomy-change` đã nhận lời
nói thường và đổi đúng một khoá, trong một pull request riêng mà chủ kho quyết. Bảng của kỹ năng ấy
được viết lại theo chiều siết:

| Người dùng nói | Khoá |
| --- | --- |
| Mã sản phẩm phải chờ một người gộp | `default: medium` |
| X phải chờ một người | bỏ X khỏi `low`, hoặc thêm X vào `high` |
| Lan duyệt mã sản phẩm | `owners.medium` |
| Check C phải qua mới gộp được | `required_checks`, hoặc `proof.check` |
| Không tự gộp; một người bấm gộp khi check xanh | khoá mới `auto_merge: false` |
| Một agent soát mỗi pull request | khoá mới `review: agent` (cần `github-agents`) |
| Cập nhật thư viện phải chờ người | `rules.dependency_updates` |

Ba chỗ còn lại phải đổi để mặc định mới nhìn thấy được:

- **Lúc dựng kho.** `skills/new/references/layers/governance.md` hiện khuyến nghị «Local Claude Code
  only», mô tả bằng câu «Edits ask a person». Lựa chọn khuyến nghị thành: mã tự gộp khi check xanh; các
  lựa chọn còn lại là các cách siết ở bảng trên. Bước duyệt cuối của `/repo-setup:new` nói một dòng: mã
  tự gộp khi check xanh, và `make autonomy` cho thấy cách siết.
- **Thẻ tự chủ.** `make autonomy` hiện in «công tắc để bị gọi ít hơn» cho mỗi hàng. Nó in thêm một
  phần: những chỗ không có người, và công tắc để có người ở đó.
- **`make governance`.** Vẫn từ chối một chính sách không đọc được hay nêu một tên check không phải là
  tên. Không còn từ chối `default: low`.

Siết hay nới đều là đổi `governance/`, nên vẫn là một pull request riêng do chủ kho quyết. Cấu hình
của người chuyên nghiệp vì thế không bị máy tự gỡ.

## 5. Khi nâng bản

- **Bậc `starter`:** `.claude/settings.json` mất hai dòng deny. Kho đã tự sửa tệp ấy được gộp ba
  chiều.
- **Bậc `team`:** theo phép đo ở 2.4, kho chưa sửa dòng `default` sẽ thành `default: low` ở lượt nâng.
  Chốt để việc ấy xảy ra (mục 9 điều 2), vì hai lý do: pull request nâng bản đổi `governance/`, tức là hạng
  `high`, nên chủ kho gộp nó là quyết; và giữ hai mặc định song song làm kho cũ mãi ở chiều cũ.
- **Lượt nâng phải nói ra.** `apply.py` in một dòng riêng, không lẫn trong danh sách tệp: chính sách
  gộp đổi từ «người gộp mã sản phẩm» sang «tự gộp khi check xanh», và dòng cần sửa để giữ như cũ.
- **Kho có `github-agents`:** `pr-pipeline.yml` mất job `tier` và `gate` sang workflow mới, và mất cả
  `automerge` khi cách B của mục 4.2 được chọn. Tên check `gate` giữ nguyên, nên luật nhánh không đổi.
- Mỗi pull request ở mục 7 ghi «What breaks on upgrade» của riêng nó vào `CHANGELOG.md`.

## 6. Bài kiểm phải đổi

Các mục đang khẳng định chiều cũ. Mỗi mục được viết lại thành bài đỏ trước khi sửa mã.

| Mục | Hiện khẳng định | Sau khi đổi |
| --- | --- | --- |
| 43a | `high` chỉ là luật chơi | giữ; thêm: nhóm G2 không còn `high` theo đường dẫn |
| 43c | `default: low` cần `proof.check` | `default: low` là mặc định; `check` là bằng chứng mặc định |
| 43f | pipeline: không reviewer thứ hai, gộp theo bằng chứng | chuyển sang workflow của lõi; `review` chỉ chạy khi được cấu hình |
| 43g | settings không hỏi, giữ tường im lặng | giữ; áp cho cả `starter` |
| 43k | mỗi luật có một hàng trong bảng | giữ; bảng đổi theo luật 2 mới |
| 53a | một mẫu, hai kết quả: `starter` giữ hai dòng deny | một kết quả: không bậc nào có hai dòng ấy |
| 53e | lượt nâng của kho `team` mất đúng hai dòng | thêm ca cho kho `starter` |
| mới | | luật phát hiện nới ở nhóm G2: mỗi tín hiệu một ca, và một ca «chỉ thêm thì không nâng hạng» |
| mới | | lượt nâng: ba ca A, B, C của mục 2.4, và dòng báo đổi chính sách |

## 7. Thứ tự làm

Mỗi bước một pull request, bước sau không cần bước trước trừ khi ghi rõ.

1. **Gỡ chặn ở `starter`** (4.1). Không đổi luật nào. **Xong:** PR 109, gộp ngày 2026-12-01.
2. **Thử trên GitHub thật**, ở `design-ci-probe`. Chủ kho cho phép ngày 2026-12-01 (mục 9 điều 9), giới
   hạn trong ba câu hỏi: tự gộp có bật được không; job `gate` có tắt được tự gộp không (câu đang nằm
   trong «Chỗ còn hở» của nguyên tắc); và workflow của nhánh chính có chạy sau một lần gộp do
   `GITHUB_TOKEN` bật không. Mọi thứ làm trên nhánh và pull request tạm, xoá sau khi đo. Câu thứ ba
   quyết cách B của mục 4.2. **Xong** ngày 2026-12-01: kết quả ở mục 2.6; cách B bị loại.
3. **Tự gộp trong lõi** (4.2, cách A), với `default` vẫn là `medium`. Sau bước này chín mẫu đã là `low`
   tự gộp được; mã sản phẩm chưa đổi. **Dựng** ngày 2026-12-01, với hai chỗ khác mục 4.2:
   - **Check bắt buộc tên `autonomy`, không phải `gate`.** Đưa job ấy vào lõi thì tên `gate` va với ô
     của kit delivery-loop ở mọi kho bậc `team` ([hợp đồng mối nối](../../seam-contracts.md), mục 3).
     Từ đây `gate` là tên của kho, có `github-agents` hay không.
   - **Job `automerge` của `pr-pipeline.yml` ở lại**, đọc hạng từ job `tier` của chính nó. Nó vẫn bật
     tự gộp bằng `GITHUB_TOKEN` (cách B), nên ở kho có `github-agents`, gộp do nó bật không chạy
     workflow của nhánh chính (mục 2.6). Bỏ nó thì phán xét của agent soát mất chỗ giữ: việc ấy đi
     cùng khoá `review: agent` ở bước 4.
4. **Đổi mặc định** (4.3, 4.6, mục 5), cùng việc viết lại luật 2 và bảng người. Cần bước 3. Tách đôi
   khi dựng:
   - **4a, dựng ngày 2026-12-01:** `default: low`, thư viện `minor: low` và `major: medium`, luật 2 và
     bảng người, dòng báo khi nâng bản, bảng của kỹ năng `autonomy-change` theo chiều siết, lớp
     `governance` của `/repo-setup:new`. Hai chỗ khác mục 4.3: `owners.medium` vẫn nêu chủ kho, để
     một lần đặt `default: medium` có ngay người gộp (khi `default: low` thì dòng `*` không xuất hiện
     nên tên ấy không gọi ai); và một proof là check của chính setup vẫn bị từ chối, vì nó không
     chứng minh thêm gì.
   - **4b, dựng ngày 2026-12-01:** khoá `auto_merge` (`true` mặc định; `false`: cổng giữ tự gộp tắt
     cho mọi hạng) và `review` (`none` mặc định; `agent`: job `agent-review` của `pr-pipeline.yml`
     chạy và là check bắt buộc, đỏ cho tới khi agent soát duyệt; bị từ chối nếu thiếu
     `github-agents` hay đứng cạnh `proof.check`). Job `automerge` bị bỏ hẳn, theo lời chủ kho cùng
     ngày: không job nào bật tự gộp, nên chỗ hở `GITHUB_TOKEN` của bước 3 đóng lại. Thẻ tự chủ cho
     mỗi việc máy tự làm một dòng «To have a person here», là công tắc để có người ở đó. Chưa đo:
     agent trên GitHub mở PR bằng danh tính nào, và tự gộp nó bật có khởi động workflow của nhánh
     chính không.
5. **Thu `high`** (4.4). Cần bước 3; làm song song với bước 4 được. **Dựng** ngày 2026-12-02, với
   ba chỗ khác mục 4.4: `.github/CODEOWNERS`, `pr-pipeline.yml` và `autonomy-gate.yml` giữ `high`
   theo tên (chúng là luật chơi); ba công cụ chạm luật GitHub (`github_setup.py`, `github_check.py`,
   `outside.py`) cũng giữ `high`, vì `--apply` chạy bản trong cây làm việc; và luật phát hiện xét mọi
   workflow, không chỉ ba tệp có job bắt buộc: một dòng của job bị bỏ hay đổi đều tính, trừ phiên
   bản của một action.
6. **Tầng nặng** (4.5): không có bước nào trong plugin (mục 9 điều 8).
7. **Đếm hai số đối trọng**, về sau: tỉ lệ đỏ trên nhánh chính sau gộp và tỉ lệ revert (mục 9 điều 1).
   Không bước nào ở trên cần nó. **Dựng** ngày 2026-12-01, trong `tools/sdlc_counterweights.py`, in ở
   mục «Counterweights» của `python3 tools/sdlc_metrics.py --days 14` (`--write` ghi trang wiki,
   `--json` cho số), mỗi số một dòng ngưỡng, khởi đầu quá 1 trên 20. Chỉ đọc GitHub:
   - **Đỏ sau gộp:** trong các lần gộp vào nhánh chính, lần nào có job `check` của workflow `CI` hay
     một check bắt buộc đỏ trên commit gộp, ở lần chạy nào cũng tính. Lần gộp chưa có lượt chạy nào
     xong thì kê riêng, không tính xanh: tự gộp do `GITHUB_TOKEN` bật không khởi động workflow nào
     (mục 2.6), và lượt đang chạy thì chưa nói gì.
   - **Revert:** lần gộp nào về sau bị revert, tới lúc chạy lệnh: `Reverts owner/repo#N` (nút revert
     của GitHub), `This reverts commit <commit gộp>` (`git revert`), hay tiêu đề `Revert "<tiêu đề>"`.
     Tìm trong mọi lần gộp của cửa sổ và mọi commit của nhánh chính từ đầu cửa sổ, nên một revert sau
     mốc `--split` vẫn được thấy từ phần trước mốc.
   Bài kiểm: `tests/run.sh`, mục 66.

## 8. Chỗ còn hở sau thiết kế này

- **`check` yếu hơn một bằng chứng của vòng làm việc.** Xem 4.3.
- **Luật phát hiện nới chỉ xét cấu trúc.** Xem 4.4.
- **Kho một chủ:** máy vẫn gộp được một pull request `high` bằng `gh pr merge` khi check xanh. Chỗ hở
  này có từ trước và thiết kế này không đóng nó.
- **Kho riêng tư gói Free:** nếu không có luật nhánh thì không có tự gộp, và không có tường nào. Chưa
  biết `tools/github_setup.py` báo gì ở kho như vậy.
- **Hai số đối trọng chỉ được đếm khi có người chạy lệnh.** Từ bước 7, `tools/sdlc_metrics.py` đếm
  chúng, nhưng không gì chạy công cụ ấy tự động ngoài job tuần của `github-agents`, và một số vượt
  ngưỡng không làm check nào đỏ (chủ kho, 2026-11-21).

## 9. Điều chủ kho quyết

Chủ kho chốt ngày 2026-12-01, theo khuyến nghị của phiên. Lý do ngắn của từng khuyến nghị đi kèm.

| # | Câu hỏi | Chốt | Lý do |
| --- | --- | --- | --- |
| 1 | Viết lại luật 2 và bảng «Người xuất hiện ở đâu» như mục 3 | Có. Làm ở bước 4 | Ở kho một chủ, lần bấm gộp không bắt được lỗi (mục 3). Thêm việc đếm hai số đối trọng về sau (mục 7, bước 7) |
| 2 | Kho đang có đổi sang `default: low` khi nâng bản | Có, kèm một dòng báo riêng (mục 5) | Pull request nâng bản đổi `governance/`, nên chủ kho gộp nó là quyết; hai mặc định song song giữ kho cũ ở chiều cũ |
| 3 | Ai bật tự gộp | Phiên Claude trước (cách A); job (cách B) khi bước 2 cho phép | Cách A không gặp rủi ro `GITHUB_TOKEN` của mục 2.5; tường vẫn là `gate` ở cả hai cách |
| 4 | Nhóm G3 | Tách đôi, như bảng ở mục 4.4 | Tệp tính năng hay chạm thì theo mặc định; tệp chỉ để làm cổng thì giữ `high`, gần như không tốn lần gọi người |
| 5 | `AGENTS.md` và `CLAUDE.md` | Giữ `high` | Lời dặn máy là luật chơi, và hiếm khi đổi khi làm tính năng |
| 6 | Thư viện mức `minor` tự gộp | Có; `major` là `medium` | `minor` không phá giao diện theo semver, và `check` chạy đủ bộ kiểm trên bản mới |
| 7 | Agent soát pull request thành một cách siết | Có: khoá `review: agent` | Luật 6: thay đổi đã có `check` làm bằng chứng thì không trả token lần hai |
| 8 | E2E trên CI | Plugin không đổi gì; e2e là cấu hình riêng của kho | Plugin không sinh job e2e nào. Xem dưới bảng |
| 9 | Lượt thử ở `design-ci-probe` | Có, giới hạn như mục 7, bước 2 | Kho ấy dựng ra để thử; ba câu của nó quyết điều 3 |

**Điều 8, gốc của e2e.** Chủ kho hỏi e2e trên GitHub Actions do plugin dựng hay do chính mình dựng.
Đọc lịch sử git ở máy ngày 2026-12-01, không đổi gì ở kho nào:

| Chỗ | Có từ | Ai dựng |
| --- | --- | --- |
| Job `e2e` và `e2e-db` trong `.github/workflows/ci.yml` của `onehub-inventory` | 2026-11-10 (`1b2ca35d`) và 2026-11-13 (`3f5c9cef`) | Chính kho ấy. Mẫu `ci.yml` của plugin không có job nào tên `e2e` |
| Tầng nặng trong `ci.yml` của kho được dựng | 2026-11-18 (`efe1ba1`) | Plugin; chỉ có kiểm trình duyệt (`ui-floor`) khi kho bật lớp `design` |
| Job `e2e` trong `test.yml` của repo-standards | 2026-11-04, khi nhập kit vào kho | Chính kho repo-standards; nó thử plugin trên 17 tổ hợp, không sinh ra ở kho nào |

- `onehub-inventory` có `HEAVY_TARGETS` rỗng: hai job ấy chạy `make e2e` (Playwright) và `make ci-db`
  (Postgres) theo cùng kiểu dùng lại lượt xanh của tầng nặng, nhưng viết riêng.
- Hai commit mang tên chủ kho. Lời commit của `3f5c9cef` có câu «the owner approved this exact patch at
  the scope gate», nên nhiều khả năng một phiên Claude viết nó; tên tác giả không phân biệt được, đúng chỗ
  hở «Repo một chủ» của nguyên tắc.
- Job `e2e` của repo-standards chạy 19 đến 26 phút trên PR 104, 106, 107, 109, và bỏ qua PR 108 (chỉ tài
  liệu). PR 107 chỉ đổi hai tệp số bản mà vẫn chạy 19 phút: số bản là đầu vào của mọi tổ hợp. Đó là
  workflow của chính kho này; đổi nó cần chủ kho cho phép theo `CLAUDE.md`, và không thuộc thiết kế này.

Chốt: plugin không đổi gì về e2e. E2E của `onehub-inventory` là cấu hình riêng của kho ấy, đúng hướng
«người chuyên nghiệp tự cấu hình». Muốn đổi nó (ví dụ hướng thứ hai của mục 4.5) thì làm trong kho ấy, và
ghi vào kho ấy cần chủ kho cho phép trước. Chưa đo: e2e chiếm bao nhiêu trong thời gian CI của kho ấy.

## 10. Không làm

- Không thêm luật `ask`, hook chặn, hay deny theo mẫu lệnh Bash.
- Không dựng hai mặc định theo loại người dùng hay theo số người quyết: một mặc định, cấu hình để siết.
- Không đụng tới cổng của vòng làm việc (delivery-loop): khi nào cần người trong lúc làm vẫn do vòng ấy
  quyết.
- Không đổi việc duyệt môi trường `production` và việc nhập khoá.
