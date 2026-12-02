# Hệ thiết kế có từ lúc dựng, ở mọi kho có màn hình

Ngày 2026-12-02. Trạng thái: chủ kho đã trả lời cả ba câu ngày 2026-12-02 (mục 6). Lát 1 đến 4 của mục 4
có PR (119 đến 122); lát 5 gác, theo câu (c).

## 1. Ý định

Lời chủ kho, ngày 2026-11-21: «Ý định của tôi là thay vì mỗi repo phải từ đặt một quy định thì nó nên
được setup từ lúc bắt đầu?». Ngày 2026-12-02 chủ kho hỏi Repo Standards có những setup nào để chuẩn
hoá hệ thiết kế đi kèm design-assembly, rồi bảo làm các phần còn thiếu.

Hôm nay một kho chỉ nhận đủ phần thiết kế khi nó dựng mới bằng preset `react-vite` với lớp `design`.
Kho sản phẩm đang thử thật, onehub-inventory, không thuộc trường hợp ấy, nên đã tự đặt luật thiết kế của
mình: đúng điều chủ kho muốn tránh.

Xong là: một kho có màn hình, dựng mới hay vào bằng `adopt`, ở stack nào plugin đọc được, có cổng
thiết kế của design-assembly trong `make check`, có plugin được khai cho cả đội, và `doctor` chấm được
cả hai, mà không thêm chỗ nào người phải dừng.

## 2. Đứng ở đâu hôm nay

Đọc trên nhánh chính của ba kho ngày 2026-12-02: kho này `3a679f2` (0.11.1.dev0), design-assembly
`d7fc6d5` (plugin 0.110.0), onehub-inventory `6d641be3`.

Năm phần setup dựng cho design-assembly ([hợp đồng mối nối](../../seam-contracts.md), mục 1, 2, 6 đến 9):

| Phần | Kho nhận | Ghi chú |
| --- | --- | --- |
| Sàn thiết kế `capabilities/design` | Chỉ preset `react-vite` (`stacks = ["react-vite"]`; `blueprint.py`, `DESIGN_STACKS`) | Sàn là mã Vite: `vite.config.ts`, `index.html`, `src/main.tsx` |
| Mô hình nghiệp vụ plugin đọc | Kho có lớp `ai` bậc `agent`, hay lớp `design` | Mục 9 |
| Chỗ cắm cổng (`-include mk/*.mk`, bốn danh sách, `affected.mjs`) | Mọi preset | Mục 1, 2, 8 |
| Lời gọi plugin lúc dựng, khai plugin trong `.claude/settings.json` | `new`: chỉ khi lớp `design` bật. `adopt`: gọi `audit` rồi `adopt` khi kho có giao diện web, nhưng không khai plugin | Mục 6 |
| `doctor`: năm phép `design_*` và khối `design_ledgers` | Bốn phép cần lớp `design`; `design_present` chỉ áp vào `react-vite` và bỏ qua kho `adopt` (`skip_if_adopt`); khối `design_ledgers` chạy ở kho có lớp `design` hay có dấu bản công cụ | Mục 7 |

Ba chỗ thiếu mà phiên điều phối nêu, soát lại:

- **A. Mẫu đối chiếu cũ: đúng, đã sửa ở lát 1.** Mẫu đọc ở plugin 0.59.0 và 0.85.0; nay đọc lại ở
  0.110.0. Mối nối không gãy, nhưng có bốn điều mới: lối cổng bằng script `package.json` cho kho không có
  Makefile (không áp vào kho setup dựng); `adopt --starter` còn ghi `.claude/rules/design-assembly.md`;
  plugin đọc thêm `states`, `input`, `inputs`, `properties.<property>.type` và ba dạng `lifecycle` mà
  phép kiểm ở đây từ chối; và plugin nay xin công cụ dựng kho gọi `init --starter` (điểm C).
- **B. Kho không `react-vite` hay vào bằng `adopt` thiếu phần (1), (4), (5): đúng phần lớn, sai một
  chỗ.** Kỹ năng `adopt` có gọi `audit` rồi `adopt` của plugin (bước 4c); cái thiếu là sàn, phần khai
  plugin và phép chấm của `doctor`. Inventory: `.repo-setup.json` ghi preset `ts-node`, `adopt: false`,
  lớp `["ai"]`. Không preset nào của setup là Next.js: kho Next.js chỉ có thể dựng bằng `ts-node`.
- **C. Hai bên cùng ghi phần khai plugin: đúng.** Setup ghi `design-assembly@design-assembly` và chợ
  `design-assembly` từ `phanlemanh/design-assembly` vào mọi kho có lớp `design`, không hỏi ai.
  Kỹ năng `init` của plugin (từ 0.82.0) ghi đúng mục ấy, nhưng chỉ sau khi chủ kho trả lời câu
  `repo-declares` trên hàng chờ; mục đã có thì giữ nguyên từng byte. Hệ quả: ở kho setup dựng, chủ kho
  từ chối thì mục vẫn còn. Lời từ chối không có tác dụng.

Ba chỗ thiếu mới:

- **D. Lời gọi lúc dựng đã cũ.** Kỹ năng `init` của plugin viết: một công cụ dựng kho gọi
  `init.mjs --target <repo> --starter` ngay sau khi đặt sàn. Lời gọi ấy chạy `adopt.mjs --starter`, bước
  «plugs», và đặt câu `repo-declares` lên hàng chờ. Kỹ năng `new` của kho này vẫn gọi `adopt --starter`.
- **E. `doctor` báo thiếu sổ mà kho có.** Chạy `doctor.py` của kho này trên bản chép sạch của Inventory
  (một `git archive`, ngoài kho thật): `design_ledgers.missing` nêu năm sổ. Hai trong năm,
  `design/component-registry.json` và `design/screens.yaml`, là tệp vẽ ra: Inventory giữ chúng ngoài git
  (`.gitignore` dòng 48, 49), và giữ sổ màn theo mảnh ở `design/screens/*.yaml` (11 tệp), dạng hợp đồng
  của plugin cho phép. Ba sổ còn lại thiếu thật: `column-types.json`, `states.json`, `screen-sizes.json`.
- **F. Năm phép `design_*` không nhìn cổng của plugin.** Chúng chấm sàn của setup
  (`tools/design_guards.mjs`). Inventory chạy cổng của plugin trong CI (`mk/design-assembly.mk` nối
  `CHECK_TARGETS`, dấu bản `0.109.0`, 64 tệp trong `tools/design-assembly/`), nhưng không phép nào của
  `doctor` chấm việc ấy. Điểm `doctor` là 96; một cổng thiết kế bị gỡ khỏi `make check` không làm điểm
  đổi.

## 3. Ba câu hỏi

### (a) Kho có màn hình không phải `react-vite`, và kho vào bằng `adopt`, nhận gì và bằng cách nào

| Lối | Cái giá |
| --- | --- |
| 1. Thêm preset Next.js với sàn riêng | Một sàn thứ hai để giữ; trang ranh giới ba kho nói «không xây thêm lên phần này» vì sàn sẽ chuyển sang plugin. Không giúp kho vào bằng `adopt` |
| 2. Tách lớp `design` làm hai: phần theo plugin (lời gọi, khai plugin, phép chấm của `doctor` đọc cổng của plugin) áp vào mọi kho có màn hình; sàn ở lại `react-vite` | Phải định nghĩa «kho có màn hình» bằng máy; thêm hai, ba phép chấm vào `doctor` |
| 3. Không làm gì, để mỗi kho tự đặt như Inventory | Đúng điều chủ kho muốn tránh |

**Khuyến nghị: lối 2.** Căn cứ đo được: plugin đã chạy trên Next.js mà không cần sàn của setup.
Inventory có cổng plugin trong `make check`, dấu bản và `tools/design-assembly/adapters/nextjs.mjs`.
Thứ Inventory thiếu là thứ setup có thể cho không cần sàn: phần khai plugin (trống trong
`.claude/settings.json`) và phép chấm của `doctor` (không phép `design_*` nào áp vào).

Cụ thể:

- **Kho có màn hình** là kho mà `package.json` khai `react`, `next`, `vue` hay `svelte`, hoặc kho đã có
  dấu bản công cụ `design/tool-stamp.json`. Máy đọc được, không hỏi ai.
- **Lời gọi lúc dựng:** `new` gọi lời gọi của plugin cho mọi kho có màn hình, không chỉ kho có lớp
  `design` (theo câu b, là `init --starter`). `adopt` giữ bước 4c, và thêm phần khai plugin theo câu b.
- **`doctor`:** hai phép mới, có tính điểm, áp vào mọi kho có màn hình, kể cả kho vào bằng `adopt`:
  `design_assembly_gate` (`make -n check-quick` chạy `tools/design-assembly/check.mjs`) và
  `design_assembly_declared` (`.claude/settings.json` khai plugin). `design_actions` áp vào kho có màn
  hình thay vì chỉ kho có lớp `design`. `design_present` giữ như cũ cho `react-vite`. Không phép nào
  dừng ai: kho thiếu thì điểm thấp hơn và `doctor` chỉ lệnh sửa.

### (b) Ai ghi phần khai plugin trong `.claude/settings.json`

| Lối | Cái giá |
| --- | --- |
| 1. Setup, như hôm nay | Câu `repo-declares` của plugin mất tác dụng ở kho setup dựng. Kho không có lớp `design` (Inventory) không bao giờ được khai. Hai bên cùng ghi một mục, trái «mỗi sổ một người ghi» |
| 2. Chỉ kỹ năng `init` của plugin; setup gọi `init --starter` thay cho `adopt --starter` | Kho mới chưa khai plugin cho tới khi chủ kho trả lời `repo-declares`: người mở bản sao trước lúc đó không được mời cài. Phải giữ mục cũ ở kho đã dựng khi nâng bản (xem dưới) |
| 3. Cả hai, setup ghi trước, `init` chỉ ghi thêm | Đúng là hôm nay; giữ nguyên chỗ thiếu C |

**Khuyến nghị: lối 2.** Căn cứ: một đường đi cho mọi kho. Lối 1 không bao giờ tới được Inventory (cần
lớp `design`, mà lớp ấy cần `react-vite`). Lối 2 tới được Inventory bằng đúng lệnh nó cần chạy hôm nay.
`.claude/**` là luật chơi (`governance/autonomy.yaml` xếp `high`), nên câu khai gì cho cả đội là của chủ
kho. Plugin đã đặt câu ấy lên hàng chờ, không dừng ai; setup đang trả lời thay. Lối 2 không thêm chỗ người
xuất hiện: câu đã có, chỉ là từ nay lời trả lời có tác dụng.

Điều phải giữ khi làm: lượt nâng bản không được gỡ mục của kho đã dựng. Mẫu `settings.json` thôi vẽ mục
ấy ở kho mới; với kho đã có, gộp ba bên sẽ gỡ mục khỏi một `settings.json` chưa sửa tay. Lát làm câu này
phải giữ mục ấy như của kho (một bài kiểm như 51i, chiều ngược lại).

### (c) Đã tới lúc chuyển sàn thiết kế sang design-assembly chưa

| Lối | Cái giá |
| --- | --- |
| 1. Chuyển ngay | Một đề bài và một kế hoạch chạm hai kho. Kỹ năng `new` của plugin hôm nay «xây trên sàn, không đặt sàn»; plugin phải học đặt sàn trước. Năm tệp sàn đang bị `doctor` giữ nguyên từng byte |
| 2. Chưa; làm (a) và (b) trước, mở lại khi đủ điều kiện | Sàn còn chỉ cho `react-vite` thêm một thời gian |
| 3. Chuyển một phần (luật lint, trang luật) | Hai bên cùng giữ một sàn: tệ hơn cả hai lối trên |

**Khuyến nghị: lối 2.** Căn cứ: phía plugin ghi việc này `waits-on-owner` ngày 2026-12-01 (kế hoạch
của nó, nhóm `floor-move`), mở lại khi chủ kho duyệt một kế hoạch chạm hai kho. Câu (a) lối 2 bỏ được lý
do gấp nhất: kho không `react-vite` nhận cổng, phần khai và phép chấm mà không cần sàn. Mở lại khi: plugin
đặt được sàn cho một stack thứ hai, hay Inventory (hay kho thứ hai) cho thấy một lỗi lọt mà sàn chặn được.

## 4. Các lát kế, xếp theo thứ tự làm được độc lập

1. **E, `doctor` nhận sổ vẽ ra và sổ theo mảnh.** Không chờ quyết định nào: sửa một báo động sai. Một sổ
   có tên trong `DERIVED_FILES` của kho (danh sách `derived-untracked` đã đọc) không tính là thiếu, và
   sổ màn có ở dạng mảnh `design/screens/` của hợp đồng plugin thì cũng vậy. Bài kiểm: bản chép kiểu Inventory chỉ còn báo ba sổ thiếu thật.
2. **(a), phép chấm cổng của plugin.** `design_assembly_gate`, `design_actions` mở rộng, định nghĩa «kho
   có màn hình». Không phụ thuộc (b). Cần lời chủ kho cho (a).
3. **(b), một bên ghi phần khai.** `new` gọi `init --starter`; mẫu thôi vẽ mục ở kho mới; nâng bản giữ mục
   cũ; `design_assembly_declared` trong `doctor`; sửa 51h, 51i, 51j và mục 6 của trang hợp đồng. Cần lời
   chủ kho cho (b).
4. **(a) và (b) cho `adopt`.** Bước 4c gọi `/design-assembly:init` (có người, không `--starter`) rồi lối
   nó chỉ. Sau lát 3.
5. **(c), chuyển sàn.** Gác; mở lại theo điều kiện ở câu (c).

## 4a. Hai cách xử đã chọn sau lượt soi độc lập (2026-12-02)

Lượt soi PR 121 và 122 nêu hai chỗ mà lối khuyến nghị ở câu (a) có thể thêm chỗ người xuất hiện hoặc
trừ điểm oan. Mỗi chỗ có hai cách xử; cả hai lần đều chọn cách không thêm chỗ người xuất hiện và không
trừ điểm kho mà cổng không áp vào được.

- **Kho có màn mà plugin không có sàn để xây** (React Native, bộ dựng thư, kho React trần không có
  stylesheet). Cách bỏ: vẫn hỏi ba phép và để chúng trượt. Cách chọn: để riêng là «không áp dụng». Lý
  do: `init` của plugin trả lối `nothing` và không đặt gì ở kho ấy (`status.mjs`, `missingFloor`), nên
  dòng sửa là ngõ cụt; trừ 3 + 1 + 2 điểm cho một việc không ai làm được là trừ oan. Máy đọc «có sàn»
  đúng như plugin: stylesheet `design/theme.json` nêu, `components.json` nêu, hay `src/index.css`; hoặc
  đã có dấu bản. Kho không Makefile: cổng là script của plugin trong `package.json`, không trượt thẳng.
- **Bước 4c của `adopt` theo lối plugin chỉ.** Cách bỏ: đi tiếp vào mọi lối, kể cả bộ hướng dẫn `new`
  (hỏi người từng tầng) và `upgrade` (cho xem trước rồi mới ghi). Cách chọn: chỉ chạy `adopt` của plugin
  như trước loạt này; `new` và `upgrade` được mời một lần trong báo cáo, ngay hay để sau, giống chặng 8
  của `/repo-setup:new`; lối `nothing` nói một dòng. Lý do: ba quyết định của chủ kho không gồm thêm
  một chỗ dừng; lời mời một lần đã có tiền lệ được duyệt (đề bài 0013 bên plugin, câu 2).

Lượt soi lại (cùng ngày) chỉnh cách thứ nhất, theo phán quyết của phiên điều phối dựa trên lời chủ kho:
chỉ hai phép `design_assembly_gate` và `design_assembly_declared` được gác; `design_actions` vẫn hỏi mọi kho
có màn, vì bảng thao tác không dựa vào sàn của plugin. Khi hai phép được gác, `doctor` in một dòng không
tính điểm: «kho có màn hình mà design-assembly chưa có lối», để việc không chấm không im lặng. `doctor`
dò stylesheet đúng như plugin dò, không thêm chỗ nào. Kho đã gắn với plugin (dấu bản, stylesheet nêu
trong `design/theme.json` hay `components.json`, lớp `design`) luôn bị chấm; bài 51m ghim từng điều.

### Giới hạn đã biết

- **Next.js nguyên bản nằm ngoài lối của plugin hôm nay.** Kho Next.js có stylesheet ở `app/globals.css`
  hay `src/app/globals.css` và không có `components.json` thì plugin không tìm thấy sàn; lời chủ kho «mọi
  kho có màn» chưa tới loại kho ấy. Cùng lý do: một kho chưa gắn với plugin đổi tên `src/index.css` thì
  thoát diện chấm. Sửa ở plugin (mục 5), không ở đây.
- **Lối script trong `package.json`** (kho không Makefile): `doctor` chỉ thấy script của plugin có mặt,
  không thấy CI có chạy nó. Chưa sửa.
- **Hai sổ lúc ra đời không lệnh nào của plugin ghi được ở kho đã adopt** (đo trên onehub-inventory,
  plugin 0.111.0, ngày 2026-12-02, phiên DA-INV). `design/states.json` chỉ được ghi khi có
  `src/screens.ts`; Inventory giữ sổ màn dạng mảnh và ma trận trạng thái ở `design/states.md` cùng
  `tests/behavior.test.tsx` (dòng `state-matrix`). `design/column-types.json` khởi đầu sáu kiểu, còn mô
  hình của kho đặt bảy kiểu hiển thị riêng, giữ bằng `tools/design_codegen.py` (dòng `display-kind`), nên
  plugin bỏ tệp. `doctor` nay không tính hai sổ ấy là thiếu khi kho giữ quyết định của chúng bằng phép soát
  của mình; `status` của plugin vẫn tính là thiếu.
- **Bằng chứng «kho tự giữ» chỉ được soát đến mức đọc tệp.** `doctor` không chạy gì, nên nó nhận:
  `eslint:<luật>` mà luật không có (nó không đọc được cấu hình lint); `tool:<tệp>` với bất kỳ tệp nào có
  mặt trong kho; `test:<tệp>` với bất kỳ tệp nào nêu `decision:<id>` (đây là luật của chính plugin).
  Đường dẫn được giải trước khi so: ra ngoài kho, hay trỏ tới công cụ của plugin qua `./` hoặc `..`, thì
  không tính. Lời báo vẫn không tính điểm.
- **Nhãn `.dev0` không phân biệt hai bản khác nội dung.** Đo trên Inventory (phiên DA-INV, 2026-12-02):
  bản cài trên máy và `main` cùng nhãn `0.11.1.dev0` mà chấm 96 và 95 trên cùng một cây, nên không biết
  bản nào đang chạy qua số phiên bản. Cách rẻ để phân biệt, chưa làm: `doctor` in thêm mã commit (hay
  băm) của thư mục plugin đang chạy bên cạnh số phiên bản. Cách đánh số bản không đổi ở đây.
- **`doctor.py` gọi thẳng không biết bản design-assembly đã cài.** Kỹ năng `/repo-setup:doctor` truyền
  `--design-assembly-version` từ `claude plugin list --json`; gọi thẳng script thì không, và `doctor` nay
  nói một dòng rằng không so được dấu bản, thay vì im lặng.
- **Hai phép hẹn giờ của `tests/outside.sh`** (hạn 1 giây) trượt khi máy tải cao, do thiết kế của bài; một
  lần chạy lại trên máy rảnh thì qua.

## 5. Đề nghị gửi design-assembly (không sửa ở đây)

Đã mở issue ngày 2026-12-02, theo lời chủ kho ở phiên điều phối («Mở issue», cho câu «Cho phiên RS mở issue
ở design-assembly cho bảy đề nghị máy sửa được?»), gom như sau:

| Issue | Đề nghị |
| --- | --- |
| phanlemanh/design-assembly#252 | Kho đã adopt: `states.json` và `column-types.json` bị đếm thiếu mà không lệnh nào ghi được |
| phanlemanh/design-assembly#253 | `status` và `init` nói tem là bản đã cài khi chỉ cây mã trùng |
| phanlemanh/design-assembly#254 | Thiếu `node_modules`: bản xem trước của `upgrade` đổ cho sổ, và không chạy `design-derived` |
| phanlemanh/design-assembly#255 | `init` nói không còn gì phải chạy dù bản nháp còn tệp sẽ ghi |
| phanlemanh/design-assembly#256 | Luồng `repo-declares`: lời đáp chỉ được ghi khi `init` chạy lại; từ chối thì im về mục đã có |
| phanlemanh/design-assembly#257 | Một lối đọc máy được cho công cụ dựng kho: sổ lúc ra đời và có sàn hay không |

Chưa mở issue, chờ chủ kho quyết: lối cho Next.js nguyên bản (một lối mới của plugin, cần đề bài bên ấy),
và `init` khai chợ không ghim `ref` (chính sách phát hành).

Danh sách gốc:

- `init`: khi chủ kho từ chối `repo-declares` mà tệp đã có mục khai plugin do bên khác ghi, nói ra điều
  ấy, như nó đã nói với mục «nói khác». Hôm nay mục trùng thì im lặng.
- Một lối đọc máy được cho danh sách sổ lúc ra đời đang có hay thiếu, tính cả sổ vẽ ra và sổ theo mảnh
  (ví dụ `status --json`), để `doctor` của kho này đọc thay vì chép luật của hợp đồng.
- `repo-declares`: lời trả lời trên `decide` chỉ thành dòng sổ và mục khai khi `init` chạy lại. Hoặc
  `decide` ghi luôn, hoặc dòng `next:` của `decide` nói chạy lại `init`; hôm nay `doctor` của kho này
  phải dặn điều ấy.
- Một cách đọc máy được cho «plugin có sàn để xây ở kho này không» (hôm nay `doctor` chép luật của
  `missingFloor` và `findStylesheet`).
- Hai sổ lúc ra đời ở kho đã adopt: plugin đếm `design/states.json` và `design/column-types.json` là thiếu
  mà không lệnh nào ghi được (`status` nêu thiếu, `next:` không chỉ lệnh nào). Hoặc đọc được lối của kho,
  hoặc không đếm là thiếu khi dòng `state-matrix`, `display-kind` đã được giữ bằng phép soát khác. Tài liệu
  kỹ năng adopt («adopting writes none») và `adopt.mjs --help` (`--starter` hứa lát các sổ ấy) nói hai
  điều.
- Các chỗ hụt khác phiên DA-INV đo trên Inventory, gửi kèm: `status` và `init` nói tem là bản đã cài khi
  hai bản trùng cây mã dù tem ghi bản cũ; thiếu `node_modules` thì bản xem trước của `upgrade` và cổng
  khuyên chạy `make design-tokens` thay vì nói thiếu phụ thuộc; bản xem trước của `upgrade` không chạy
  `design-derived` trước cổng; `init` khai chợ không ghim bản (`ref`); `init` in «next: nothing to run now»
  ngay dưới dòng còn tệp sẽ ghi.
- Lối cho Next.js nguyên bản: `findStylesheet` chỉ dò stylesheet `design/theme.json` nêu,
  `components.json` nêu, hay `src/index.css`; kho Next.js có `app/globals.css` hay `src/app/globals.css`
  mà không có `components.json` thì không có lối. Repo Standards dò đúng như plugin; plugin mở lối thì
  `doctor` theo được ngay.

## 6. Câu chủ kho quyết trước tiên

(b): để kỹ năng `init` của design-assembly là bên duy nhất ghi phần khai plugin, setup chỉ gọi nó. Lát 1 ở
mục 4 không chờ câu nào.

Chủ kho đã trả lời ngày 2026-12-02, hai lần cùng một ý:

- Ở phiên điều phối, với câu «Bên nào khai design-assembly cho cả đội trong mỗi kho?»: «Chỉ
  design-assembly khai».
- Ở phiên viết trang này, với câu «Để kỹ năng init của design-assembly là bên duy nhất ghi phần khai
  plugin?»: «Đồng ý khuyến nghị».

Từ đó: kỹ năng `init` của design-assembly là bên duy nhất ghi phần khai plugin; setup gọi
`init --starter` và thôi ghi mục ấy ở kho mới; kho đã dựng giữ mục của mình. Câu (a) chủ kho trả lời cùng ngày, cũng hai lần cùng một ý:

- Ở phiên điều phối, với câu «Mọi kho có màn hình đều được nối design-assembly lúc dựng và được soát cổng
  thiết kế?» (hai lối: «có, mọi kho có màn (khuyến nghị)» và «chỉ kho React + Vite»): «Có, mọi kho có
  màn».
- Ở phiên viết trang này, với câu «Mọi kho có màn hình (Next.js, kho vào bằng adopt) có nhận lời gọi init
  và phép chấm cổng không?»: «Theo khuyến nghị».

Từ đó lát 2 (PR 121) và lát 4 (PR 122) đã làm. Lát 1 là PR 119, lát 3 là PR 120. Câu (c) chủ kho trả lời cùng ngày, ở phiên viết trang này, với câu «Chưa chuyển sàn thiết kế sang
design-assembly lúc này, như khuyến nghị?»: «Theo khuyến nghị». Sàn ở lại Repo Standards, chỉ cho
`react-vite`; lát 5 gác, mở lại khi một trong các điều ở câu (c) xảy ra: plugin đặt được sàn cho một stack
thứ hai, hay một kho cho thấy lỗi lọt mà sàn chặn được. Không còn câu nào của trang này chờ chủ kho.
