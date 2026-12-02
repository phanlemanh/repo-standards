# Ranh giới ba kho: Repo Standards, design-assembly, delivery-loop

Ngày: 2026-11-14. Trạng thái: chủ kho đã chốt phần «bảng vai × màn × nút» cùng ngày («Tách ba
phần»). Phần còn lại chép từ các quyết định đã có, ghi ở mục Nguồn. Mục «UX: kho nào mang gì» thêm
ngày 2026-11-15, do máy xếp. Trang này chỉ nói việc nào ở kho nào; cách làm từng việc nằm ở kho đó.
Vấn đề đang gặp và hướng đi chung của ba kho xem
[thiết kế tổng quan](three-repo-overview-design.md).

## Mỗi kho trả lời một câu

|                | Repo Standards                                           | design-assembly                                           | delivery-loop                                  |
| -------------- | -------------------------------------------------------- | --------------------------------------------------------- | ---------------------------------------------- |
| Khi nào        | Lúc dựng repo, và mỗi khi thêm khái niệm nghiệp vụ       | Sau khi có nền, và ở repo đã có sẵn                       | Mỗi vòng tính năng                             |
| Trả lời câu    | Repo có gì, nghĩa là gì, ai được làm gì                  | Người dùng nhìn thấy gì, màn ứng xử thế nào               | Lần này làm gì, đã làm đúng chưa               |
| Giữ sổ nào     | Thực thể, thuộc tính, quan hệ, thao tác, vai             | Sổ màn, trạng thái, linh kiện, khuôn, quyết định thiết kế | Không giữ. Chỉ đọc sổ của hai kho kia          |
| Không làm      | Không giữ thứ gì thuộc thiết kế; chỉ gọi design-assembly | Không chấm từng vòng                                      | Không bê từ điển nghiệp vụ hay giá trị về mình |

Chiều đọc đi một hướng: delivery-loop đọc cả hai; design-assembly đọc mô hình nghiệp vụ của Repo
Standards; Repo Standards không đọc sổ của ai. Mỗi sổ chỉ có một bên được ghi. Từ ngày 2026-11-22
Repo Standards gọi design-assembly (mục cuối «Việc đã làm»), và `doctor` chỉ xem sổ lúc ra đời có mặt
không và dấu bản công cụ ghi bản nào, để chỉ tới lệnh của plugin; nó không đọc nội dung sổ.

## Phép thử khi đặt một việc mới

1. Nó là phán xét của một vòng, hay là sự thật đứng yên của repo? Của một vòng thì về
   delivery-loop.
2. Đứng yên: nó nói về nghĩa (Repo Standards) hay về thứ nhìn thấy (design-assembly)?
3. Phép kiểm nối hai sổ đặt ở bên đọc, tức bên đứng sau trong chiều đọc.

## Bảng vai × màn × nút, tách ba phần

| Phần                                                                                                              | Kho             |
| ----------------------------------------------------------------------------------------------------------------- | --------------- |
| Mỗi thực thể đủ thêm, xem, sửa, bỏ cho từng vai; trạng thái của bản ghi; quan hệ có «gỡ» và «đổi»; dấu «dự kiến»  | Repo Standards  |
| Màn hiện thứ gì, có nút nào, nút đặt ở đâu; vai không có quyền thì không thấy; bài kiểm trình duyệt theo vai      | design-assembly |
| Hàng không được bỏ quét vòng đời; thao tác bị loại phải thành câu hỏi; câu giao một động từ; thứ «dự kiến» có chủ | delivery-loop   |

## UX: kho nào mang gì

Máy xếp ngày 2026-11-15, theo phép thử ở trên; chủ kho bảo ghi vào trang này cùng ngày. Hàng «Nên
mang thêm» là đề xuất: mỗi việc vẫn chờ chủ kho cho phép ở kho đó.

UX sai theo ba kiểu, mỗi kiểu thuộc một kho:

- **Thiếu** (không có nút, không có màn): lỗi về nghĩa. Repo Standards giữ.
- **Lệch** (có nhưng đặt sai chỗ, mỗi màn một kiểu, vai không có quyền vẫn thấy): lỗi về thứ nhìn
  thấy. design-assembly giữ.
- **Sai việc** (làm đúng thứ không ai cần, hoặc máy tự bỏ một thao tác): phán xét của một vòng.
  delivery-loop giữ.

|               | Repo Standards                                                                                                                                          | design-assembly                                                                                         | delivery-loop                                                                                                      |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| Câu hỏi UX    | Ai làm được gì, với thứ gì                                                                                                                              | Thứ đó hiện ở đâu, trông và ứng xử thế nào                                                              | Lần này làm gì, đã đúng và đáng chưa                                                                               |
| Đang có       | Thực thể, thuộc tính, quan hệ, thao tác, vai; phép kiểm «mỗi thực thể đủ thêm, xem, sửa, bỏ»                                                            | Bảy tầng quyết định, bảng trạng thái của màn, luật sau một thao tác, sổ màn, sổ chữ, sổ lỗi lọt         | Bốn cổng người, bản đặc tả UX ở Cổng Phạm vi, bước quét cho đủ, phiên thiết kế trên bản bấm được, phiên nghiệm thu |
| Nên mang thêm | Quan hệ có gắn, gỡ, chuyển; phạm vi «của tôi» đòi một quan hệ đã khai; thao tác sửa nêu thuộc tính; thao tác theo trạng thái của bản ghi; dấu «dự kiến» | Sổ màn nối với mô hình nghiệp vụ; bài kiểm trình duyệt theo vai; một thực thể hiện giống nhau ở mọi màn | Đọc hai cuốn sổ kia thay vì khai lại; ba luật của vòng ở dưới                                                      |
| Không mang    | Màn, vị trí nút, luồng                                                                                                                                  | Nghĩa nghiệp vụ, điểm chấm từng vòng                                                                    | Giá trị đứng yên nào                                                                                               |

### Ba chỗ đang lệch

1. **delivery-loop khai lại thứ design-assembly giữ.** Bản đặc tả UX của mỗi tính năng tự kê màn và
   bảng trạng thái. Tìm cả kho delivery-loop ngày 2026-11-15 (nhánh `chuyen-nha`, bản 12/11): không
   tệp nào đọc sổ màn hay bảng trạng thái của design-assembly, không tệp nào nêu tên kho đó. Cùng
   một điều có hai nơi ghi, trái luật «mỗi sổ một bên ghi». Phép đo máy cho bản đặc tả ấy đã bị cắt
   ngày 24/08 vì phải dò chữ trên văn bản; trỏ vào dòng của sổ màn thì đo được mà không dò chữ.
2. **Phần nghĩa của quan hệ, thuộc tính, trạng thái chưa ai nhận.** Ba thao tác thiếu ở
   onehub-inventory mà hai phép kiểm hiện có không thấy đều nằm ở đây:
   - «Nhận căn chưa ai giữ» và «đổi người giữ căn»: mô hình không khai quan hệ nào giữa thành viên
     và căn, trong khi ba thao tác đã dùng phạm vi «của tôi» trên căn. Phép kiểm chỉ soi quan hệ đã
     khai sẽ không bắt được; dấu máy đọc được là phạm vi «của tôi» không có quan hệ đứng sau.
   - «Sửa thông tin căn ngoài giá»: căn khai pháp lý, tài chính, nội thất, tình trạng sử dụng,
     nhưng chỉ có một thao tác sửa tả chung «giá, phí hoặc chi tiết».

   Phần của design-assembly cho hai việc này chờ phần nghĩa ở kho này. Phần nghĩa đã dựng ngày
   2026-11-15 (xem cuối trang): cả ba giờ làm mô hình đỏ; hai thao tác về người giữ căn đỏ qua hai
   bước, xem mục 4 của bản thiết kế.

3. **Ba luật của vòng chưa vào delivery-loop.** Báo cáo RS2 quy khoảng 14 trên 19 ô thiếu cho bước
   thiết kế, không cho sổ nào:
   - hàng có màn không được bỏ bước quét vòng đời;
   - câu giao một động từ phải kê đủ thêm, sửa, bỏ, hoặc nói vế nào để hàng nào;
   - thao tác máy định loại phải thành câu hỏi cho người, có cột «ai quyết».

### Khung UX đặt ở đâu

| Khung                                                                | Chữa kiểu lỗi | Kho                                        |
| -------------------------------------------------------------------- | ------------- | ------------------------------------------ |
| OOUX/ORCA, phần nghĩa: đối tượng, quan hệ, việc làm được, thuộc tính | Thiếu         | Repo Standards                             |
| OOUX/ORCA, phần thể hiện: đối tượng hiện ở màn nào, giống nhau không | Lệch          | design-assembly                            |
| Hook, và các khung về giá trị hay thói quen                          | Sai việc      | delivery-loop, ở Cổng Đáng và Cổng Giá trị |

Khung khác xếp bằng phép thử ở trên.

### Thứ tự

1. Repo Standards: quan hệ, thuộc tính, trạng thái. Hai kho kia đọc từ đây.
2. design-assembly: sổ màn nối với mô hình (đề bài 0003, chủ kho duyệt và đã xây ngày
   2026-11-15), rồi phần quan hệ và thuộc tính bên nhìn thấy.
3. delivery-loop: đọc hai sổ kia, và ba luật của vòng.

## Việc đã làm và chưa làm ở kho này

- Đã làm (gộp vào nhánh chính ngày 2026-11-15): phép kiểm «mỗi thực thể đủ bốn câu trả lời», xem
  [thiết kế](superpowers/specs/2026-11-14-entity-lifecycle-design.md).
- Đã làm (PR 11, gộp vào nhánh chính ngày 2026-11-15, phát hành ở 0.6.0): phạm vi «của tôi» đòi
  một quan hệ đã khai; mỗi quan hệ trả lời gắn, gỡ, chuyển; mỗi thuộc tính có thao
  tác đặt giá trị hoặc có lý do. Xem
  [thiết kế](superpowers/specs/2026-11-15-relations-and-attributes-design.md), mục 4 có số đo trên
  onehub-inventory.
- Chưa làm: trạng thái của bản ghi và bước chuyển; luật khi xoá một đầu của quan hệ; dấu «dự kiến»
  cho thao tác; một thao tác xem nêu nhiều thực thể; đưa «của tôi» vào mã sinh ra; móc chạy phép
  kiểm sau mỗi lần sửa.
- Đã làm (ngày 2026-11-22, lát 3 của đề bài 0013 bên design-assembly): lời gọi. Kỹ năng `new` đặt bộ
  sổ lúc ra đời qua `/design-assembly:adopt --starter` khi lớp `design` bật, rồi mời đi tiếp
  (`/design-assembly:adopt` khi kho dựng với màu thương hiệu, `/design-assembly:new` ở các kho khác);
  `adopt` gọi `audit` rồi `adopt` của plugin ở kho đã có; `doctor` nêu sổ lúc ra
  đời thiếu và dấu bản công cụ tụt. Xem
  [hợp đồng mối nối](seam-contracts.md), mục 6 đến 8. Chưa thử với hai plugin thật: đó là lượt thử cuối
  của đề bài, bên design-assembly.
- Đã làm (ngày 2026-12-02, chủ kho trả lời «Chỉ design-assembly khai»): kỹ năng `new` gọi
  `/design-assembly:init --starter` thay cho `adopt --starter`, và setup thôi ghi phần khai plugin trong
  `.claude/settings.json` ở kho mới: `init` của plugin là bên duy nhất ghi, sau khi chủ kho trả lời câu
  `repo-declares` của nó. Kho dựng trước giữ mục setup đã ghi. Xem
  đề bài `docs/superpowers/specs/2026-12-02-design-system-from-setup-design.md` (PR 118).
- Sàn chưa chuyển: sàn thiết kế (`capabilities/design`), câu hỏi màu thương hiệu và loại bề mặt vẫn ở
  đây, đúng như đề bài 0013 chốt (câu 5). Chúng sẽ chuyển đi khi design-assembly sẵn sàng nhận; khi đó
  Repo Standards chỉ còn lời gọi. Không xây thêm lên phần này.

Hai kho kia chưa nhận phần của mình: đây là đề xuất gửi sang, mỗi việc chờ chủ kho cho phép ở kho
đó.

## Nguồn «đối tượng × việc»: soát ngày 2026-11-30

Máy soát ngày 2026-11-30; chủ kho bảo ghi vào trang này cùng ngày («Ghi vào trang»). Lượt soát chỉ
đọc: không dòng mã nào đổi ở kho nào. Nó trả lời một câu của design-assembly, ở trang «Các chuẩn bên
ngoài quyết cấu trúc của màn thế nào» (PR 189 của kho đó, lúc soát chưa gộp): Repo Standards «giữ
nguồn đối tượng × việc», và hôm nay «không có hình ấy». Mục «Nên mang thêm» ở dưới là đề xuất: mỗi
việc chờ chủ kho quyết.

Câu trả lời ngắn: hình ấy có ở kho này từ 0.6.0, nhưng là hình tự chọn. Một repo không có
`ontology/actions.yaml` thì không có nguồn nào, và kho sản phẩm duy nhất đang dùng một hình khác do
nó tự đặt.

### Đang có ở kho này

- **Bảng thao tác.** Mỗi dòng của `ontology/actions.yaml` khai `entity`, `kind` (`create`, `query`,
  `update`, `delete`, `command`), `roles`, `own` và `output` (một bản ghi hay một danh sách). Đó là
  phần nghĩa của «đối tượng × việc»: ai làm được việc gì, với thực thể nào.
- **Phép kiểm bốn việc.** Khi repo có bảng thao tác, mỗi thực thể phải có thao tác tạo, xem, sửa,
  gỡ, hoặc một lựa chọn ghi dưới `lifecycle:`: `later` (nêu chỗ đã lên kế hoạch), `never` (kèm người
  quyết), `via` (làm qua thực thể cha). Thử ngày 2026-11-30 trên một repo sinh từ `a47b70d`
  (`ts-node`, lớp `ai`, bậc `agent`): thêm một thực thể không có thao tác nào thì
  `tools/wiki_lint.py` thoát 1 với bốn lỗi, mỗi việc một lỗi.
- **«Tạo» khác «thêm».** «Tạo» là `kind: create` trên thực thể; «thêm» cái đã có là `attach` trên
  quan hệ, cùng `detach` và `reassign`.
- **Luồng nghiệp vụ.** Loại trang `flow` của wiki (`wiki/flows`), buộc nối tới thực thể.

### Ba điều làm nguồn ấy chưa dùng được

1. **Repo mặc định không có bảng thao tác.** Mẫu chỉ đặt `ontology/actions.yaml` khi lớp `ai` bật ở
   bậc `agent`; bậc mặc định là `call`. Phép kiểm bốn việc im lặng khi không có tệp ấy. Thử cùng
   ngày trên hai repo sinh ra (`ts-node` mặc định; `react-vite` có lớp `design`): không repo nào có
   tệp, và thêm một thực thể không có thao tác thì `tools/wiki_lint.py` vẫn thoát 0. Repo có màn là
   repo design-assembly cần nguồn này nhất, và đó cũng là repo không có nó.
2. **design-assembly đã đọc mô hình mà không có hợp đồng.** [Hợp đồng mối nối](seam-contracts.md),
   bản mẫu `tests/fixtures/design-assembly/seam.json` và `tests/seams.sh` không nhắc `actions.yaml`
   hay `lifecycle` lần nào. Bảng ở dưới kê thứ bên kia đang đọc; hai khoá trong đó kho này không
   định nghĩa.
3. **onehub-inventory không dùng hình của kho này.** Ở nhánh chính `7e620f0b` của kho đó:
   - `tools/ontology_actions.py` là bản kho ấy tự sửa (559 dòng, bản ở đây 856 dòng), không có phép
     kiểm vòng đời, quan hệ hay thuộc tính;
   - không thực thể nào trong 24 có `lifecycle:`; 14 thực thể có khối `vong_doi` riêng (bốn ô
     `them`, `xem`, `sua`, `go`, và `rieng` cho việc ngoài bốn việc ấy), do
     `tools/coverage_matrix/lifecycle.py` của kho ấy kiểm; khối này còn nối thực thể với màn, là
     phần của design-assembly;
   - cả 37 thao tác khai `scope: {<vai>: own | company}`, không thao tác nào khai `roles`; 8 thao
     tác mang `status: planned`; đầu tệp tả một khoá `states` (trạng thái bản ghi mà thao tác cho
     phép), chưa thao tác nào dùng;
   - một ô `qua_luu` (ở một tệp) nói phần con được thêm hay gỡ ngay trong lần lưu của cha.

   Kho này mới nhận một nửa các khoá ấy: bộ kiểm đọc `scope` để tìm vai «của tôi», nhưng không tả nó
   ở đầu tệp; nó không đọc `status`, nên một thao tác «dự kiến» vẫn được tính là câu trả lời.

Thêm một chỗ nhỏ: tệp mẫu của thực thể có `min` và `unique` trên thuộc tính, nhưng không công cụ nào
đọc hai khoá ấy. Công cụ chỉ đọc `type`, `required`, `values` của enum, `default` và `pii`.

### design-assembly đang đọc gì

Đọc ở nhánh chính `ba5b28d` của kho đó, tệp `templates/tools/design-assembly/screen-actions.mjs` và
`columns.mjs`.

| Tệp của mô hình         | Khoá bên kia đọc                              | Kho này có định nghĩa      |
| ----------------------- | --------------------------------------------- | -------------------------- |
| `ontology/actions.yaml` | `name`, `entity`, `kind`, `roles`             | có                         |
| `ontology/actions.yaml` | `scope` (thay cho `roles`)                    | một nửa: chỉ cho «của tôi» |
| `ontology/actions.yaml` | `status` (`planned` là thao tác dự kiến)      | không                      |
| `ontology/roles.yaml`   | `name`, `inherits`                            | có                         |
| `ontology/entities/*`   | `lifecycle`, gồm `via` và ô `query`           | có                         |
| `ontology/entities/*`   | `display` trên thuộc tính (loại cột của bảng) | không                      |

Khi không có `actions.yaml`, phép kiểm `screen-actions` của bên kia báo «nothing is joined». Trang
của design-assembly ghi «chưa kiểm plugin đã có dữ liệu hành động thuộc đối tượng nào»: plugin đã
có, qua `entity` và `kind` ở bảng trên.

### Nên mang thêm

Theo thứ tự. Việc 1 thêm một sàn cho repo sinh ra, việc 3 và 4 đổi hình của mô hình: cả ba chờ chủ
kho quyết.

1. **Bảng thao tác có mặt ở repo có màn.** Đây là gốc: thiếu nó thì bên kia không có gì để suy ra,
   và phép kiểm bốn việc không chạy.
   Đã làm ngày 2026-11-30, theo ba điều chủ kho quyết cùng ngày: lớp `design` đặt một mô hình mẫu
   khớp màn mẫu (`Item`, `roles.yaml`, `actions.yaml`); tệp mẫu chỉ được đặt lúc lớp của nó tới,
   không do một lần nâng bản; `doctor` tính điểm (`design_actions`). Repo đã có lớp `design` từ trước
   tự thêm bảng thao tác.
2. **Hợp đồng mối nối cho mô hình nghiệp vụ**, ghi đúng các khoá ở bảng trên, kèm bài kiểm ghim
   chúng.
   Đã làm phần ghim nguyên trạng ngày 2026-11-30: [hợp đồng mối nối](seam-contracts.md), mục 9, đọc
   lại ở design-assembly 0.85.0. Phần định nghĩa `scope` và `status` làm ngày 2026-12-01, cùng việc 3.
3. **Nhận hay gạt ba khoá của onehub-inventory:** `scope` theo vai, `status: planned`, `states`. Hai
   khoá sau trùng với hai việc «chưa làm» đã ghi ở mục trên: dấu «dự kiến» cho thao tác, và trạng
   thái của bản ghi cùng bước chuyển. Trạng thái của bản ghi là nền cho bản nháp và cho nút đổi theo
   trạng thái.
   Chủ kho nhận cả ba ngày 2026-11-30
   ([đề bài](superpowers/specs/2026-11-30-record-states-and-planned-actions-design.md), mục 8).
   `scope` và `status: planned` đã làm ngày 2026-12-01: `scope` được đọc đủ, `company` đọc như
   `all`; thao tác dự kiến trả lời như một dòng `later` và rời bảng thao tác của mã sinh ra.
   `states` làm ngày 2026-12-01, là PR thứ ba của đề bài: thực thể khai khối `states` (thuộc tính
   enum giữ trạng thái, trạng thái đầu, trạng thái nháp, các bước chuyển), thao tác nêu nó chạy ở
   trạng thái nào, và mã sinh ra có bảng bước chuyển cùng một hàm để hỏi. design-assembly chưa đọc
   các khoá này.
4. **Phần con lưu cùng cha, và việc riêng ngoài bốn việc.** Hôm nay `lifecycle: {via: <cha>}` chỉ
   nói «làm qua cha»; nó chưa nói phần con được thêm hay gỡ trong một lần lưu. Việc như gộp hai bản
   ghi hay xoá dữ liệu cá nhân là `kind: command`, chưa có chỗ trong câu trả lời của thực thể.
5. **Một bộ kiểm cho onehub-inventory.** Việc này gắn với cách nâng bản ở kho đó.

### Không mang

Bề mặt, chế độ và khuôn của màn; chữ trên nút; lúc biểu mẫu báo lỗi và chỗ đặt nút; đường về; trợ
giúp lần đầu; phép kiểm «đã phủ chưa» (design-assembly cấp, delivery-loop gọi).
`design/behaviors.md` vẫn do kho này dựng (`capabilities/design`, mục States), nhưng dòng «Không xây
thêm lên phần này» ở mục trên vẫn đứng: luật trường và chế độ bản nháp không vào sàn ở đây.

### Chưa kiểm

- Trang của design-assembly đọc ở nhánh trên máy `065237e`, chưa gộp; bản gộp có thể khác.
- Không rõ lượt tìm của design-assembly dùng chữ gì khi ghi «không tệp nào».
- `design-ci-probe` và delivery-loop chưa đọc cho việc này.
- Số liệu của onehub-inventory và design-assembly lấy từ bản trên máy, không kéo về trước khi đọc.

## Nguồn

- design-assembly, quyết định 0005 «Đầu ra theo bậc; ranh giới với hai kho bên cạnh» (duyệt
  2026-11-12) và 0030 «Một sổ màn» (2026-11-14).
- design-assembly, đề bài 0002 «Lớp meta cho nhiều kho», mục Intent: ba điều chủ kho chốt ngày
  2026-11-13.
- delivery-loop, kế hoạch chuyển nhà, mục 6 «Đồng bộ với Repo Standards» (2026-11-11).
- onehub-inventory, báo cáo rà soát RS2 ngày 2026-11-14: 7 thao tác thiếu thật, 5 chỉ hứa trên
  giấy, 7 do máy tự loại.
- design-assembly, đề bài 0003 «Sổ màn nối với mô hình nghiệp vụ» (nhánh
  `claude/so-man-noi-mo-hinh-95de70`; chủ kho duyệt ngày 2026-11-15, phép kiểm đã xây trên nhánh
  đó): số đo trên onehub-inventory.
- onehub-inventory, mô hình nghiệp vụ ở nhánh chính `20a13c2`, đọc ngày 2026-11-15: sổ quan hệ, sổ
  thao tác, thực thể `Listing`.
- delivery-loop, hồ sơ «Bản đặc tả UX» (`dac-ta-ux-vat-hoa-cau-truc`): phép đo máy cắt ngày
  2026-08-24.
- design-assembly, trang `docs/trials/how-outside-standards-settle-screen-structure.md`, mục «Phạm
  vi từng kho, nếu chữa tận gốc» (nhánh `claude/park-screen-structure` ở `065237e`, PR 189 chưa
  gộp), đọc ngày 2026-11-30.
- design-assembly, nhánh chính `ba5b28d`, đọc ngày 2026-11-30: `screen-actions.mjs`, `columns.mjs`,
  `check.mjs`.
- onehub-inventory, nhánh chính `7e620f0b`, đọc ngày 2026-11-30: `ontology/actions.yaml`,
  `ontology/entities/`, `tools/ontology_actions.py`, `tools/coverage_matrix/lifecycle.py`.
- Kho này ở `a47b70d`: ba repo sinh ra để thử ngày 2026-11-30 (`ts-node` mặc định; `ts-node` với lớp
  `ai` bậc `agent`; `react-vite` với lớp `design`).
