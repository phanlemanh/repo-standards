# Sẵn sàng phát hành 0.11.0: kiểm trước khi gắn thẻ

Ngày 2026-12-01 (UTC), viết cho bản phát hành `repo-setup` 0.11.0. Kiểm `main` tại `96e4e91` (gộp PR 104),
phiên bản `0.10.6.dev0`, bản phát hành trước là `0.10.5`. Làm theo trình tự của
[lượt kiểm 0.10.5](2026-11-26-release-readiness-0.10.5.md). Không ghi gì vào `design-ci-probe`,
`onehub-inventory` hay `design-assembly` thật; không chạy `git fetch` ở kho nào trong ba kho ấy.

## 1. Kết luận

**Phát hành được.** Lượt kiểm không tìm ra lỗi nào chặn bản này.

- Phía máy xanh hết: `tests/run.sh`, `tests/e2e.sh` cho cả 17 tổ hợp cùng hai ca nâng bản, và lượt
  «Test plugin» trên `main` (5 job, gồm `e2e`).
- Hai lượt thử nâng bản trên bản sao đều tới được `make check` xanh. `design-ci-probe` sạch, không cần việc
  tay nào. `onehub-inventory` có năm tệp bị đánh dấu; giữ nguyên bản của kho ở cả năm thì xanh ngay.
- Chỗ nối với `design-assembly` thật đứng vững ở bản 0.95.0, mười bản sau bản mà hợp đồng mối nối đã đọc.
- Mọi PR đổi hành vi đều có mục trong `CHANGELOG.md` kèm «What breaks on upgrade». Lượt thử không thấy
  điều gì xảy ra khi nâng mà changelog chưa nói.

Số bản là 0.11.0, không phải 0.10.6: đợt này có tính năng mới và có luật đỏ mới làm một số mô hình đang xanh
thành đỏ. Chủ kho chưa nói số bản; đây là đề xuất của phiên, đổi được trước khi gắn thẻ.

Điều nên xem trước khi gắn thẻ, vì sau khi phát hành thì đổi chúng là thêm một lần phá vỡ: sáu lựa chọn ở
cuối mục 2.3 của [đề bài trạng thái bản ghi](../superpowers/specs/2026-11-30-record-states-and-planned-actions-design.md),
luật «`own` đứng cạnh `scope` là đỏ», và việc dòng lệnh không thắng sổ `.repo-setup.json`.

## 2. `main` và CI

| Lượt | Commit | Kết quả |
| --- | --- | --- |
| «Test plugin» 46551206780 | `96e4e91` (PR 104) | Xanh: `offline` (macOS, Ubuntu), `validate`, `e2e`, `check`. 33 phút 39 giây |
| Hai lượt trước trên `main` | PR 103, 102 | Xanh |

## 3. Bộ kiểm ở máy

- **`tests/run.sh`:** «All tests passed», 72 mục, trên cây của PR 104 (giống hệt `96e4e91`). Các mục mới của
  đợt này: 58 (mô hình mẫu), 59 (tách tệp phép kiểm), 60 (`scope`, `status`), 61 (trạng thái bản ghi),
  62 (hình mô hình), 63 (tách bảng thuật ngữ).
- **`tests/e2e.sh`, danh sách mặc định, một lượt:** cả 17 tổ hợp và hai ca nâng bản (`python` từ 0.10.5,
  `ts-node` từ 0.7.0) đều qua, không tệp nào bị đánh dấu. 17 phút 47 giây.

**Lượt đầu đỏ, lượt chạy riêng xanh.** Lượt `e2e` thứ nhất dừng ở `react-vite:none:none:design`: bài
`tests/App.test.tsx` của màn mẫu hết giờ chờ ở `findAllByText` trong khi màn còn hiện khung chờ. Lượt ấy
chạy cùng lúc với `npm ci` và `make check` của bản sao `onehub-inventory` trên cùng máy. Chạy lại khi máy
rảnh thì tổ hợp ấy qua, và CI xanh trên đúng cây này. Kết luận của phiên: máy bận, không phải lỗi của mã;
căn cứ là một lượt chạy lại, chưa phải một phép đo.

### 3.1. Chỗ nối với design-assembly thật

Bản chép `~/dev/design-assembly` tại `origin/main` `98aedb9` (đọc từ nhánh theo dõi có sẵn ở máy), plugin
**0.95.0**. Bản mẫu dữ liệu của hợp đồng mối nối đọc ở 0.85.0. Một kho `react-vite` có `design`, bậc `team`,
dựng và cài như `e2e`, rồi `node plugins/design-assembly/scripts/adopt.mjs --target <kho> --starter --json`.

| Bước | Kết quả |
| --- | --- |
| `make check` trước khi gọi | xanh (10 bước) |
| `adopt --starter` | thoát 1: sổ đã đặt, còn câu chờ người (`font-licence`, `conformance-level`, `source-color`, …). `failing` rỗng |
| `make check` sau khi gọi | xanh (11 bước). Cổng `design-assembly`: 33 quyết định, 40 phép kiểm; 18 bài trình duyệt qua |
| `doctor --json` | 100; `design_ledgers`: `missing` rỗng, `stamp` `0.95.0` |

**Chưa chạy tới:** phép kiểm `screen-actions` của plugin không lên tiếng trên kho vừa dựng, nên việc nó nối
màn với bảng thao tác mẫu (`ontology/actions.yaml` của PR 98) chưa được thấy chạy. Lượt thử chỉ cho biết
mô hình mẫu không làm cổng của plugin đỏ.

## 4. Thử nâng bản trên bản sao

Cả hai kho đang ở `0.10.3`, nên đây là lượt nâng `0.10.3` → `0.10.6.dev0`, qua hai bản đã phát hành.
Mỗi kho: `npm ci`, `make check` lúc chưa nâng, `python3 <main>/plugins/repo-setup/scripts/apply.py --json`,
rồi `make check`.

### 4.1. `design-ci-probe` (`react-vite`, `design`, `team`)

Clone từ GitHub (chỉ đọc), commit `a4458ed3`. `make check` lúc chưa nâng: xanh.

| | Kết quả |
| --- | --- |
| Mã thoát | 0 |
| `created` (11) | chín tệp của 0.10.4 và 0.10.5, cùng `tools/ontology_checks.py` và `tools/ledgers_glossary.py` của bản này |
| `updated` (17) | gồm `tools/ontology_actions.py`, `tools/ontology_codegen.py`, `tools/wiki_lint.py`, `tools/ledgers.py`, `ontology/entities/_template.yaml`, kỹ năng `ontology-add` |
| `merged` (2) | `AGENTS.md`, `governance/autonomy.yaml` (gộp sạch) |
| `marked` | không có |
| `skipped` (3) | `ontology/actions.yaml`, `ontology/roles.yaml`, `ontology/entities/Item.yaml`: «sample code: laid when its layer arrives, not by a later run» |
| `make check` ngay sau khi nâng | **xanh** (10 bước, 18 bài trình duyệt), không cần bước định dạng |
| `doctor` | 98: hỏng `design_actions` |

Lỗi L1 của bản trước (nâng sạch mà đỏ ở `prettier`) không còn. `doctor` mất hai điểm đúng như mục «A
repository with screens has a table of actions from birth» nói: kho đã có lớp `design` từ trước phải tự thêm
bảng thao tác.

### 4.2. `onehub-inventory` (`ts-node`, `modular-monolith`, `ai`, `team`)

`git clone ~/dev/onehub-inventory`, commit `6038c5d4`. `make check` lúc chưa nâng: xanh (12 bước).

| | Kết quả |
| --- | --- |
| Mã thoát | 1 |
| `created` (11) | như `design-ci-probe` |
| `updated` (10) | gồm `tools/ledgers.py`, `mk/derived.mk`, luật và kỹ năng của `ontology/` |
| `merged` (3) | `README.md`, `ontology/entities/_template.yaml`, `tools/ontology_codegen.py` |
| `marked` (5) | `.claude/settings.json`, `AGENTS.md`, `governance/autonomy.yaml`, `tools/wiki_lint.py`, `tools/ontology_actions.py` |
| `removed` (8) | mã mẫu kho đã xoá từ lâu; không tạo lại |
| `make check` ngay sau khi nâng | đỏ ở bước `upgrade`, nêu đúng các dòng dấu |
| Giữ nguyên bản của kho ở cả năm tệp, rồi `make check` | **xanh** (12 bước) |

Bốn tệp đầu đã bị đánh dấu ở lượt thử 0.10.5, với cùng lý do: kho tự sửa đúng chỗ mẫu đổi. Tệp thứ năm là
mới: kho giữ bản phép kiểm của riêng nó trong `tools/ontology_actions.py` (bốn chỗ xung đột), còn bản này
chuyển phép kiểm sang `tools/ontology_checks.py`. Mục «The model checks have a file of their own» đã nói
trước điều này, và nói giữ nguyên tệp của kho là một lựa chọn đúng: phép kiểm của kho tiếp tục chạy,
`tools/ontology_checks.py` nằm đó không dùng.

Việc chủ kho ấy phải quyết vẫn như bản trước: phần 5.3 có áp vào kho ấy không. Thêm một việc mới, khi kho
ấy muốn về bộ kiểm chung: bộ kiểm chung báo 127 lỗi trên mô hình của nó (66 chỗ thực thể thiếu câu trả lời
cho tạo, xem, sửa, gỡ; 13 chỗ vai «của tôi» thiếu quan hệ `own: true`; 7 chỗ quan hệ thiếu câu trả lời;
9 thuộc tính kiểu `json` mà bộ kiểm chung chưa có; 32 lỗi chưa phân loại). Không lỗi nào đến từ luật mới
của bản này.

## 5. CHANGELOG

Các PR đã gộp từ `0.10.5` (`a47b70d`..`96e4e91`):

| PR | Việc | Có mục? | Mục nói gì xảy ra khi nâng? |
| --- | --- | --- | --- |
| 94 | Đổi số phiên bản sang dev | không cần | |
| 95, 97 | Tài liệu trong `docs/` | không cần | |
| 96 | Hợp đồng mối nối cho mô hình nghiệp vụ | có | có: không đổi hành vi |
| 98 | Mô hình mẫu của lớp `design`, `doctor` chấm `design_actions` | có | có; lượt thử 4.1 khớp |
| 99 | Tách `tools/ontology_checks.py` | có | có; lượt thử 4.2 khớp |
| 100 | `status: planned` và `scope` | có | có |
| 101 | Trạng thái của bản ghi | có | có |
| 102 | Hai lỗi sập trên mô hình méo | có | có |
| 103 | Sáu lỗi đã biết | có, sáu mục | có |
| 104 | Danh sách tên ở chỗ của mapping | có | có |

Không khoảng trống nào được tìm ra. Bản phát hành thêm một đoạn mở đầu, mục `### Verified` và mục
`### Known gaps` vào phần 0.11.0, và không sửa lời của PR nào.

## 6. Đã làm và chưa làm

**Đã làm, chỉ trong scratchpad của phiên:** bản sao hai kho, bản chép design-assembly, các kho dựng thử.
Tất cả bị bỏ đi sau lượt kiểm.

**Trên nhánh `release/0.11.0`:** số bản 0.11.0 ở hai tệp, phần 0.11.0 của `CHANGELOG.md`, mục «Upgrading a
repository» trong `plugins/repo-setup/README.md` (việc nhanh của F2 trong bản rà UX), và báo cáo này.

**Chưa làm (ngoài phạm vi phiên này):**

- Một lượt nâng thật lên bản này, được gộp, ở một kho thật.
- Lượt thử trên GitHub thật ở `design-ci-probe` (luật nhánh, nhãn, sổ việc ngoài kho).
- Chạy các lệnh cài mà lượt nâng in ra: chúng nâng mọi gói dev của kho, việc chủ kho nên tự quyết.
- Đọc lại danh sách khoá design-assembly đọc ở bản 0.95.0: bản mẫu vẫn ở 0.85.0.
- Thẻ, bản phát hành trên GitHub, và commit đưa `main` sang bản dev kế tiếp: chờ chủ kho.
