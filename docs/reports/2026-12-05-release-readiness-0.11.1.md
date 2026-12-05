# Sẵn sàng phát hành 0.11.1: kiểm trước khi gắn thẻ

Ngày 2026-12-05, viết cho bản phát hành `repo-setup` 0.11.1. Kiểm `main` tại `f8f703b` (gộp PR 132), phiên
bản `0.11.1.dev0`, bản phát hành trước là `0.11.0` (2026-12-01). Có 43 lần gộp từ bản trước. Làm theo trình
tự của [lượt kiểm 0.11.0](2026-12-01-release-readiness-0.11.0.md), và thêm một phần đối chiếu bản này với ý
định của [trang thiết kế «tắt mặc định phần gọi người»](../superpowers/specs/2026-12-04-person-calls-off-by-default-design.md).
Không ghi gì vào `onehub-inventory` hay `design-ci-probe` thật: lượt thử chạy trên bản sao rồi bỏ.

## 1. Kết luận

**Phát hành được.** Lượt kiểm không tìm ra lỗi nào chặn bản này.

- Phía máy xanh hết: `tests/run.sh` trên `main`, `tests/e2e.sh` trên cùng cây, và lượt «Test plugin» của CI
  trên `f8f703b`.
- Bốn điều «Xong là» của trang thiết kế đều đạt trên `main` (mục 3).
- Phép đo trên 150 lần gộp của `onehub-inventory`, với chính sách mới đẻ: 24 pull request cần người. Với mẫu
  của `main` ngày 04/12 (sau PR 116, trước ba nhịp) là 95 (mục 4).
- Lượt thử nâng bản: xem mục 5.

**Số bản là 0.11.1.** Theo lý lẽ của bản trước («có tính năng mới thì lên số giữa»), bản này đáng là 0.12.0:
nó đổi cái gì được gộp không cần người. Phiên giữ 0.11.1 vì số ấy đã được viết vào mã và bộ kiểm suốt đợt này:
`scripts/policy_notes.py` in «Since 0.11.1», bốn tệp kiểm và `docs/seam-contracts.md` nói «trước 0.11.1». Đổi
sang 0.12.0 là sửa những chỗ ấy trước khi gắn thẻ; đó là quyết định của chủ kho.

## 2. `main` và CI

| Lượt | Commit | Kết quả |
| --- | --- | --- |
| «Test plugin» 47494299782 | `f8f703b` (PR 132) | Xanh |
| Hai lượt trước trên `main` | `5f68201`, `99922a1` | Xanh |

## 3. Đối chiếu với ý định

Ý định, lời chủ kho ngày 04/12: từ khi có repo-standards, các loại quyền đòi chủ kho xuất hiện nhiều hơn; tắt
mặc định phần gọi người. Mốc so là kit chạy một mình. Kiểm trên một kho `team` mới dựng từ `main`, mỗi phép
thử một nhánh, một thay đổi, rồi `python3 -B tools/autonomy.py --base <gốc> --head <nhánh>`: 21 phép thử.

| Điều «Xong là» | Kết quả | Căn cứ |
| --- | --- | --- |
| Tên đường dẫn không gọi người, trừ tệp quyết ai gộp, tệp giữ bậc và tệp thiết kế 01/12 giữ lại | Đạt | 9 thay đổi ra `low`: mã sản phẩm, thêm `tools/x.py`, sửa `tools/wiki_lint.py`, `.claude/skills/`, `.claude/rules/`, chú thích `Makefile`, thêm bước `ci.yml`, nâng bản action, chú thích `deploy.yml`. 6 ra `high`: bỏ bước kiểm ở `ci.yml` («weakens what CI or make check runs»), `.claude/settings.json`, `governance/autonomy.yaml`, `AGENTS.md`, `tools/autonomy.py`, `autonomy-gate.yml` («protected path»). Danh sách `high` khớp mục 5.1 |
| Sửa một dòng test không gọi người | Đạt | Luật tắt: sửa dòng, xoá ca, xoá tệp test đều `low`. Luật bật (`medium`): xoá ca `medium`, sửa dòng giữ số ca `low`, thêm `@pytest.mark.skip` `medium` |
| Người đã nói «gộp» thì máy gộp | Đạt về lời dặn | Bốn chỗ của mục 2.5 đã đổi (`AGENTS.md`, kỹ năng `autonomy-change`). Agent do GitHub khởi chạy vẫn «never merge». Không có máy nào thử một phiên thật sự gộp |
| Mỗi chỗ tắt là một dòng bật lại, `make autonomy` in dòng ấy | Đạt | Thẻ in «To have a person here» cho `rules.test_deletions_raise_to: medium` và cho `**/.claude/**` |

**So với mốc «kit chạy một mình».** Mốc ấy là 0 lần gọi thêm. Còn 24 pull request bị giữ trên mẫu, đều thuộc
những thứ chủ kho đã chốt giữ ở `high`. Bao nhiêu trong 24 là lần gọi thật thì chưa đo: phép đo đếm pull
request bị giữ, không đếm lần gọi.

## 4. Phép đo

`tests/replay_tiers.py` trên 150 lần gộp của `onehub-inventory` từ 2026-11-10 tới 2026-12-04, chỉ đọc lịch sử
git ở máy.

| Chính sách | `high` | `medium` | Cần người |
| --- | --- | --- | --- |
| Mẫu của `main` ngày 04/12, sau PR 116 (mục 2.1 của trang thiết kế) | 35 | 60 | 95 |
| Mẫu mới đẻ của `main` | 24 | 0 | **24** (19 «protected path», 9 «weakens what CI or make check runs») |
| Chính sách riêng của kho, công cụ mới | 27 | 1 | 28 |
| Như trên, luật test `low` | 27 | 0 | 27 |
| Như trên, bỏ `.github/workflows/**` khỏi `high` | | | 21 |

Chính sách riêng của kho có `.github/workflows/**` trong `high`, nên điều 9 (bản ghim, giới hạn giờ) không giúp
gì ở đó: mọi thay đổi workflow vẫn gọi người.

## 5. Thử nâng bản trên bản sao

Mỗi kho: clone vào thư mục nháp (`onehub-inventory` từ bản chép ở máy, `design-ci-probe` từ GitHub, chỉ
đọc), `npm ci`, `make check` lúc chưa nâng, `python3 <nhánh>/plugins/repo-setup/scripts/apply.py --json`, rồi
`make check`. Không đẩy gì lên kho nào; bản sao bỏ sau lượt thử.

### 5.1. `design-ci-probe` (`react-vite`, `design`, `team`), từ 0.10.3

Commit `a4458ed3`. `make check` lúc chưa nâng: xanh.

| | Kết quả |
| --- | --- |
| Mã thoát | 0 |
| `created` (13) | gồm `.github/workflows/autonomy-gate.yml`, `.claude/skills/autonomy-change/SKILL.md`, `tools/autonomy_card.py`, `tools/sdlc_counterweights.py` |
| `updated` (23) | gồm `tools/autonomy.py`, `.claude/settings.json`, `.github/CODEOWNERS`, `.github/workflows/ci.yml` |
| `merged` (2) | `AGENTS.md`, `governance/autonomy.yaml` (gộp sạch) |
| `marked` | không có |
| `skipped` (3) | `ontology/actions.yaml`, `ontology/roles.yaml`, `ontology/entities/Item.yaml`: mã mẫu, như bản trước |
| Ghi chú chính sách (3) | `default` thành `low`; `rules.test_deletions_raise_to` thành `low`; `high` thôi nêu `**/.claude/**`. Mỗi dòng nêu dòng cấu hình để giữ người lại |
| `make check` ngay sau khi nâng | **xanh** (10 bước, 18 bài trình duyệt) |

Đây là ca mục 6 của trang thiết kế gọi là «kho để nguyên chính sách»: chính sách chuyển theo mẫu, và lượt nâng
nói rõ chỗ nào thôi gọi người.

### 5.2. `onehub-inventory` (`ts-node`, `modular-monolith`, `ai`, `team`), từ 0.11.0

Commit `bd722168`. `make check` lúc chưa nâng: xanh.

| | Kết quả |
| --- | --- |
| Mã thoát | 1 |
| `created` (3) | `.github/workflows/autonomy-gate.yml`, `governance/outside.toml`, `tools/sdlc_counterweights.py` |
| `updated` (9) | `tools/autonomy.py`, `tools/autonomy_card.py`, `tools/github_setup.py`, năm tệp `tools/sdlc_*.py`, mẫu pull request |
| `marked` (3) | `governance/autonomy.yaml` (3 vùng), `AGENTS.md` (1 vùng), `.github/CODEOWNERS` (1 vùng) |
| `removed` (9) | mã mẫu kho đã xoá từ lâu, và `.claude/skills/autonomy-change/SKILL.md` kho tự xoá; không tạo lại |
| Ghi chú chính sách | không có: mọi dòng đổi nằm trong vùng xung đột |
| `make check` ngay sau khi nâng | đỏ ở bước `upgrade`, nêu đúng các dòng dấu |
| Giữ nguyên bản của kho ở cả ba tệp, rồi `make check` | **xanh** |

Đây là ca «kho đã sửa chính sách» của mục 6. Kho đã xoá các dòng `agent_guard_removals_raise_to` nằm ngay cạnh
khoá luật test, nên ba chiều đánh dấu cả đoạn, dù giá trị luật test chưa ai sửa. Giữ nguyên ba tệp thì kho
nhận công cụ mới mà giữ chính sách riêng: con số là 28 của mục 4, không phải 24. Gỡ dấu là một buổi chủ kho
ngồi chọn.

## 6. Bộ kiểm ở máy

- **`tests/run.sh`:** «All tests passed» trên `f8f703b`, và trên nhánh phát hành (mục 7).
- **`tests/e2e.sh`:** «E2E passed» trên `a5ebd95`, cây giống hệt `f8f703b` (`95a63cf`).

## 7. Đã làm và chưa làm

- Nhánh `release/0.11.1`: `tools/bump_version.py patch`, mục `## 0.11.1` với lời mở, Verified và Known gaps;
  19 mục dưới `Unreleased` chuyển xuống nguyên văn, không sửa chữ nào của PR khác. `## Unreleased` để trống ở
  trên.
- Hai phép kiểm (mục 69 và phép kiểm luật test) tìm mục changelog của chúng chỉ dưới `## Unreleased`, nên đỏ
  khi mục được chuyển xuống bản phát hành. Nay chúng đọc từ `## Unreleased` xuống tới `## 0.11.0`, như
  `tests/autonomy_card.sh` và `tests/autonomy_change.sh` đã làm với `## 0.10.4`. Thử trên một bản changelog bỏ
  mục 0.11.1: cả hai vẫn báo thiếu.
- Chưa làm: gắn thẻ (sau khi chủ kho gộp, trên commit gộp, như `repo-setup-v0.11.0`), rồi `bump_version.py
  dev` để `main` mang `0.11.2.dev0`.
- Chưa kiểm: hành vi trên GitHub thật (bật tự gộp, check `autonomy` bắt buộc, một pull request bị giữ được
  gộp theo lời người); nâng bản một kho thật rồi gộp.
