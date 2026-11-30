# Thiết kế: trạng thái của bản ghi, thao tác «dự kiến», và `scope` đọc đủ

Ngày: 2026-11-30. Trạng thái: **chủ kho đã trả lời bốn câu hỏi của mục 8 ngày 2026-11-30** và chọn làm cả ba PR của
mục 7 liền nhau; cả ba đã viết xong ngày 2026-12-01. Áp dụng cho plugin
`repo-setup`. Ranh giới với hai kho bên cạnh: [ranh giới ba kho](../../three-repo-boundaries.md), mục
«Nguồn "đối tượng × việc"», việc 2 (phần định nghĩa) và việc 3. Nối tiếp
[mỗi thực thể đủ bốn câu trả lời](2026-11-14-entity-lifecycle-design.md) và
[quan hệ và thuộc tính](2026-11-15-relations-and-attributes-design.md). Chủ kho bảo viết đề bài trước
ngày 2026-11-30 («Viết đề bài trước»).

## 1. Ý định

Ba điều mô hình nghiệp vụ chưa nói, và vì chưa nói nên không phép kiểm nào thấy thiếu:

- **Bản ghi đang ở trạng thái nào, và đi sang trạng thái nào bằng thao tác nào.** Ở onehub-inventory,
  hợp đồng có `status` với ba giá trị và lượt nhập có ba giá trị, nhưng không dòng nào nói ai đổi
  chúng. «Đưa căn lên bán» là một thao tác `command`: nó đổi trạng thái của căn mà mô hình không ghi.
  design-assembly cần điều này cho chế độ bản nháp và cho nút đổi theo trạng thái (đề bài 0021 của nó,
  tiêu chí 12).
- **Thao tác đã khai nhưng chưa có mã.** Hôm nay mọi thao tác đã khai đều được tính là câu trả lời.
  onehub-inventory ghi `status: planned` trên 8 thao tác; design-assembly đọc khoá ấy; kho này không.
  Một thực thể chỉ có thao tác dự kiến đang «đủ bốn việc» trên giấy.
- **`scope` thay cho `roles`.** Kho này đọc `scope` chỉ để tìm vai «của tôi». Vai nêu trong `scope`
  không được đối chiếu với `ontology/roles.yaml`, mã sinh ra không biết vai nào được chạy, và thao tác
  nhận cảnh báo «no roles».

Cả ba đã nằm trong [hợp đồng mối nối](../../seam-contracts.md), mục 9, dưới chữ «một nửa» và «không
đọc». Đề bài này đổi chúng thành «có».

## 2. Hành vi

Cả ba phần chỉ chạy khi repo có `ontology/actions.yaml`, như các phép kiểm trước.

### 2.1. Thao tác «dự kiến»

Một thao tác ghi `status: planned` khi nó đã được khai mà chưa có mã. Thiếu khoá, hoặc `status: live`,
là thao tác đã có. Giá trị khác thì đỏ.

- **Vòng đời và quan hệ:** thao tác dự kiến trả lời như một dòng `later`. Câu hỏi không đỏ, và mỗi lượt
  chạy kê nó là «dự kiến, chưa dựng», cùng chỗ với các dòng `later` hôm nay.
- **Thuộc tính:** thao tác dự kiến vẫn làm thực thể bị hỏi «thuộc tính nào do ai đặt». Bỏ hẳn nó khỏi
  phép kiểm thì chỗ thiếu «sửa thông tin căn ngoài giá» lại im lặng (giới hạn đã ghi ở đề bài trước).
- **Mã sinh ra:** thao tác dự kiến không vào bảng thao tác mà mã chạy đọc, để không ai gọi được một
  thao tác chưa có. Tên của chúng nằm ở một danh sách riêng.

### 2.2. `scope` đọc đủ

`scope: {<vai>: own | all}` là một cách viết khác của `roles` cộng `own`:

- các khoá của `scope` là các vai được chạy thao tác, và phải có trong `ontology/roles.yaml`;
- vai mang giá trị `own` chỉ chạy trên thứ của mình (như `own: [<vai>]` hôm nay);
- một thao tác viết `roles` hoặc `scope`, không viết cả hai; `own` cũng không đứng cạnh `scope`, vì
  `scope` đã nói vai nào chỉ chạy trên thứ của mình (thêm khi xây, ngày 2026-12-01: hai khoá cùng có
  mặt thì `own` thắng trong im lặng);
- mã sinh ra lấy danh sách vai từ `scope` như từ `roles`; cảnh báo «no roles» thôi áp cho thao tác có
  `scope`.

Chữ cho phạm vi rộng là `all`. `company` được đọc như `all` (mục 8, câu 1), nên onehub-inventory
không phải sửa gì.

### 2.3. Trạng thái của bản ghi

Một thực thể có trạng thái khai một khối `states`:

```yaml
# ontology/entities/Agreement.yaml
properties:
  status: { type: enum, values: [draft, active, paused, ended], required: true }
states:
  property: status # thuộc tính enum giữ trạng thái
  initial: draft # trạng thái của bản ghi vừa tạo
  draft: [draft] # trạng thái mà bản ghi còn là bản nháp; có thể bỏ
  moves:
    - { from: draft, to: active, by: activateAgreement }
    - { from: active, to: paused, by: pauseAgreement }
    - { from: [active, paused], to: ended, by: endAgreement }
  not_reached:
    paused: { later: "Roadmap row 21" } # hoặc { never: ..., decided_by: ... }, hoặc { import: true }
```

Một thao tác nói nó chỉ chạy ở trạng thái nào bằng `states: [draft, active]`; thiếu khoá là mọi trạng
thái. Đây là nghĩa onehub-inventory đã tả cho khoá `states` của nó.

Phép kiểm đỏ khi:

1. `states.property` không phải một thuộc tính enum của thực thể;
2. `initial`, một `from`, một `to`, một tên trong `draft`, hay một tên trong `states` của thao tác không
   phải giá trị của enum ấy;
3. một giá trị khác `initial` không có bước chuyển nào tới, và không có dòng nào dưới `not_reached`;
4. `by` không phải một thao tác `update` hay `command` của thực thể ấy;
5. một thao tác là `by` của bước chuyển từ trạng thái S mà `states` của chính nó không chứa S;
6. một thao tác `update` ghi thuộc tính trạng thái trong `sets`: trạng thái chỉ đổi qua bước chuyển.

Thuộc tính trạng thái được tính là «đã có thao tác đặt» nhờ các bước chuyển; không cần dòng `not_set`.
Bước chuyển do một thao tác dự kiến làm thì được kê như ở 2.1, không đỏ.

Mã sinh ra có thêm, cho mỗi thực thể có `states`: trạng thái đầu, các trạng thái nháp, bảng bước
chuyển, và một hàm trả lời «thao tác này có chạy được ở trạng thái này không».

Thêm khi xây, ngày 2026-12-01. Sáu điều trên không nói tới các chỗ này, nên đây là lựa chọn của bên
viết mã, chờ chủ kho xem:

- **Điều 6 đọc `sets` theo nghĩa đã có:** khoá `sets`, hoặc khi thiếu khoá thì các trường `input`
  trùng tên thuộc tính. Một thao tác `update` nhận trường `status` làm đầu vào cũng đỏ.
- **Thao tác nêu `states` mà thực thể của nó không khai khối `states` thì đỏ.** Không có enum nào để
  đối chiếu các tên ấy.
- **Bước chuyển từ một trạng thái tới chính nó không tính là «tới»** ở điều 3.
- **Dòng `not_reached` cho một trạng thái đã có bước tới, hoặc cho `initial`, được báo là cũ** (cảnh
  báo), như một dòng `lifecycle` mà thao tác đã làm.
- **Hàm sinh ra trả lời theo ba bậc:** thao tác có `states` thì theo danh sách ấy; thao tác không có
  `states` mà làm bước chuyển thì chạy ở nơi các bước của nó bắt đầu; mọi thao tác khác chạy ở mọi
  trạng thái. Bậc giữa là thêm: viết `states` trên mỗi thao tác chuyển trạng thái sẽ lặp lại `from`.
- **Bước chuyển do thao tác dự kiến làm không vào bảng của mã sinh ra,** như chính thao tác ấy (2.1).
  Trạng thái nó tới vẫn tính là «có bước tới».
- **Tên trạng thái được đọc như chữ của giá trị enum.** Một trạng thái viết `0`, hay `off` (YAML đọc
  là «sai»), vẫn là một tên; chỉ tên bỏ trống mới là thiếu. Tìm ra ở lượt soát độc lập.

### 2.4. Hợp đồng mối nối

Mục 9 của hợp đồng và bản mẫu `model-keys.json` đổi theo: `scope` và `status` thành «có»; thêm các
khoá mới bên kia có thể đọc (`states` trên thực thể với `property`, `initial`, `draft`, `moves`; `states`
trên thao tác). Bài kiểm 51l đổi theo, và báo bên design-assembly.

## 3. Lựa chọn và lý do

- **Thao tác dự kiến trả lời như `later`, không đỏ.** Đỏ thì 8 thao tác dự kiến của onehub-inventory
  thành 8 lỗi vào ngày kho ấy về bộ kiểm chung, và người ta sẽ xoá dấu «dự kiến» để qua cổng. Kê mỗi
  lượt chạy thì món nợ vẫn nhìn thấy. design-assembly cũng xử lý như vậy: nó kê là nợ.
- **Bước chuyển khai ở thực thể, không ở thao tác.** Một sơ đồ trạng thái đọc được ở một chỗ. Khai ở
  thao tác thì muốn biết «từ nháp đi đâu được» phải đọc cả bảng thao tác. Thao tác chỉ giữ điều thuộc
  về nó: nó chạy ở trạng thái nào.
- **Trạng thái gắn vào một thuộc tính enum đã có, không phải một danh sách riêng.** Mã sinh ra và cơ
  sở dữ liệu đã có thuộc tính ấy. Một danh sách thứ hai sẽ lệch với enum.
- **Tự chọn: chỉ thực thể có khối `states` mới bị hỏi.** Buộc mọi thuộc tính enum tên `status` khai
  trạng thái là đoán theo tên. Chỗ im lặng còn lại được ghi ở mục 6.
- **`draft` là một danh sách trạng thái, không phải một cờ trên thực thể.** design-assembly coi bản
  nháp là một chế độ của khuôn; nó cần biết bản ghi nào đang là nháp, và điều đó là trạng thái của bản
  ghi.
- **`display` giữ nguyên «không đọc».** Khoá ấy là của design-assembly, nằm trong tệp của kho này.
  Kho này hứa không từ chối nó; nghĩa của nó do bên kia giữ.

## 4. Đo thử

Đếm, chỉ đọc, trên bản trên máy của onehub-inventory (nhánh chính `7e620f0b`, ngày 2026-11-30; kho ấy
không bị ghi gì). Chưa có mã nên chưa chạy được phép kiểm; đây là cỡ của việc:

| Điều                                      | Số                                                  |
| ----------------------------------------- | --------------------------------------------------- |
| Thao tác                                  | 37: 13 xem, 7 sửa, 6 tạo, 5 gỡ, 6 `command`         |
| Thao tác `status: planned`                | 8: sáu trên liên hệ, một trên căn, một trên chủ căn |
| Thao tác viết `scope`, không viết `roles` | 37 trên 37; giá trị là `own` và `company`           |
| Thuộc tính enum tên `status`              | 2: hợp đồng (3 giá trị), lượt nhập (3 giá trị)      |
| Thao tác `command` có vẻ đổi trạng thái   | ít nhất 1: «đưa căn lên bán»                        |
| Thao tác dùng khoá `states`               | 0 (đầu tệp tả khoá ấy, chưa dòng nào dùng)          |

Kho ấy đang chạy bản tự sửa của bộ kiểm, nên không điều nào ở đây chạm tới nó cho tới khi nó về bộ kiểm
chung (việc 5 của trang ranh giới).

## 5. Thứ hỏng khi nâng bản

- **Repo dùng hình chuẩn mà chưa viết khoá nào trong ba khoá:** không gì đổi.
- **`status` mang giá trị lạ:** đỏ. Hôm nay khoá ấy không được đọc.
- **`scope` nêu vai không có trong `roles.yaml`, hoặc đi cùng `roles`:** đỏ. Hôm nay qua.
- **`scope` mang giá trị `company`:** qua, đọc như `all` (mục 8, câu 1).
- **Thực thể chỉ có thao tác dự kiến cho một việc:** từ «đã trả lời» thành «dự kiến, chưa dựng» trong
  phần kê; không đỏ.
- **Mã sinh ra:** thao tác dự kiến rời bảng thao tác. Repo có mã gọi một thao tác dự kiến qua bảng ấy sẽ
  không biên dịch được, và đó là điều cần thấy.

## 6. Giới hạn đã biết

- Thực thể có thuộc tính trạng thái mà không khai `states` thì không bị hỏi gì. Thao tác `command` vẫn
  là chỗ một bước chuyển có thể trốn: buộc mỗi `command` nói nó làm gì (đổi trạng thái, đổi quan hệ, đặt
  thuộc tính) là việc 4 của trang ranh giới, chưa nằm trong đề bài này.
- Máy không soát mã có thật sự chặn một thao tác ở sai trạng thái. Mã sinh ra đưa hàm để hỏi; gọi nó là
  việc của mã trong repo.
- Một thực thể chỉ có một thuộc tính trạng thái. Hai máy trạng thái trên một thực thể chưa viết được.
- Phần con sống theo cha (`lifecycle: {via: <cha>}`) có trạng thái riêng thì khai như mọi thực thể; đề
  bài này không nói trạng thái của cha kéo theo con.
- Thao tác dự kiến không bị đối chiếu với một lựa chọn đã ghi: nó đứng cạnh `never` ở cùng ô, hoặc trên
  một quan hệ đã ghi `via`, mà không ai báo. Thao tác đã có ở hai chỗ ấy thì có báo.
- Không biết màn nào hiện trạng thái nào, nút nào ẩn ở trạng thái nào. Phần đó thuộc design-assembly.
- Điều 3 chỉ hỏi «có bước nào tới không», không đi dọc sơ đồ từ trạng thái đầu. Một trạng thái chỉ tới
  được từ một trạng thái không ai tới vẫn qua.
- Một thao tác làm hai bước từ cùng một trạng thái tới hai nơi khác nhau vẫn qua. Mô hình không nói nó
  chọn nơi nào.
- Điều 6 chỉ nói thao tác `update`. Một thao tác `create` hay `command` ghi thuộc tính trạng thái trong
  `sets` không bị hỏi.

## 7. Kế hoạch

Ba PR, mỗi PR có mục changelog và phần «What breaks on upgrade»:

1. **Tách `tools/ontology_actions.py`.** Tệp đã 856 dòng, quá mức 800 của kho. Chuyển các phép kiểm
   mô hình sang một tệp riêng. Không đổi hành vi; mọi bài kiểm hiện có phải xanh nguyên.
2. **Thao tác dự kiến và `scope` đọc đủ** (2.1, 2.2), kèm mục 9 của hợp đồng và bài 51l.
3. **Trạng thái của bản ghi** (2.3), kèm mã sinh ra, kỹ năng `ontology-add` và hợp đồng.

Thứ tự chủ kho chọn ngày 2026-11-30: cả ba PR liền nhau, không chờ design-assembly tới phần chế độ
bản nháp (mục 8, câu 4).

Tiến độ: PR 1 (tách tệp) và PR 2 (thao tác dự kiến, `scope`) đã viết, ngày 2026-11-30 và 2026-12-01.
PR 3 (trạng thái của bản ghi) viết ngày 2026-12-01; các lựa chọn thêm khi xây nằm cuối mục 2.3.
PR 2 không đụng `tools/autonomy_card.py`: thẻ tự chủ vẫn đếm cả thao tác dự kiến khi kê việc agent
được gọi, tức kê thừa chứ không thiếu.

Bài kiểm viết trước ở từng PR. PR 2 và 3 đổi mẫu sinh ra, nên chạy `tests/e2e.sh` trước khi gộp.

## 8. Bốn câu hỏi, và câu trả lời của chủ kho

Chủ kho trả lời cả bốn ngày 2026-11-30. Ba câu đầu theo khuyến nghị; câu 4 thì khác.

1. **Chữ cho phạm vi rộng trong `scope`.** Lựa chọn: `all` là chữ chuẩn và `company` được đọc như
   `all`; chỉ nhận `all`; hoặc lấy `company` làm chữ chuẩn.
   **Trả lời:** `all` là chữ chuẩn, `company` được đọc như `all`. onehub-inventory không phải sửa
   bảng thao tác của nó.
2. **Thao tác dự kiến có phải nêu chỗ đã lên kế hoạch không.** Lựa chọn: không buộc; hoặc buộc thêm
   `planned: <chỗ>`, như `later` buộc.
   **Trả lời:** không buộc. `status: planned` là đủ, như onehub-inventory đang viết.
3. **Trạng thái không ai tới.** Lựa chọn: đỏ, trừ khi có dòng `not_reached` (2.3, điều 3); hoặc chỉ
   cảnh báo.
   **Trả lời:** đỏ, trừ khi có dòng `not_reached`. Phép kiểm chỉ áp cho thực thể có khai `states`.
4. **Thứ tự.** Khuyến nghị là PR 1 rồi PR 2 ngay, và PR 3 khi design-assembly tới phần chế độ bản nháp
   của mục 16.3 bên đó.
   **Trả lời:** làm cả ba liền nhau. Hệ quả đã nêu khi hỏi: hình của `states` được chốt trước khi có
   bên đọc nó, nên có thể phải sửa lại khi design-assembly dùng tới.
