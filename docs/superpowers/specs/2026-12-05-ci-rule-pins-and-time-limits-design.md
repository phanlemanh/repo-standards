# Luật bớt check thôi báo một phiên bản ghim và một giới hạn giờ được nới

**Trạng thái:** chờ chủ kho duyệt (viết ngày 2026-12-05).
**Thuộc về:** điều 9, mục 10 của
[2026-12-04-person-calls-off-by-default-design.md](2026-12-04-person-calls-off-by-default-design.md).
**Cỡ:** một thay đổi nhỏ: hai ngoại lệ trong một hàm, bài kiểm, và chữ ở vài chỗ.

## 1. Ý định

Luật bớt check (`rules.ci_guard_removals_raise_to`, dựng ở #116) nâng một pull request lên `high` khi
một workflow hay `make check` chạy ít đi. Luật đọc chữ: một dòng của job bị bỏ **hay bị đổi** đều
tính, trừ phiên bản của một action. Vì vậy nó báo cả hai loại thay đổi không bớt gì:

- đổi một giá trị ghim phiên bản, như `KIT_TAG: v3.0.0` thành `v3.1.0`;
- tăng `timeout-minutes` của một job.

Chủ kho chọn hướng «bớt gọi người» cho điều 9. Trang này bỏ hai loại báo sai ấy và không đổi gì
khác: không chỗ nào có người được thêm hay bớt.

## 2. Số đo

Đo trên 150 lần gộp của onehub-inventory, từ 2026-11-10 00:00 đến 2026-12-04 00:00, chỉ đọc lịch sử
git ở máy (`tests/replay_tiers.py`, chính sách là khuôn hiện tại với luật test tắt).

| | Bị giữ ở `high` | Trong đó có lý do «bớt check» |
| --- | --- | --- |
| Công cụ ở `main` (5f68201) | 27 | 15 |
| Bản nháp của trang này | 24 | 9 |

Ba lần ra khỏi danh sách: #110 và #6 (chỉ đổi `KIT_TAG`), #90 (chỉ tăng `timeout-minutes` từ 40 lên
60). Ba lần khác (#164, #148, #118) mất lý do «bớt check» nhưng vẫn `high` vì chạm đường dẫn được
giữ. Năm lần thu hẹp thật vẫn bị báo: #170, #167, #156, #101, #4.

Bản nháp bỏ qua mọi thay đổi của `timeout-minutes`. Thiết kế ở mục 5 hẹp hơn (chỉ bỏ qua khi nới);
trên mẫu này hai cách cho cùng con số, vì mẫu không có lần nào giảm giới hạn giờ.

### 2.1. Đếm theo lần gọi, không theo hạng

Con số «bị giữ ở `high`» không phải là số lần chủ kho bị gọi. Trong 27 lần bị giữ, 20 lần có chữ ký
Cổng Bằng chứng của chủ kho trong chính pull request ấy: người đã có mặt vì lý do của vòng làm việc.
Trong 8 lần chỉ luật bớt check giữ:

| Pull request | Có chữ ký Cổng Bằng chứng | Hạng `high` có tự nó gọi người không | Sau trang này |
| --- | --- | --- | --- |
| #170, #167, #156 | Có | Không: người đã ở Cổng Bằng chứng | Vẫn `high` |
| #110, #6 | Không | Có | Hết gọi |
| #90 | Không | Có | Hết gọi |
| #101, #4 | Không | Có | Vẫn gọi: thu hẹp thật, chưa ai quyết |

Luật bớt check tự nó gây 5 lần gọi. Trang này bỏ 3. Hai lần còn lại là đúng chỗ cần người.

## 3. Mục tiêu, việc không làm, điều phải tránh

**Mục tiêu.** Trên cùng mẫu đo, số lần bị giữ là 24 và số lần có lý do «bớt check» là 9. Mọi thay đổi
mà luật hiện bắt đúng vẫn bị bắt.

**Không làm.**

- Không đổi mặc định của `ci_guard_removals_raise_to` (vẫn `high`).
- Không đổi câu về lời gộp trong `AGENTS.md` sinh ra, và không đổi mục 10 của `docs/seam-contracts.md`.
- Không sửa `loosens_make`.
- Không bỏ qua phiên bản nằm ở chỗ khác: trong một lệnh `run:`, trong tên ảnh của `container:` hay
  `services:`, trong một danh sách của `matrix`. Mẫu đo không có lần nào như vậy.
- Không sửa gì ở delivery-loop hay onehub-inventory.

**Điều phải tránh.** Một ngưỡng bị hạ mà không bị báo. `MIN_COVERAGE: 80` thành `70`, hay `0.8` thành
`0.5`, phải vẫn lên `high`.

## 4. Các cách đã xét

| Cách | Làm gì | Bị giữ | Vì sao chọn hay bỏ |
| --- | --- | --- | --- |
| 1. Máy đọc đúng hơn | Hai ngoại lệ ở mục 5 | 27 → 24 | **Chọn.** Không đổi chỗ nào có người, không gỡ tường nào |
| 2. Cách 1, và lời đã ghi trước pull request được tính là lời gộp | Nới điều kiện «lời đến sau khi pull request nêu hàng của thẻ» | 27 → 24 | Bỏ. Phần thêm không bớt lần gọi nào: xem dưới |
| 3. Mặc định `ci_guard_removals_raise_to: low` | Thôi giữ mọi thay đổi bớt check | 27 → 19 | Bỏ. Workflow `pull_request` chạy từ đầu nhánh, nên một pull request bớt check nới chính các check đang chấm nó, mà không ai nhìn |

Vì sao phần thêm của cách 2 không bớt gì, kiểm ngày 2026-12-05:

- Từ khi onehub-inventory bật `feature_loop.merge_on_signoff` (2026-11-26), mọi chữ ký Cổng Bằng chứng
  trong mẫu đều đến sau khi pull request đã mở. Hai chữ ký đến trước (#91, #87) đều từ 2026-11-18.
- Lệnh `gop --theo-loi` của delivery-loop (`plugins/dispatch/scripts/gop.mjs`) đọc câu ký trên đầu
  nhánh của pull request, chờ các check xanh rồi gộp. Nó không xét hạng. Một pull request `high` ký
  kèm «gộp: khi CI xanh» đã gộp được mà không gọi người lần hai.
- Lần gọi thứ hai ở #156 và #170 đến từ câu ký không mang lời gộp. Đó là lựa chọn của người ký, luật
  ở kho này không đổi được.

Chủ kho chọn cách 1 ngày 2026-12-05.

## 5. Thiết kế

Cả hai ngoại lệ nằm trong `tools/autonomy.py` của mức team
(`plugins/repo-setup/presets/_core/team/tools/autonomy.py`), ở chỗ luật so một workflow với chính nó
ở điểm nhánh tách ra (`_workflow_parts`, `loosens_workflow`). Mọi thứ khác của luật giữ nguyên.

### 5.1. Một giá trị ghim phiên bản

Một dòng dạng `khoá: giá trị` mà giá trị là một phiên bản đủ ba phần số thì được so mà không tính
giá trị, như luật đã làm với phiên bản sau `@` của một action.

- **Là phiên bản:** `v3.5.0`, `3.12.1`, `"1.2.3"`, `'v2.0.0'`, `1.2.3-rc.1`. Chữ `v` đầu và dấu nháy
  quanh là tuỳ; sau ba phần số được có một đuôi gồm chữ, số, dấu chấm, dấu cộng, dấu gạch.
- **Không là phiên bản:** `80`, `0.8`, `20` (ít hơn ba phần số), `main`, `latest`, `postgres:16.2.0`.
- **Khoá nào cũng được**, ở phần ngoài `jobs:` cũng như trong một job (`env`, `with`).
- Đổi một giá trị ghim thành thứ không phải phiên bản (`KIT_TAG: v3.5.0` thành `KIT_TAG: main`), hay
  ngược lại, vẫn là một dòng bị đổi và vẫn bị báo.

Vì sao ba phần số: một ngưỡng là một số, và một số không bao giờ có hai dấu chấm. Điều kiện này giữ
«điều phải tránh» ở mục 3 mà không cần danh sách tên khoá.

### 5.2. Một giới hạn giờ được nới

Trong một job, các dòng `timeout-minutes:` được bỏ khỏi phép so khi giới hạn không bị siết:

- bản mới không còn dòng `timeout-minutes:` nào trong job ấy (gỡ giới hạn); hoặc
- số dòng bằng nhau, mọi giá trị là số nguyên, và theo thứ tự xuất hiện mỗi giá trị mới lớn hơn hoặc
  bằng giá trị cũ.

Mọi trường hợp khác so như hiện nay: một giới hạn bị giảm, số dòng lệch nhau, hay một giá trị không
phải số nguyên (một biểu thức `${{ … }}`) đều là dòng bị đổi và bị báo.

Vì sao vẫn báo khi giảm: một job không chặn gộp (như `e2e-db` trên pull request của onehub-inventory)
bị cắt còn 1 phút thì đỏ mà không ai phải nhìn, tức mất tín hiệu của nó.

### 5.3. Lỗ hổng đã biết

- Hạ một giá trị ghim xuống bản cũ hơn, có ít check hơn, không bị báo. Cùng loại với lỗ hổng sẵn có
  của phiên bản action.
- Thêm một dòng `timeout-minutes:` mới vào một job đang không có không bị báo, như hiện nay: luật chỉ
  báo dòng được thêm khi đó là bộ lọc của trigger, `if:` hay `continue-on-error`.

## 6. Chữ phải đổi theo

- `governance/autonomy.yaml.tmpl` của mức team: lời chú thích trên `ci_guard_removals_raise_to` nói
  thêm rằng một phiên bản ghim mới và một giới hạn giờ được nới không phải là bớt. **Dòng ngay trên
  khoá giữ nguyên từng byte** (`  # not. The rule reads text: a recipe emptied in place is not seen.`),
  để chính sách của kho đã tự đặt khoá ấy gộp khi nâng bản mà không sinh dấu xung đột.
- Lời chú thích đầu `tests/narrow_high.sh` (mục 68) và chuỗi tài liệu của hai hàm.
- `CHANGELOG.md`, dưới `## Unreleased`: một mục mới, kèm điều gì đổi khi nâng bản (mục 8).
- Trang 2026-12-04: hàng 9 của mục 10 ghi «Đã dựng», dòng trạng thái và mục 2.7 trỏ sang trang này.
- `docs/setup-principles.md`: sửa nếu trang ấy tả luật bớt check ở mức chi tiết này; người dựng đọc
  rồi quyết.

## 7. Bài kiểm

Thêm vào mục 68 (`tests/narrow_high.sh`), mỗi ca đỏ trước khi sửa mã.

Ở lại hạng mặc định (68b):

- `KIT_TAG: v3.0.0` thành `v3.1.0` trong `env` của một job;
- một giá trị ghim có nháy, và một giá trị có đuôi (`1.2.3-rc.1`);
- một giá trị ghim ở phần ngoài `jobs:`;
- `timeout-minutes: 40` thành `60`;
- gỡ dòng `timeout-minutes:` của một job.

Lên `high` (68c):

- `MIN_COVERAGE: 80` thành `70`, và `0.8` thành `0.5`;
- `KIT_TAG: v3.0.0` thành `KIT_TAG: main`;
- `timeout-minutes: 60` thành `1`;
- `timeout-minutes` thành một biểu thức;
- một giá trị ghim đổi cùng lúc với một bước bị bỏ.

Sau khi dựng, chạy lại `tests/replay_tiers.py` trên đúng khoảng ở mục 2 và ghi con số vào trang
2026-12-04: phải là 24 lần bị giữ, 9 lần có lý do «bớt check». `bash tests/run.sh` và
`bash tests/e2e.sh` xanh.

## 8. Khi nâng bản

- Không gì vỡ. Kho nâng bản được gọi ít hơn: đổi một giá trị ghim hay nới một giới hạn giờ trong
  workflow không còn lên `high`.
- Job CI chấm hạng bằng bản `tools/autonomy.py` ở nhánh gốc, nên chính pull request nâng bản còn được
  chấm theo cách đọc cũ.
- Lời chú thích trên khoá trong `governance/autonomy.yaml` đổi; chính sách đã tự đặt khoá gộp sạch.

## 9. Để người dựng quyết

- Tên hằng và cách tách hàm, miễn `loosens_workflow(old, new)` giữ chữ ký và vẫn là hàm thuần.
- Cách đưa các dòng mới vào workflow của ca kiểm (sửa workflow sinh ra tại chỗ, hay một tệp riêng).
- Câu chữ của lời chú thích và của mục `CHANGELOG.md`, trong các ràng buộc ở mục 6.

## 10. Điều đã thấy mà không sửa

- Điều kiện «lời phải đến sau khi pull request nêu hàng của thẻ» (mục 10 của `docs/seam-contracts.md`)
  chỉ được giữ bằng lời: `gop --theo-loi` không kiểm thứ tự. Mẫu đo không có lần nào trái điều kiện
  sau 2026-11-26.
- `tests/replay_tiers.py` đếm hạng, không đếm lần gọi. Muốn đo «bớt gọi người» cho đúng thì phải đọc
  thêm chữ ký trong `_acceptance/*/decisions.jsonl` và giờ mở pull request, như bảng ở mục 2.1.
