# Hợp đồng mối nối với design-assembly và delivery-loop

Ngày 2026-11-20. Trạng thái: máy viết từ phép rà mối nối ở
[tổng kết sau 0.10.1](reports/2026-11-20-progress-after-0.10.1.md), mục 8. Trang này nêu điều setup
hứa ở mỗi chỗ nó gặp hai công cụ kia, và bài kiểm nào ghim lời hứa đó **từ phía kho này**. Setup không
chạy công cụ nào của hai bên kia từ script của mình ([ranh giới ba kho](three-repo-boundaries.md)); một
mối nối ở đây là một cái tên hay một dạng dữ liệu mà hai bên cùng dùng. Từ ngày 2026-11-22 có hai ngoại
lệ đã nêu: kỹ năng `new` và `adopt` gọi kỹ năng của design-assembly (mục 6), và `doctor.py` đọc vài tệp
design-assembly để lại trong kho được kiểm (mục 7). Từ ngày 2026-11-30, mục 9 ghi chiều ngược lại: mô
hình nghiệp vụ của kho này mà design-assembly đọc.

Đổi một dòng của trang này là đổi điều công cụ khác dựa vào: ghi vào `CHANGELOG.md`, mục «What breaks
on upgrade», và báo bên kia.

## 1. `-include mk/*.mk` và bốn danh sách của make

**Bên định nghĩa:** kho này. **Bên dùng:** design-assembly (`mk/design-assembly.mk`), và mọi lớp khác.

Mỗi `Makefile` của preset đọc mọi tệp `mk/*.mk` của kho (`-include mk/*.mk`). Một tệp như vậy thêm
tên đích vào một trong bốn danh sách, và setup hứa:

| Danh sách | Setup hứa | Bài kiểm |
| --- | --- | --- |
| `CHECK_TARGETS` | Chạy trong `make check-quick`, tức tầng nhẹ của CI ở mọi lần đẩy, nằm sau ô bắt buộc `check`. Đích đỏ thì `check` đỏ | 51c |
| `HEAVY_TARGETS` | Chạy trong `make check-heavy`, tầng nặng, khi PR rời bản nháp và đầu vào đổi. Không chạy ở tầng nhẹ | 51c, 49e |
| `DERIVED_TARGETS` | Chạy trong `make derived`, trước `make test` và trước tầng nặng trên một checkout sạch | 48a, 51c |
| `DERIVED_FILES` | Tệp được vẽ ra, không vào git: một bản trong git làm `make check` đỏ (`derived-untracked`), khi dòng đầu của nó mang dấu của tệp vẽ ra: `sha256:` với tệp không phải markdown, dòng dấu của `tools/ledgers.py` với tệp `.md`. Tệp không có dấu là tệp của kho, và không đỏ | 48c, 51c |

Một tệp riêng của kho nằm đúng chỗ một tệp `mk/` của setup mà không nối các đích đó thì lượt cài thoát
mã 1 và nêu tên chúng (51b).

## 2. `tools/design-assembly/affected.mjs --json`

**Bên định nghĩa:** design-assembly. **Bên dùng:** `tools/ui_select.mjs` của lớp `design`.

`ui_select.mjs` gọi `node tools/design-assembly/affected.mjs --json [--base <commit>]` chỉ trên một
pull request trong CI, và chỉ khi tệp đó có. Nó đọc đúng các khoá sau, không khoá nào khác:

| Khoá | Dạng | Dùng làm gì |
| --- | --- | --- |
| `all` | `true` hay `false` | `true`: chạy mọi bài |
| `why` | danh sách `{file, reason}`, `file` có thể là `null` | Lý do in ra khi chạy mọi bài |
| `screens` | danh sách `{route}` | Các màn thay đổi chạm tới |
| `grep` | chuỗi mẫu, hay `null` khi không màn nào | Mẫu chọn bài trình duyệt |

Thiếu tệp, thoát mã khác 0, không in JSON, hay một khoá sai dạng: chạy mọi bài, và in lý do. Không biết
thì chạy trọn bộ. Đọc lại bên design-assembly ngày 2026-11-20 (plugin 0.21.0): `affected.mjs` in đúng
bốn khoá này, thoát 0 khi có câu trả lời và 2 khi gọi sai.

Bài kiểm: 49h chạy `ui_select.mjs` với các bản thay thế của `affected.mjs`; 51d ghim rằng bốn khoá ở
bảng trên là đúng những khoá `ui_select.mjs` đọc.

## 3. Tên ô CI: `check`, `autonomy` và `gate`

**Bên định nghĩa:** kho này. **Va tên với:** delivery-loop (ô của kit cũng tên `gate`).

- `check`: job tổng của `ci.yml` ở mọi preset, đứng cho mọi tầng. Luôn là của setup.
- `autonomy`: job giữ hạng của `.github/workflows/autonomy-gate.yml`, có ở mọi kho bậc `team` từ
  0.11.1. Là của setup.
- `gate`: từ 0.11.1 là của kho, có lớp `github-agents` hay không: `governance/autonomy.yaml` nhận nó
  làm `proof.check` hay dưới `required_checks` (51a). Trước 0.11.1 nó là job của `pr-pipeline.yml`;
  một `pr-pipeline.yml` cũ còn job ấy thì tên vẫn là của setup cho tới khi kho nâng bản.

Vì sao không đặt job của setup tên `gate`: ngày 2026-12-01, khi đưa job ấy vào lõi bậc `team`, tên
`gate` sẽ va với ô của kit ở mọi kho bậc `team`, không chỉ kho có `github-agents`.

Bài kiểm: 51a; 51e ghim tên các job trong các tệp workflow; 64.

## 4. `_acceptance/**` và `LO-TRINH.html` không phải đầu vào của tầng nặng

**Bên định nghĩa:** kho này. **Bên dùng:** delivery-loop, nơi ghi các tệp đó.

`HEAVY_NOT_INPUTS` của `ci.yml` ở mọi preset có `_acceptance/**` và `LO-TRINH.html`, và
`tools/ci_inputs.py` dùng cùng danh sách khi biến đó không có. Một PR chỉ đổi các tệp đó dùng lại lượt
nặng xanh có cùng đầu vào. Setup không đọc nội dung các tệp đó.

`LO-TRINH.html` là trang lộ trình delivery-loop vẽ lại trong commit chữ ký. Nó có tên trong danh sách
từ ngày 2026-11-21 ([issue 71](https://github.com/phanlemanh/repo-standards/issues/71)): trước đó commit
chữ ký đổi khoá, và tầng nặng chạy lại trên một cây không đổi mã. Chỉ tệp đúng tên đó ở gốc kho được
bỏ qua; một trang `.html` khác, hay một tệp cùng tên trong thư mục con, vẫn là đầu vào. `PRODUCT-MAP.md`
đã được `*.md` ở gốc che.

Kho nào có bài tầng nặng đọc trang lộ trình thì bỏ tên đó khỏi `HEAVY_NOT_INPUTS` trong `ci.yml` của
mình. Không bài kiểm nào ở đây biết một kho có bài như thế.

Bài kiểm: 49a (tệp nào là đầu vào theo danh sách mặc định), 49c (khoá đầu vào bỏ qua `_acceptance/`),
49f (dòng `HEAVY_NOT_INPUTS` của mọi preset đúng là danh sách mặc định); 51e ghim hai tên ở trên trong
dòng đó.

## 5. Chưa có hợp đồng

- **Cách gộp PR.** delivery-loop cần merge commit; `tools/github_setup.py` mặc định squash và không
  lưu lựa chọn, nên một lượt chạy quên `--merge-method merge` đưa kho về squash. Lưu vào
  `governance/autonomy.yaml` là đổi luật chơi: chủ kho quyết.
- **Không bài kiểm nào chạy công cụ thật của bên kia.** Mọi bài ở trang này dùng bản thay thế: chúng
  ghim lời hứa của phía này, không chứng minh bên kia giữ phần của mình. Ba mục sau cũng vậy: chỉ lượt
  thử cuối của đề bài 0013 bên design-assembly chạy cả hai plugin thật.

## 6. Lời gọi design-assembly

**Bên định nghĩa:** design-assembly: cờ `--starter` của lối `init` (đề bài 0019 của nó) và của lối
`adopt` (quyết định 0085), `audit`, `new`, `upgrade`. **Bên gọi:** ba kỹ năng của kho này. Plugin ghi bộ sổ thiết kế; kho này chỉ gọi. Mẫu dữ
liệu đọc ở design-assembly 0.110.0 (commit `d7fc6d5`), ngày 2026-12-02; lần đọc trước ở bản 0.59.0,
ngày 2026-11-25: `tests/fixtures/design-assembly/seam.json`.

| Chỗ gọi | Gọi gì | Khi nào |
| --- | --- | --- |
| `/repo-setup:new`, chặng 6, bước 4 | `/design-assembly:init` với `--starter` (từ ngày 2026-12-02; trước đó `/design-assembly:adopt` với `--starter`) | Kho có màn hình (lớp `design`, stack `react-vite`, hay `package.json` khai `react`, `next`, `vue`, `svelte`) và phiên có plugin; sau các lệnh cài và bước viết miền, trước `next_commands.verify`. Kho không có sàn: plugin nói chưa có sàn, không đặt gì, câu `repo-declares` vẫn chờ |
| `/repo-setup:new`, chặng 8 | Mời một lần đi tiếp, ngay hay để sau: `/design-assembly:adopt` khi kho dựng với màu thương hiệu (câu trả lời `brand_primary`), `/design-assembly:new` ở các kho khác | Khi bước 4 đã đặt sổ |
| `/repo-setup:adopt`, bước 4c | `/design-assembly:init` không `--starter` (có người), rồi theo lối nó chỉ: `adopt` thì chạy `/design-assembly:adopt` không `--starter` (nó chạy `audit` trước); `new` hay `upgrade` thì không bắt đầu ở đây mà mời một lần trong báo cáo, ngay hay để sau; `nothing` thì nói một dòng điều plugin in ra. Không thêm chỗ dừng nào | Kho có màn hình, mọi stack; phiên có plugin; Makefile đã đọc `mk/*.mk` |
| `/repo-setup:doctor` | Chỉ tới `/design-assembly:adopt` hay `/design-assembly:upgrade`; với hai phép `design_assembly_*`, tới `/design-assembly:init` (rồi `decide`, rồi `init` lần nữa). Không tự viết phần của plugin | Mục 7 |

Lời gọi đứng sau lệnh cài vì linh kiện và `@axe-core/playwright`, hai thứ plugin đọc để đặt sổ linh kiện
và bảng bề rộng màn, chỉ tới cùng lệnh cài; và đứng trước bước kiểm để bước kiểm chạy cả cổng của
plugin. Không cờ nào khác được truyền (`--conformance-level`, `--product-type`, `--record`, `--hold`,
`--replace` là lời của người): mọi lựa chọn chỉ người làm được nằm trên hàng chờ của plugin, và máy
không trả lời câu hỏi của nó.

Mã thoát của `init --starter`, như kỹ năng xử lý:

| Mã | Plugin nói | Kỹ năng làm |
| --- | --- | --- |
| 0 | Đã đặt bộ sổ lúc ra đời, không gì chờ người | Đi tiếp |
| 1 | Đã đặt, còn câu chờ người trên hàng chờ (`repo-declares`, câu của bước «plugs», lối đi tiếp) | Không phải lỗi; đi tiếp |
| 2 | Gọi sai, hoặc một tệp nó gộp vào không đọc được; không ghi gì | Nói một dòng điều plugin in ra; đi tiếp |

`init --starter` chạy `adopt --starter` bên trong, nên mọi điều dưới đây về `adopt --starter` vẫn đúng.

Màu thương hiệu không phải lý do của mã 2. Từ quyết định 0087 của design-assembly (bản 0.36.0, vào
nhánh chính của plugin ngày 2026-11-22), `adopt --starter` đặt bộ sổ lúc ra đời cả ở kho mà vai màu chính có sắc riêng hay đã nhận giá trị
trước đó, ghi mọi giá trị là của kho, và thoát 1 khi còn câu chờ. Bản 0.35.0 còn từ chối kho ấy bằng mã 2.

Lời mời ở chặng 8 chọn theo câu trả lời `brand_primary` mà kho này giữ, không theo dòng `next:` của
plugin: sau `adopt --starter`, dòng ấy nêu `/design-assembly:adopt` ở cả kho sàn xám lẫn kho có màu thương
hiệu. Điều khác nhau là dòng «kho ra đời» trong `status` của plugin: kho có màu thương hiệu được nói là
bộ hướng dẫn không dành cho nó, nên lời mời là `adopt`, nơi người xác nhận màu ấy và các câu còn chờ.

Phiên không có plugin thì kỹ năng nói một dòng thiếu gì và cách cài, rồi đi tiếp; không dừng.

**Một bên ghi phần khai plugin: `init` của plugin.** Từ bản 0.82.0 (đề bài 0019 của
plugin, ngày 2026-11-29), kỹ năng `init` của plugin viết: một công cụ dựng kho gọi
`init.mjs --target <repo> --starter` ngay sau khi đặt sàn. Lời gọi ấy chạy `adopt.mjs --starter` như
trên, rồi bước «plugs», và đặt lên hàng chờ câu `repo-declares`: kho khai cho cả đội những plugin và máy
chủ nào. Chỉ sau khi chủ kho trả lời câu ấy, `init` mới gộp phần khai vào `.claude/settings.json` và
`.mcp.json`; mục đã có trong tệp được giữ nguyên từng byte, mục nói khác thì được báo là giữ, không bị
ghi đè hay gỡ. Mã thoát vẫn 0, 1, 2 cùng nghĩa. Mục plugin khai cho chính nó trùng đúng mục setup ghi
(`design-assembly@design-assembly`, chợ `design-assembly` từ `phanlemanh/design-assembly`).

Chủ kho đã trả lời ngày 2026-12-02 («Chỉ design-assembly khai»,
đề bài `docs/superpowers/specs/2026-12-02-design-system-from-setup-design.md` (PR 118), mục 6): `init` của plugin là
bên duy nhất ghi mục ấy. Đến bản 0.11.x, setup tự ghi nó vào mọi kho có lớp `design` trước khi chủ kho
được hỏi, nên ở kho setup dựng, lời từ chối `repo-declares` không có tác dụng.

Từ bản này:

- Kho dựng mới không có gì của plugin trong `.claude/settings.json`, có lớp `design` hay không; chỉ mục
  repo-standards khi có `--var marketplace`. Bản ghi `.repo-setup.json` của nó có
  `design_assembly_entry: plugin`.
- Kho dựng trước bản này (bản ghi không có khoá ấy): lượt chạy đầu ở bản này ghi khoá. Khoá là `setup`
  chỉ khi bản ghi đã có lớp `design` và `.claude/settings.json` hôm nay thật sự bật plugin (kho dựng từ
  0.10.5 đến 0.11.x): lượt nâng bản giữ mục như cũ, không gỡ. Mọi kho khác là `plugin`, kể cả kho có lớp
  `design` dựng từ 0.10.4 trở về trước (setup chưa từng ghi mục ở đó) và kho đã tự gỡ mục: lượt nâng bản
  không ghi mục mới. Mẫu vẫn dùng chỗ giữ chỗ `plugins_enabled`, và với kho ấy nó vẽ đúng điều bản cũ
  đã ghi, nên lượt nâng tìm được bản gốc; chỗ cũ `plugin_settings` vẫn vẽ đúng điều các bản đến 0.10.4
  đã ghi.
- Mục `init` ghi sau đó là của kho với setup: lượt nâng bản không gỡ nó.

Bài kiểm: 51h (kho mới không có mục của plugin, và ghi `design_assembly_entry`), 51i (nâng cấp một
`settings.json` để nguyên và một tệp đã sửa của kho dựng trước; kho mà bản 0.11.x đã ghi mục giữ mục;
mục `init` ghi không bị gỡ), 51j (chỗ của
lời gọi trong ba kỹ năng, mã thoát, lời mời, không cờ nào nói thay người; câu về mã 2 của kỹ năng mang đúng
nghĩa mẫu dữ liệu đọc từ plugin, nên đọc lại mẫu ở một bản đổi nghĩa ấy thì bài đỏ).

## 7. Bộ sổ lúc ra đời và dấu bản công cụ

**Bên định nghĩa:** design-assembly: cột «From birth» của hợp đồng, và `design/tool-stamp.json`. **Bên
đọc:** `plugins/repo-setup/scripts/design_ledgers.py`, gọi từ `doctor.py`.

Bảy sổ một kho có từ lúc ra đời, theo design-assembly 0.110.0 (không đổi từ bản 0.59.0):

- `design/decisions.yaml`
- `design/tokens.json`
- `design/component-registry.json`
- `design/column-types.json`
- `design/states.json`
- `design/screen-sizes.json`
- `design/screens.yaml`

Sổ chỉ có khi có mục đầu (bản thiết kế, sổ cột, sổ bộ phận, sổ nhập kho, sổ nguồn, trang kiểu màn)
không tính là thiếu.

Một sổ lúc ra đời mà plugin giữ ở dạng khác cũng không tính là thiếu (từ ngày 2026-12-02, đọc ở
design-assembly 0.110.0):

- **Ngoài git:** dữ liệu công cụ của plugin, `design/theme.json`, có một phép kiểm kiểu `untracked` nêu
  tệp ấy. Plugin vẽ lại tệp trước khi ai đọc, nên một bản checkout sạch không có nó trên đĩa.
- **Dạng thư mục:** sổ màn là thư mục `design/screens/` có `_shared.yaml`, như hợp đồng của plugin cho
  phép.

- **Giữ theo lối riêng của kho:** sổ trạng thái màn (`design/states.json`) giữ quyết định `state-matrix`,
  sổ loại cột (`design/column-types.json`) giữ `display-kind` (plugin tự nối hai cặp này, ở `apply.mjs`
  và `adopt.mjs`). Kho mà `design/decisions.yaml` có dòng của quyết định ấy với một bằng chứng của riêng kho
  thì giữ luật ấy ở một chỗ của mình; sổ không tính là thiếu, và viết tay sổ ấy sẽ thành nguồn thứ hai
  của cùng luật. Bằng chứng là phép soát viết đúng một dạng của plugin (`checks.md`): `test:` hay `e2e:`
  kèm tệp có mặt và nêu `decision:<id>`; `tool:` kèm tệp có mặt, không phải công cụ của plugin
  (`tools/design-assembly/`); `eslint:` kèm tên luật. Dòng `kind: judgment`, phép soát sai dạng (`x`,
  `null`, một lời chú) hay tệp không có thì không tính. Đo trên onehub-inventory ngày 2026-12-02: không lệnh nào của plugin
  0.111.0 ghi được hai sổ ấy ở kho đã adopt.

`doctor.py` chỉ đọc các điều ấy từ tệp; nó vẫn không chạy gì của plugin. Không đọc được
`design/theme.json` thì không đoán: mọi sổ không có trên đĩa vẫn bị nêu. Ca đo: bản chép sạch của
onehub-inventory trước đây bị nêu năm sổ thiếu; nay còn ba, đúng ba sổ nó thiếu thật.

`doctor.py`, ở kho có lớp `design` hay kho đã có dấu bản công cụ, in một khối không tính điểm và khoá JSON
`design_ledgers`: `missing` (sổ lúc ra đời không có, chỉ tới `/design-assembly:adopt`), `stamp` (khoá
`version` của dấu bản), `installed` (bản plugin đã cài, do bên gọi đưa qua `--design-assembly-version`;
kỹ năng lấy từ `claude plugin list --json`), `behind` (dấu bản cũ hơn bản đã cài; null khi một trong hai
không biết), `next` (`/design-assembly:upgrade` khi `behind`). Nó chỉ đọc tệp; không chạy gì của plugin,
không tìm plugin trên máy.

Kho này không ghi tệp nào trong bảy sổ, dấu bản, `tools/design-assembly/` hay `mk/design-assembly.mk`:
mỗi sổ một người ghi. Cũng không ghi `tests/e2e/floating-parts.spec.ts`: từ bản 0.57.0, `adopt --starter`
đặt tệp kiểm ấy ở kho có trình duyệt kiểm thử (`@playwright/test`) mà chưa có nó, và thư mục `tests/e2e`
là `testDir` của sàn. Kho chưa có món nào từ nguồn ngoài thì tệp không khai bài nào. Và không ghi
`.claude/rules/design-assembly.md`, trang luật plugin viết lại mỗi lần nó đặt công cụ (có từ trước bản
0.59.0, lần đọc ấy sót): trang luật của sàn là `.claude/rules/ui.md`, một tệp khác.

**Kho có màn hình** (từ ngày 2026-12-02, chủ kho trả lời câu (a) của đề bài
`docs/superpowers/specs/2026-12-02-design-system-from-setup-design.md`, PR 118: «Theo khuyến nghị»):
`package.json` khai `react`, `next`, `vue` hay `svelte`, hoặc kho có dấu bản công cụ, hoặc kho dựng
trên `react-vite` hay có lớp `design`. Mọi preset, dựng bằng `new` hay `adopt`. `doctor` hỏi kho ấy ba
điều, có tính điểm, không dừng ai:

- `design_assembly_gate`: `make -n check-quick` (tầng nhẹ CI chạy ở mọi lần đẩy) chạy
  `tools/design-assembly/check.mjs`. Đọc bằng lượt chạy khô của make; không chạy gì của plugin.
- `design_assembly_declared`: `.claude/settings.json` bật `design-assembly@design-assembly`, hoặc sổ
  quyết định có dòng `repo-declares` (chủ kho đã trả lời câu của plugin, từ chối cũng tính). Setup
  không ghi mục ấy; `init` của plugin ghi.
- `design_actions` (đã có): kho có bảng thao tác. Trước đây chỉ hỏi kho có lớp `design`.

Kho có màn hình mà plugin chưa có lối (không có stylesheet nó tìm: tệp `design/theme.json` nêu, tệp
`components.json` nêu, hay `src/index.css`; chưa có dấu bản; không có lớp `design`) thì hai phép
`design_assembly_*` được để riêng là «không áp dụng», không trừ điểm: `init` của plugin trả lối
`nothing` và không đặt gì ở kho ấy, nên đòi cổng là ngõ cụt. `doctor` nói điều ấy thành một dòng không
tính điểm (khoá JSON `design_assembly_no_route`), để việc không chấm không im lặng. `design_actions` vẫn
được hỏi: bảng thao tác không dựa vào sàn của plugin. `doctor` dò stylesheet đúng như plugin dò, không
thêm chỗ nào: hai bên nhìn cùng một chỗ. Giới hạn đã biết: kho Next.js nguyên bản (`app/globals.css`,
không `components.json`) nằm ngoài lối của plugin hôm nay, và một kho chưa gắn với plugin đổi tên
`src/index.css` thì thoát diện chấm; dấu bản, stylesheet nêu trong `design/theme.json` hay
`components.json`, và lớp `design` đều giữ kho trong diện bị chấm. Kho không có Makefile đọc `mk/*.mk`: cổng là script `design:check` hay
`design-assembly:check` trong `package.json` chạy đúng `node tools/design-assembly/check.mjs`, như plugin
đặt (mục 8).

Kho không có màn hình không bị hỏi; điểm của nó không đổi. Ca đo: bản chép sạch của onehub-inventory
(Next.js trên `ts-node`) trước không bị phép `design_*` nào hỏi; nay `design_assembly_gate` và
`design_actions` qua, `design_assembly_declared` trượt, đúng điều kho ấy thiếu.

Bài kiểm: 51m (kho không màn hình không bị hỏi, và điểm bằng điểm khi bỏ ba phép khỏi danh sách;
kho có màn mà plugin chưa có lối: hai phép «không áp dụng», điểm không đổi, có dòng báo, `design_actions`
vẫn hỏi; dấu bản, stylesheet nêu trong `theme.json` hay `components.json`, lớp `design` mỗi thứ giữ kho
trong diện bị chấm; kho không Makefile qua
bằng script của plugin, tên và lệnh ghim theo `host-strings.json`; dòng sửa nói chạy `init` lần nữa; kho Next.js thiếu cổng thì trượt, có bước cổng của plugin
thì qua, cổng dời khỏi tầng nhẹ thì trượt; khai trong settings hay trả lời `repo-declares` thì qua; kho
vào bằng `adopt` cũng bị hỏi; kho có sàn vẫn bị hỏi).

Bài kiểm: 51f (danh sách của `design_ledgers.py`, mẫu dữ liệu và trang này khớp nhau), 51g (setup không
ghi tệp nào của plugin), 51k (doctor trên một kho có sàn: thiếu cả bảy, rồi dấu bản cũ, bằng, không biết;
điểm không đổi).

## 8. Chuỗi design-assembly đọc trong Makefile và `mk/`

**Bên định nghĩa:** kho này. **Bên dùng:** design-assembly, qua `host-make.mjs` của nó.

`tests/fixtures/design-assembly/host-strings.json` là bản chép nguyên `references/host-strings.json` của
design-assembly 0.110.0: mọi chuỗi plugin đọc trong Makefile, `mk/` và `package.json` của kho chủ. Plugin
không đọc workflow nào. Trên một kho sinh với `--preset react-vite --with design`, chưa chạy lệnh cài, mỗi
chuỗi có một câu trả lời:

| Chuỗi | Kho này giữ bằng |
| --- | --- |
| `include-mk`, `rule-line`, `check-target` | `Makefile` có `-include mk/*.mk` và luật `check` |
| `check-targets-word`, `check-runs-this` | Đi theo điều kiện của `check` thì tới `$(CHECK_TARGETS)` |
| `gate-joins-check`, `gate-runs-check`, `gate-step-file` | Bước cổng `mk/design-assembly.mk` là của plugin: setup không ghi tệp đó |
| `tool-pointer` | `tools/design_guards.mjs` của sàn có trong `mk/design.mk`; ba dòng sổ của plugin trỏ vào nó |
| `test-in-check-targets`, `derived-targets-defined`, `derived-files` | `mk/derived.mk`, đọc trước `mk/design-assembly.mk`, khai `DERIVED_TARGETS` và `DERIVED_FILES`; `derived` chạy mọi đích trong danh sách, `derived-untracked` đọc danh sách tệp |
| `check-script`, `script-runs-check` | Không áp vào: hai chuỗi này chỉ được đọc ở kho không có Makefile đọc `mk/*.mk`, nơi cổng là một script `design:check` trong `package.json` (từ bản 0.66.0 của plugin). Setup luôn đặt Makefile có `-include mk/*.mk`, nên plugin đi lối make, không đọc và không ghi script ấy (khoá `script_writes`) |

Ba dòng bước cổng ghi (`CHECK_TARGETS += design-assembly`, `DERIVED_TARGETS += design-derived`,
`DERIVED_FILES += …`) chạy đúng chỗ mục 1 hứa, và `make_wiring.py` nhận ra hai đích. Tệp JSON plugin khai
vào `DERIVED_FILES` không mang dấu `sha256:` nên `derived-untracked` của kho này không bắt chúng; phép kiểm
riêng của plugin bắt một bản lọt vào git.

Một chuỗi mới trong tệp của plugin mà bảng trên không có câu trả lời thì 51g đỏ, một khi tệp đã được
chép sang đây: đó là một quyết định ở kho này. Không bài nào đọc tệp của plugin, nên plugin đổi mà chưa ai
chép thì ở đây chưa thấy. Đọc bản mới: chép đè `host-strings.json` từ plugin, đổi `version` và `read` trong `seam.json`, đọc
lại cột «From birth» và kỹ năng `adopt` của plugin, rồi chạy `bash tests/run.sh`.

Bài kiểm: 51g.

## 9. Mô hình nghiệp vụ design-assembly đọc

**Bên định nghĩa:** kho này: hình của `ontology/` trong repo sinh ra, và phép kiểm mô hình
(`tools/wiki_lint.py` cùng `tools/ontology_actions.py` và `tools/ontology_checks.py`, chạy trong
`make ontology`). **Bên đọc:**
design-assembly, qua `screen-actions.mjs`, `columns.mjs`, `record-states.mjs`, `structure-facts.mjs`,
`structure-first.mjs`, `brief-readers.mjs`, `brief-branch.mjs` và sáu phép kiểm `screen-actions`,
`screen-actions-seen`, `failure-states`, `structure-coverage`, `record-states`, `structure-first` của nó.
Danh sách đọc ở design-assembly 0.110.0 (commit `d7fc6d5`), ngày 2026-12-02:
`tests/fixtures/design-assembly/model-keys.json`. Lần đọc trước ở bản 0.85.0 (commit `863eb87`), ngày
2026-11-30. Mục 6 đến 9 nay đọc cùng một bản.

Mục này ghim nguyên trạng. Nó không đổi hành vi nào ở kho này; nó ghi điều bên kia đang dựa vào, để
một lần đổi hình của mô hình là một lần đổi có chủ ý. Vì sao có mục này: xem
[ranh giới ba kho](three-repo-boundaries.md), mục «Nguồn "đối tượng × việc"».

| Tệp | Khoá | Kho này | Ghi chú |
| --- | --- | --- | --- |
| `ontology/actions.yaml` | `actions` | có | Danh sách thao tác |
| `ontology/actions.yaml` | `name` | có | Sổ màn của bên kia gọi thao tác bằng tên này |
| `ontology/actions.yaml` | `entity` | có | Thao tác thuộc thực thể nào |
| `ontology/actions.yaml` | `kind` | có | `create`, `query`, `update`, `delete`, `command`; thiếu thì cả hai bên coi là `command` |
| `ontology/actions.yaml` | `roles` | có | Vai được chạy thao tác; vai kế thừa cũng tính |
| `ontology/actions.yaml` | `scope` | có | Cách viết khác của `roles` cộng `own`: mỗi vai mang `own` hoặc `all`; bên kia lấy tên vai từ các khoá của nó |
| `ontology/actions.yaml` | `status` | có | `live` (mặc định) hoặc `planned`; bên kia coi `planned` là thao tác dự kiến |
| `ontology/actions.yaml` | `states` | có | Các trạng thái của thực thể mà thao tác chạy được; thiếu khoá là mọi trạng thái. Bên kia đọc từ bản 0.97.0 (`record-states.mjs`) |
| `ontology/actions.yaml` | `input` | có | Các trường của biểu mẫu. `structure-first` so khoá này giữa nhánh và gốc: thao tác đổi `input` phải có lại dòng trong `design/structure.yaml` |
| `ontology/actions.yaml` | `inputs` | không đọc | Bên kia đọc `inputs` trước, `input` khi không có; kho này chỉ dùng `input` |
| `ontology/roles.yaml` | `roles` | có | Danh sách vai |
| `ontology/roles.yaml` | `name` | có | |
| `ontology/roles.yaml` | `inherits` | có | Vai giữ cả thứ mà vai nó kế thừa được giao |
| `ontology/entities/<Name>.yaml` | `lifecycle` | có | Câu trả lời cho việc không thao tác nào làm |
| `ontology/entities/<Name>.yaml` | `lifecycle.via` | có | Phần con: ai xem được cha thì xem được nó |
| `ontology/entities/<Name>.yaml` | `lifecycle.<operation>.later` | có | Bên kia kê là nợ, không báo đỏ |
| `ontology/entities/<Name>.yaml` | `lifecycle.<operation>.never` | có | Ở ô `query`: màn hiện thực thể ấy thì bên kia báo đỏ |
| `ontology/entities/<Name>.yaml` | `lifecycle.<operation> as a name` | từ chối | Bên kia đọc một ô viết là chữ `later`, `never`, hay tên (danh sách tên) thao tác làm việc ấy. Ở đây ô chỉ là `{later: …}` hoặc `{never: …, decided_by: …}`, dạng khác thì đỏ |
| `ontology/entities/<Name>.yaml` | `lifecycle.attach` | từ chối | Ô thứ năm của bên kia. Ở đây `attach` được trả lời trên quan hệ; trên thực thể là khoá lạ, đỏ |
| `ontology/entities/<Name>.yaml` | `lifecycle.command` | từ chối | Tên các lệnh; khoá lạ ở đây, đỏ |
| `ontology/entities/<Name>.yaml` | `properties` | có | Tên các trường của thực thể |
| `ontology/entities/<Name>.yaml` | `properties.<property>.display` | không đọc | Loại cột của bảng; khoá do bên kia đặt nghĩa |
| `ontology/entities/<Name>.yaml` | `properties.<property>.type` | có | Bản tóm (`brief-readers.mjs`) đọc từ trước bản 0.85.0; lần đọc ấy sót |
| `ontology/entities/<Name>.yaml` | `states` | có | Khối trạng thái của bản ghi; chỉ thực thể có khối này mới bị hỏi |
| `ontology/entities/<Name>.yaml` | `states.property` | có | Thuộc tính enum giữ trạng thái |
| `ontology/entities/<Name>.yaml` | `states.initial` | có | Trạng thái của bản ghi vừa tạo |
| `ontology/entities/<Name>.yaml` | `states.draft` | có | Các trạng thái mà bản ghi còn là bản nháp; có thể bỏ. Bên kia đề nghị `mode: draft` từ đây |
| `ontology/entities/<Name>.yaml` | `states.moves` | có | Mỗi bước là `{from, to, by}`; bên kia đọc `from` và `to` |
| `ontology/entities/<Name>.yaml` | `states.moves.by` | có, bên kia chưa đọc | Một thao tác `update` hay `command` của thực thể |

Bốn chữ ở cột «Kho này»:

- **có:** phép kiểm mô hình đọc khoá ấy; một giá trị sai thì `make ontology` đỏ.
- **có, bên kia chưa đọc:** như «có», nhưng design-assembly ở bản ghi trên chưa đọc khoá ấy (khoá
  `offers` của bản mẫu). Hình của nó được chốt trước khi có bên đọc, nên có thể phải sửa khi bên kia
  dùng tới ([đề bài](superpowers/specs/2026-11-30-record-states-and-planned-actions-design.md), mục 8,
  câu 4).
- **không đọc:** không công cụ nào ở đây đọc khoá ấy, và không công cụ nào từ chối nó. `display` không
  vào mã sinh ra.
- **từ chối:** bên kia đọc một dạng mà phép kiểm mô hình ở đây báo đỏ. Kho do setup dựng không bao giờ
  mang dạng ấy, nên bên kia chỉ gặp nó ở kho khác. Không có gì phải sửa ở đây; ghi để một lần nới phép
  kiểm cho dạng ấy là một lần đổi có chủ ý.

`scope` và `status` được đọc đủ từ ngày 2026-12-01
([đề bài](superpowers/specs/2026-11-30-record-states-and-planned-actions-design.md), mục 2.1 và 2.2):

- **`scope`:** các khoá của nó là các vai được chạy thao tác và phải có trong `ontology/roles.yaml`. Giá
  trị là `own` hoặc `all`; `company` được đọc như `all`. Một thao tác viết `scope`, hoặc `roles` cùng
  `own`, không viết cả hai kiểu. Mã sinh ra lấy danh sách vai từ `scope` như từ `roles`.
- **`status: planned`:** thao tác đã khai mà chưa có mã. Nó trả lời câu hỏi của thực thể và của quan hệ
  như một dòng `later` (không đỏ, được kê ở mỗi lượt chạy), vẫn làm thực thể bị hỏi về thuộc tính, và
  không vào bảng thao tác của mã sinh ra: tên nó nằm ở danh sách `PLANNED_ACTIONS`. Giá trị khác `live`
  và `planned` thì đỏ.

Trạng thái của bản ghi có từ ngày 2026-12-01 (cùng đề bài, mục 2.3). Chỉ thực thể khai khối `states`
mới bị hỏi:

- **`states` trên thực thể:** `property` là một thuộc tính enum của thực thể; `initial`, `draft` và
  hai đầu của mỗi bước trong `moves` là giá trị của enum ấy; `by` là một thao tác `update` hay
  `command` của chính thực thể. Một giá trị khác `initial` mà không bước nào tới thì đỏ, trừ khi có
  dòng dưới `states.not_reached` (`later`, `never` kèm `decided_by`, hoặc `import: true`). Khoá
  `not_reached` là sổ của riêng kho này, không nằm trong danh sách mời bên kia đọc.
- **`states` trên thao tác:** danh sách trạng thái của thực thể mà thao tác chạy được. Thiếu khoá là
  mọi trạng thái; riêng thao tác làm một bước chuyển thì chạy ở nơi các bước của nó bắt đầu. Thao tác
  `update` không ghi thuộc tính trạng thái: trạng thái chỉ đổi qua bước chuyển.
- **Mã sinh ra** có `STATES` (trạng thái đầu, các trạng thái nháp, bảng bước chuyển),
  `ACTION_STATES` và hàm `runsIn` (`runs_in` ở Python). Bước chuyển do một thao tác `planned` làm
  thì được kê, không đỏ, và không vào `STATES`.

Về tệp:

- **`ontology/actions.yaml` có mặt** là điều bên kia nối vào: thiếu tệp thì phép kiểm `screen-actions`
  của nó báo không có gì để nối. Mẫu ở đây đặt tệp này khi lớp `ai` bật ở bậc `agent`, và khi lớp `design`
  bật: mô hình mẫu của màn mẫu, đặt lúc lớp ấy tới (bài kiểm mục 58).
- **Tên tệp là tên thực thể.** Phép kiểm ở đây buộc `name` bằng tên tệp. Cả hai bên bỏ qua tệp có tên
  bắt đầu bằng `_`; `columns.mjs` chỉ đọc tệp có tên bắt đầu bằng chữ hoa.
- **`display` được đọc theo dòng, không qua bộ đọc YAML:** `properties:` sát lề trái, mỗi thuộc tính lùi
  hai dấu cách, `display:` nằm trên dòng của thuộc tính hoặc trên dòng riêng lùi từ bốn dấu cách. Tệp
  thực thể của mẫu viết đúng hình ấy.
- **`ontology/glossary.md`** chỉ được nêu như một đường dẫn khi tệp có mặt. Ở repo giữ từ điển theo mảnh,
  tệp này là tệp vẽ ra, có sau `make derived`.
- **`ontology/relations.yaml`** bên kia chưa đọc.
- **`structure-first`** (có từ bản 0.96.0) đọc cả mô hình ở gốc nhánh qua git, không chỉ trên đĩa: một thao
  tác thêm trên nhánh (tên mới, hay đổi `entity` hay `kind`), hoặc đổi `input`, cần một dòng trong
  `design/structure.yaml` có `surface` và `mode`. Thao tác không có `entity` không thành cặp nên không bị
  hỏi. Kho chưa có sổ màn ở gốc, hay chưa có commit nào, thì không so gì.

Điều kho này giữ: đường dẫn ba tệp, tên các khoá «có» và nghĩa của `kind`, `scope` và `status`; không
từ chối `display`; tệp thực thể của mẫu đọc theo dòng ra đúng các thuộc tính mà YAML có. Các khoá «có,
bên kia chưa đọc» thì kho này giữ nghĩa như đã ghi, và báo bên kia trước khi đổi hình.

Điều mục này chưa quyết, chờ chủ kho: `display` là khoá của bên kia nằm trong tệp của kho này, chưa bên
nào ghi nó thành hình chuẩn.

Không bài nào đọc mã của plugin, nên plugin đọc thêm một khoá mà chưa ai đọc lại thì ở đây chưa thấy.
Đọc bản mới: mở các tệp ở khoá `from` của bản mẫu, kê lại mọi khoá chúng đọc trong `ontology/`, sửa
`reads`, `version`, `commit`, `read` và bảng trên, rồi chạy `bash tests/run.sh`.

Bài kiểm: 51l (bản mẫu và bảng trên khớp nhau; mô hình mẫu nằm đúng chỗ bên kia đọc; một mô hình mang
đủ các khoá trên qua phép kiểm; `display` không đổi mã sinh ra, còn thao tác `planned` rời bảng thao tác;
khoá «có» sai thì đỏ, kể cả `scope` nêu vai lạ, `status` lạ, trạng thái đầu không phải giá trị của
enum và thao tác nêu một trạng thái lạ; mô hình có `states` sinh ra `STATES` và `runsIn`). Câu trả lời
dưới `lifecycle` và dạng `scope` của «của tôi» đã ghim ở mục 39 và 40 của `tests/run.sh`; `status` và
`scope` ở mục 60; trạng thái của bản ghi ở mục 61.

## 10. Lời gộp của vòng làm việc

**Bên định nghĩa:** kho này (câu của `AGENTS.md` sinh ra). **Bên dùng:** delivery-loop.

Lệnh gộp của vòng làm việc chạy theo lời người đã ghi cho đúng pull request ấy (kit: `gop --theo-loi`).
Lời ấy là quyết định của người theo nghĩa của `AGENTS.md` sinh ra: «A pull request the gate held back is
a person's decision», và câu ấy nói tiếp rằng lời của người, nói trong phiên hay do vòng làm việc ghi
lại, là quyết định đó. Phía này hứa câu ấy nhận lời đã ghi; lời ấy phải đến sau khi pull request đã nêu
hàng của thẻ tự chủ đang giữ nó. Không bài nào chạy lệnh của bên kia.

Bài kiểm: 69d.
