# Setup như một buổi tư vấn: hỏi ý định, trình lý lẽ, dừng ở chỗ người quyết

Ngày 2026-11-22. Trạng thái: chủ kho duyệt bản viết này ngày 2026-11-22. Trong buổi thảo luận ngày 22/11 chủ kho đã
chốt bốn điều: (1) hướng 2 ở mục 4: hỏi ý định trước, suy ra từng tầng có lý lẽ, dừng ở chỗ rẽ thật;
(2) đường mặc định của `/repo-setup:new` dừng tối đa ba lần trước khi dựng kho: bản hiểu ý định, hình
dạng sẽ dựng, duyệt cuối; (3) không hỏi bậc `starter` hay `team`: hỏi hoàn cảnh rồi suy ra bậc, và
hoàn cảnh gồm ai cùng làm, kho có giữ dữ liệu cá nhân hay khoá thanh toán không, và việc trên kho chạy
ở một máy hay nhiều máy; (4) thêm luật 12 vào [nguyên tắc của setup](../../setup-principles.md). Mọi
điểm khác trong trang này là đề xuất của người viết, và được ghi là «đề xuất». Chưa có gì được dựng.

Ngày 2026-12-01 bản này được rà lại với `main` (`0.10.6.dev0`, sau bản phát hành 0.10.5). Những chỗ đổi
so với bản chủ kho đã duyệt nằm ở mục 12. Ba chỗ trong đó đổi thiết kế chứ không chỉ sửa cho khớp mã,
và chủ kho đồng ý cả ba cùng ngày. Chủ kho cũng chốt luật phân xử ngôn ngữ còn mở: sản phẩm có hoặc sẽ
có màn hình thì TypeScript, không có màn hình thì Python (5.2).

Tài liệu liên quan: [thiết kế setup có dẫn dắt ngày 04/11](2026-11-04-guided-setup-design.md), bản này
sửa luồng của nó; [thiết kế bảng tự chủ ngày 22/11](2026-11-22-outside-work-and-autonomy-card-design.md),
bản này mượn khuôn của nó; [báo cáo kiểm tra trải nghiệm người dùng ngày 22/11](../../reports/2026-11-22-ux-audit.md);
[lượt mô phỏng một người mới ngày 24/11](../../reports/2026-11-24-newcomer-simulation.md).

## 1. Ý định

Người dùng plugin thấy mất quyền điều khiển và không hiểu vì sao: plugin trả về một kết quả như từ
trong hộp đen. Chủ kho muốn plugin làm việc như một chuyên gia hàng đầu: hỏi để rõ bối cảnh và ý định
thật, đi qua từng tầng, ở mỗi tầng trình các nhánh đã cân và lý do chọn (Tree of Thought), chỉ ra lựa
chọn ở tầng này ràng buộc tầng khác thế nào (Graph of Thought), và người dùng học được qua chính buổi
setup.

### Bằng chứng

Ngày 22/11 chủ kho chạy `/repo-setup:new` hai lần, mỗi lần gõ một câu: «ứng dụng tương tự salesforce
dành cho lĩnh vực bất động sản» và «ứng dụng mô hình kinh doanh và sản phẩm tương tự như shopify».
Plugin là bản 0.9.0; lời của bước 1 đến 5 trong skill giống hệt `main`.

| | Salesforce bất động sản | Mô hình Shopify |
| --- | --- | --- |
| Câu hỏi trước khi quyết | 0 | 0 |
| Tầng máy tự quyết | 10 | 10 |
| Thời gian chỉ thấy dòng trạng thái | 3 phút 44 giây | 2 phút 47 giây |
| Bước 2 của skill: bày toàn cảnh, mời nêu điều đã nghĩ | bị bỏ qua | bị bỏ qua |
| Câu hỏi ở cuối | 3, gộp một hộp | 1 |
| Người dùng trả lời | chọn ngược cả hai phương án «khuyên dùng», rồi «muốn sửa trước» | bỏ dở |

Năm điều đọc ra:

1. **Chuyên gia đứng sai đầu.** Thứ tự hiện nay: quyết mười tầng, phản biện tìm ra chỗ hổng, rồi mới
   hỏi. Các câu phản biện đặt ra chính là câu một chuyên gia hỏi trước tiên: một công ty hay nhiều
   công ty cùng dùng, ai được thấy gì, nền tảng thu phí bằng cách nào, «ứng dụng» là có màn hình hay
   chỉ là API.
2. **Giả định trông giống hệt quyết định.** Máy tự đổi tên dự án, tự cho là thị trường Việt Nam, tự cho
   là một người làm, và biến «ứng dụng» thành API không màn hình, không cơ sở dữ liệu, không đăng nhập.
   Tất cả ghi `source: proposed`, lẫn với lựa chọn vô hại.
3. **Lý lẽ có nhưng người dùng không đọc được.** Mỗi tầng trong `setup-blueprint.yaml` có `why` và
   `rejected`, nhưng viết bằng tiếng Anh trong tệp YAML; bảng duyệt cuối chỉ có một cột lý do và
   không có nhánh bị loại.
4. **Người càng giao nhiều thì càng nhận ít lý do.** `references/tour.md` chỉ thêm mục «Decisions»
   cho người làm nghề. Phản biện chỉ cho người mới xem «điều họ phải quyết». Hệ thống coi người mới là
   người không cần lý do.
5. **Quan hệ giữa các tầng không được trình ra, và đồ thị còn thiếu cạnh.** `blueprint.py dependents
   quality` chỉ in `governance`, trong khi thứ lớp `container` sinh ra phụ thuộc bậc. Ở phiên
   Salesforce, mâu thuẫn «container ở bậc `starter` hứa một cổng duyệt production chỉ bậc `team` mới
   có» do phản biện bắt, không do mã. Lời hứa sai đó đã sửa ở bản 0.10.5 (PR 83); cạnh thiếu trong đồ
   thị thì còn nguyên.

Hai điều phụ: cả hai phiên đều hỏi «`starter` hay `team`?» ở cuối, trái với lời của skill («Do not ask
the user to choose a level»), vì phản biện đẩy; và skill không có mẫu định dạng blueprint, nên một
phiên lục `README.md`, phiên kia đọc `setup-blueprint.yaml` của thư mục bên cạnh làm mẫu.

**Lượt mô phỏng người mới ngày 24/11** (bản 0.10.4, một người mới do máy đóng vai, hai lượt) cho cùng
hình ảnh và thêm ba điều bản này phải giữ:

- Người mới chờ 130 đến 161 giây chỉ thấy dòng công cụ, rồi nhận một bảng mười tầng. Số lần phải trả
  lời chỉ là hai. Ít điểm dừng không làm họ hiểu hơn.
- Ở lượt người mới hỏi «X là gì?», bốn vòng từ mới (Python, máy chủ, container, volume) kết thúc bằng
  «mình thấy mệt rồi … cứ ok»: họ duyệt vì mệt, không vì hiểu. Ba trong bốn từ đến từ tầng triển khai,
  thứ họ không xin. Trình lý lẽ mà kéo theo từ mới thì phản tác dụng.
- Cùng một yêu cầu, hai lượt cho hai stack khác nhau (`ts-api` và `fastapi`). Với người giao hết cho
  máy, lựa chọn đang phụ thuộc lượt chạy.

### Khuôn đã có trong nhà

Trong 14 chỗ người chạm mặt setup, bốn chỗ đã làm đúng việc của một người tư vấn, và đều được thiết
kế sau ngày 16/11: thẻ tự chủ (`make autonomy`), skill `autonomy-change`, chú thích trong
`governance/autonomy.yaml`, và `/repo-setup:explain`. Thẻ tự chủ dùng bốn cột WHEN, YOU DO, WHY,
SWITCH: cột SWITCH là nhánh khác kèm cái giá của nó. Skill `autonomy-change` có câu: khi lời của người
dùng hiểu được theo nhiều cách thì nêu từng cách và hệ quả, để người chọn, vì ý định là của họ. Bản
thiết kế này đưa đúng khuôn đó vào cuộc trò chuyện của `new`.

## 2. Mục tiêu, không phải mục tiêu, điều làm hỏng

Mục tiêu:

- Trước khi tầng nào được quyết, người dùng thấy máy hiểu ý định của họ thế nào, và máy đang đoán
  điều gì.
- Máy chỉ hỏi về ý định và hoàn cảnh, bằng lời của người dùng, và chỉ khi câu trả lời làm đổi lựa chọn
  ở ít nhất hai tầng.
- Mỗi tầng có lựa chọn thật hiện ra thành một thẻ lý lẽ: chọn gì, vì điều nào người dùng đã nói, nhánh
  nào bị loại và khi nào nhánh đó thắng, kéo theo gì ở tầng khác, đổi bằng cách nào.
- Quan hệ giữa các tầng là dữ liệu máy đọc được, không chỉ là lời trong trang tầng.
- Người giao hết cho máy vẫn nhận đủ lý do, trong cuộc trò chuyện và trong kho.
- Đường mặc định dừng tối đa ba lần trước khi dựng.

Không phải mục tiêu:

- Không đưa lại bảng câu hỏi dài của bản 0.3.0.
- Không hỏi bậc, không hỏi gì về mức tự chủ của agent (quyết định ngày 22/11).
- Không đổi thứ `apply.py` sinh ra. Kho sinh ra không thêm điểm dừng nào (luật 3).
- Không sửa các chỗ chạm ngoài cuộc trò chuyện của `new`: xem mục 8.

Điều làm bản này hỏng dù vẫn chạy được:

- Máy dừng để người duyệt một lựa chọn kỹ thuật. Đó là dùng người làm người kiểm.
- Câu hỏi có thuật ngữ mà người mới không trả lời được («monolith hay microservice?»).
- Thẻ lý lẽ nêu lý do chung chung, không trích điều người dùng đã nói hay một giả định có đánh dấu.
- Một giả định không được đánh dấu là giả định.
- Phản biện vẫn là nơi đầu tiên đặt ra câu hỏi về ý định.
- Máy hỏi «`starter` hay `team`?», ở bất kỳ bước nào, kể cả sau phản biện.
- Lý lẽ viết bằng một ngôn ngữ khác ngôn ngữ người dùng đang nói.
- Thẻ lý lẽ đưa vào từ mới mà người dùng không xin, để rồi họ phải hỏi «X là gì?» (thêm ngày 01/12, từ
  lượt mô phỏng người mới).
- Cùng một bộ câu trả lời cho ra hai lựa chọn khác nhau ở hai lượt chạy (thêm ngày 01/12).

## 3. Ràng buộc

- Luật 12 mới (mục 5.8): buổi setup chỉ dừng ở chỗ người quyết.
- Script của plugin chỉ dùng thư viện chuẩn Python 3.11 trở lên. `apply.py` vẫn là đường duy nhất tạo
  tệp từ preset.
- Mọi `SKILL.md` dưới 500 dòng; chi tiết để ở `references/`.
- `bash tests/run.sh` chạy không cần mạng, trên bash 3.2.
- Tệp trong `plugins/repo-setup/` viết tiếng Anh; cuộc trò chuyện theo `conversation_language`.
- `setup-blueprint.yaml` của các bản trước vẫn phải qua `blueprint.py check`.
- Không thêm tệp nào vào kho sinh ra chỉ để chứa lý lẽ: kho bậc `starter` đã nặng (báo cáo kiểm tra
  trải nghiệm, F1).

## 4. Các hướng đã cân

Bài toán có hai câu hỏi độc lập.

**A. Máy biết ý định bằng cách nào?**

| Nhánh | Là gì | Kết quả |
| --- | --- | --- |
| A1 | Đoán từ một câu, như hiện nay | Loại: chính là hộp đen |
| A2 | Bảng câu hỏi cố định, kiểu 0.3.0 | Loại: hỏi cả điều người mới không trả lời được |
| A3 | Bản hiểu ý định: nói điều đã hiểu, điều đang đoán, hỏi tối đa ba câu rẽ nhánh | **Chọn** |
| A4 | Phỏng vấn tự do | Loại: không có giới hạn, mỗi lần một khác, không viết được bài kiểm |

**B. Lý lẽ hiện ra lúc nào, và dừng ở đâu?**

| Nhánh | Là gì | Kết quả |
| --- | --- | --- |
| B1 | Một bảng ở cuối, như hiện nay | Loại: người dùng nhận một việc đã rồi |
| B2 | Mỗi tầng một thẻ lý lẽ, hiện trong lúc máy làm; dừng ở chỗ rẽ thật | **Chọn** |
| B3 | Dừng ở mọi tầng | Giữ làm độ sâu tự chọn, không làm mặc định |

Ba hướng ghép từ hai cây đó:

| | Hướng 1: lý lẽ hiện ra | Hướng 2: hỏi ý định, suy ra, dừng ở chỗ rẽ | Hướng 3: tư vấn từng tầng |
| --- | --- | --- | --- |
| Ghép từ | A1 + B1 làm kỹ hơn | A3 + B2 | A3 + B3 |
| Sửa được | Lý do, nhánh bị loại, giả định | Thêm ý định và quan hệ giữa các tầng | Như hướng 2, kiểm soát tối đa |
| Không sửa được | Ý định vẫn là đoán | Người muốn chọn từng tầng phải nói ra | Người mới bị hỏi điều kỹ thuật |
| Lần dừng trước khi dựng | 1 | 1 đến 3 | 7 đến 9 |

Chủ kho chọn hướng 2. Lý do nó hơn hai hướng kia là các lựa chọn bên trong đỡ nhau:

- Hỏi ý định trước thì lý do ở mỗi tầng trích được lời của người dùng.
- Lý do trích lời của người dùng thì máy không cần dừng ở từng tầng: đọc là thấy đúng hay sai.
- Chỗ rẽ là dữ liệu thì số câu hỏi có giới hạn, và viết được bài kiểm.
- Ràng buộc giữa các tầng là dữ liệu thì mâu thuẫn do mã bắt, phản biện chỉ lo phần mã không biết:
  không trả token hai lần cho một phán xét (luật 6).

Hướng 1 nằm trọn trong hướng 2, nên làm được trước như đợt đầu (mục 9).

Ba điểm căng với quyết định cũ, chủ kho đã quyết ngày 22/11:

| Điểm căng | Quyết định |
| --- | --- |
| Thiết kế 04/11 ghi «người mới bị hỏi nhiều hơn hiện tại» là điều làm nó hỏng | Chấp nhận tối đa ba lần dừng trước khi dựng. Dòng đó của thiết kế 04/11 hết hiệu lực |
| Ngày 22/11: lúc dựng kho không hỏi gì về mức tự chủ | Vẫn không hỏi bậc. Hỏi hoàn cảnh (ai cùng làm, việc chạy ở một hay nhiều máy, kho có giữ dữ liệu cá nhân hay khoá thanh toán), rồi suy ra bậc và trình cách suy |
| Luật 3 và mục 43 chỉ giữ kho sinh ra, chưa nói gì về buổi setup | Thêm luật 12 |

## 5. Thiết kế

Mọi điều trong mục này là đề xuất của người viết, trừ bốn điều chủ kho đã chốt ở đầu trang.

### 5.1 Bốn khái niệm

| Tên trong mã | Tên khi nói với người dùng | Là gì |
| --- | --- | --- |
| `fork` | chỗ rẽ | Một điều về ý định hay hoàn cảnh mà câu trả lời làm đổi lựa chọn của một hay nhiều tầng |
| `brief` | bản hiểu ý định | Điều máy đã hiểu, điều máy đang đoán, và các chỗ rẽ còn mở |
| card | thẻ lý lẽ | Cách trình một tầng: chọn, vì, nhánh bị loại, kéo theo, đổi bằng cách nào |
| `consequence` | điều kéo theo | Một câu nói được về quan hệ giữa hai lựa chọn ở hai tầng |

### 5.2 Chỗ rẽ là dữ liệu

`references/layers.toml` thêm bảng `[[fork]]`. Mỗi chỗ rẽ có:

- `id`, và `question`: câu hỏi bằng lời thường, tiếng Anh, skill dịch khi nói;
- `layers`: các tầng nó làm đổi;
- `answers`: hai đến ba câu trả lời có tên;
- `default`: câu trả lời máy lấy khi không hỏi được. Chỗ rẽ nào cũng có, vì độ sâu `auto` không hỏi gì;
- `ask`: `true` khi chỗ rẽ được phép thành câu hỏi. Chỉ chỗ rẽ làm đổi từ hai tầng trở lên mới được
  `ask = true`;
- `not_applicable`: như của tầng, một bảng từ preset tới lý do. Chỗ rẽ không áp dụng cho loại kho đó
  thì bị bỏ, không hỏi và không đoán.

Một chỗ rẽ có ba trạng thái. **Đã định**: người dùng nêu thẳng (`source: user`), hoặc lời của họ đã
hàm ý (`source: derived`; ví dụ «CRM» hàm ý kho giữ dữ liệu cá nhân, «công cụ nhỏ cho quán của tôi»
hàm ý một tổ chức). **Phải hỏi**: còn mở và `ask = true`. **Giả định**: còn mở mà `ask = false`, hoặc
đã quá ba câu hỏi; máy lấy `default`, ghi `source: assumed`, và trình ra ở khối «Tôi đoán».

Bảy chỗ rẽ của bản đầu:

| `id` | Câu hỏi, bằng lời thường | Tầng bị đổi | `ask` | `default` |
| --- | --- | --- | --- | --- |
| `surface` | Người dùng cần màn hình ngay, cần phần máy chủ trước, hay đây là công cụ dòng lệnh, thư viện? | stack, design, repo | có | máy chủ trước |
| `users` | Một tổ chức dùng, hay nhiều tổ chức cùng dùng như khách hàng? | domain, quality | có | một tổ chức |
| `workplace` | Ai làm việc trên kho này, và ở mấy máy: một người một máy, một người nhiều máy hay phiên trên đám mây, hay nhiều người? | context, quality | có | một người, một máy |
| `sensitive` | Kho có giữ dữ liệu cá nhân, khoá thanh toán hay tiền không? | quality, domain | có | không |
| `ai_need` | Sản phẩm có tự gọi mô hình AI không, để làm gì? | ai, stack, domain, governance | không | không gọi |
| `consumers` | Có hệ thống hay đối tác nào khác gọi vào không? | architecture | không | chỉ ứng dụng của mình |
| `market` | Người dùng và dữ liệu ở nước nào? | design, domain | không | lấy theo ngôn ngữ cuộc trò chuyện |

Ba điều chủ kho nêu để suy ra bậc nằm ở hai chỗ rẽ: `sensitive`, và `workplace`, là chỗ gộp «ai cùng
làm» với «một máy hay nhiều máy» vào một câu hỏi, vì nhiều người thì luôn là nhiều máy, còn một người
vẫn có thể chạy ở nhiều máy. «Máy» ở đây là máy làm việc trên kho, không phải máy chạy sản phẩm (chủ
kho xác nhận ngày 22/11). `workplace` đổi tầng `context` vì nó định chủ kho là một tài khoản hay một
đội, và ở bậc `team` điều đó định luật nhánh có đòi code owner duyệt hay không. Nó không bật
`github-agents`: luật «không bật khi chưa được yêu cầu» giữ nguyên.

Bốn chỗ rẽ được phép hỏi, mà mỗi lần chỉ hỏi tối đa ba. Khi cả bốn còn mở, máy hỏi ba chỗ đổi nhiều
tầng nhất và lấy `default` cho chỗ còn lại, có đánh dấu. Các câu hỏi độc lập với nhau: không câu nào
chờ câu trả lời của câu khác, nên đi chung một hộp hỏi được.

`ai_need`, `consumers` và `market` có `ask = false` vì đoán sai thì rẻ: người dùng thấy giả định ở
khối «Tôi đoán» và sửa bằng một câu.

Không chỗ rẽ nào đổi tầng triển khai. Từ bản 0.10.5, tầng đó mặc định là «chưa có gì: chạy ở máy bằng
`make dev`», và trang tầng dặn không nhắc tới container, image hay registry khi người dùng không nhắc
(sửa sau lượt mô phỏng người mới). Bản này giữ đúng như vậy: container chỉ vào khi người dùng xin.

Chủ kho của tầng `context` vẫn lấy theo luật ba bước của `layers/context.md` (remote, rồi tài khoản
`gh`, rồi tên trong git), không hỏi. Trường hợp trang đó bảo hỏi, là bậc `team` mà chưa có tên tài
khoản GitHub, thì câu hỏi đi chung hộp với lần dừng hình dạng: lúc đó bậc đã suy ra xong. Nó không
thành một lần dừng riêng.

**Một bộ câu trả lời, một lựa chọn.** Mục suy ra của mỗi trang tầng phải cho đúng một phương án với
mỗi tổ hợp câu trả lời. Chỗ hai preset ngang nhau thì trang tầng nêu luật phân xử.

**Ngôn ngữ, khi người dùng không nêu** (chủ kho chốt ngày 01/12). Luật đọc câu trả lời của chỗ rẽ
`surface`:

| `surface` | Ngôn ngữ | Preset |
| --- | --- | --- |
| màn hình ngay | TypeScript | `react-vite` |
| máy chủ trước, màn hình làm sau | TypeScript | `ts-api` |
| công cụ dòng lệnh, thư viện, worker, không có màn hình | Python | `python`, hoặc `fastapi` khi nó phục vụ HTTP |

Lý do: preset màn hình (`react-vite`) và lớp thiết kế viết bằng TypeScript, nên một sản phẩm sẽ có màn
hình giữ một ngôn ngữ từ máy chủ tới màn hình. Ngôn ngữ người dùng đã nêu, hay đã quen, luôn đứng trước
luật này. Dòng «otherwise `python`» của `layers/stack.md` được thay bằng bảng trên. Trước đó ba trong
bốn phiên thật đã chọn TypeScript với lý do «cùng ngôn ngữ với màn hình sẽ làm sau», trái với lời của
trang tầng; lượt mô phỏng người mới cho hai stack khác nhau với cùng một yêu cầu.

Mỗi trang tầng (`references/layers/<id>.md`) đổi dòng «Recommendation when the user hands this to
Claude» thành một mục suy ra: với từng chỗ rẽ của tầng, câu trả lời nào dẫn tới phương án nào. Trang
tầng chỉ nêu chỗ rẽ mà `layers.toml` ghi cho tầng đó, và ngược lại.

**Suy ra bậc.** Tầng `quality` không bao giờ hỏi bậc. Bậc là `team` khi một trong ba điều đúng:
`workplace` không phải «một người một máy», `sensitive` là có, hoặc `users` là nhiều tổ chức. Ngoài ra
là `starter`. Thẻ lý lẽ của tầng nói điều nào đã dẫn tới bậc đó, và bậc kia cho thêm hay bớt gì tính
bằng «khi nào anh bị gọi». Số tệp của hai bậc hiện ở duyệt cuối: bậc đã chọn lấy từ lượt chạy thử theo
blueprint, bậc kia lấy từ một lượt `apply.py --dry-run` chạy bằng cờ với cùng các lựa chọn.

Luật suy ra bậc nằm trong mã, không chỉ trong lời của trang tầng: ở hai phiên thử, mô hình đã vượt lời
cấm hỏi bậc. Khi blueprint có khối `brief`, `blueprint.py check` từ chối một tầng `quality` có bậc khác
với bậc suy ra từ các chỗ rẽ, trừ khi tầng đó ghi `source: user`, tức người dùng tự nêu bậc.

Lệnh mới `blueprint.py forks [FILE]`: không có `FILE` thì in mọi chỗ rẽ; có `FILE` thì in chỗ rẽ nào
đã định, chỗ nào là giả định, chỗ nào còn mở, và đánh dấu tối đa ba chỗ phải hỏi. Thứ tự: chỗ rẽ đổi
nhiều tầng hơn đứng trước; bằng nhau thì theo thứ tự tầng. Skill hỏi đúng các chỗ lệnh này đánh dấu,
không tự nghĩ thêm câu hỏi. Việc lời của người dùng đã hàm ý một chỗ rẽ hay chưa là phán xét của mô
hình: nó ghi `source: derived` kèm câu đã dựa vào, và câu đó hiện ở khối «Tôi hiểu».

### 5.3 Luồng mới của `/repo-setup:new`

Bước 1 (kiểm máy) và các bước từ lúc dựng trở đi giữ nguyên. Bước 2 đến 5 thành:

| Bước | Máy làm gì | Dừng? |
| --- | --- | --- |
| 2. Bản hiểu ý định | Nói điều đã hiểu, điều đang đoán, các tầng sẽ đi qua. Hỏi các chỗ rẽ còn mở, tối đa ba câu, trong một hộp hỏi; mỗi câu nói nó đổi tầng nào | Chỉ khi còn chỗ rẽ phải hỏi |
| 3. Hình dạng | Suy ra năm tầng đầu (context, repo, architecture, ai, stack), trình thẻ của từng tầng, nói thứ plugin không dựng | Một lần, trừ khi cả năm tầng đều do người dùng nêu hoặc chỉ có một đáp án |
| 4. Các tầng còn lại | Suy ra domain, design, quality, delivery, governance; trình thẻ của từng tầng | Không |
| 5. Duyệt cuối | Giả định đứng đầu, rồi tóm tắt theo tầng, điều kéo theo, phản biện, bản chạy thử | Một lần |

Như vậy đường mặc định dừng từ một đến ba lần trước khi dựng. Mọi lần dừng trả lời được bằng «đi
tiếp». Con số ba đếm các lần người quyết về thứ sẽ dựng. Các lần xin phép chạm ra ngoài thư mục giữ
nguyên như `main` đang có và không tính vào đó: cài Python mới khi máy thiếu (bước 1), tạo kho GitHub
hay đẩy lần đầu, `make eval`, lời mời commit, một lần đồng ý cho `github_setup.py --apply`, và từ bản
0.10.5 là lời mời đi tiếp với plugin design-assembly ở bước 8. Các câu hỏi của plugin đó nằm trên danh
sách chờ của riêng nó, setup không trả lời thay.

**Lần dừng hình dạng không phải là duyệt lựa chọn kỹ thuật.** Câu hỏi ở đó là «sau buổi này anh có thứ
này và chưa có thứ kia, đúng thứ anh cần chưa?», nói bằng lời về sản phẩm: có màn hình hay không, mấy
kho, plugin không dựng gì. Người dùng không bị hỏi `ts-api` có đúng không. Hai phiên thử cho thấy đây
là chỗ ý định và thứ được dựng lệch nhau nhiều nhất: người dùng xin một ứng dụng và nhận một API.

**Độ sâu.** Vẫn một luồng. Ba độ sâu hiện có thành bốn, đổi được ở bất kỳ tầng nào. Máy không suy ra
độ sâu nữa: đường mặc định là `guided`, và bản hiểu ý định kết bằng một dòng nói người dùng đổi được.
`blueprint.py` hiện không kiểm giá trị của `depth`, và các blueprint cũ mang nhiều tên khác nhau
(`hand-over`, `hand-it-to-claude`): chúng vẫn được nhận.

| `depth` | Khi nào | Dừng trước khi dựng |
| --- | --- | --- |
| `guided` | Mặc định | 1 đến 3, như bảng trên |
| `auto` | Người dùng nói «cứ làm thẳng» | 1: duyệt cuối. Bản hiểu ý định và thẻ vẫn hiện, mọi chỗ rẽ mở thành giả định |
| `review` | Người dùng muốn xem từng tầng | Ở mỗi tầng có lựa chọn thật |
| `prepared` | Người dùng dán thiết kế có sẵn | Chỉ ở chỗ thiếu hoặc mâu thuẫn |

**Bước 2 hiện ra thế nào.** Ba khối, theo thứ tự: «Tôi hiểu» (lấy từ lời người dùng), «Tôi đoán»
(mỗi dòng một giả định, kèm tầng nó đổi), «Cần anh nói» (các chỗ rẽ phải hỏi). Sau đó là danh sách
các tầng với trạng thái, như bước 2 hiện nay, và lời mời nêu điều đã quyết. Tên dự án lấy từ thư mục
là một giả định; đổi tên cũng là giả định, và nằm ở khối «Tôi đoán».

**Thẻ lý lẽ.** Tầng có lựa chọn thật hiện năm dòng:

```text
<Tầng>: <phương án đã chọn>  [tự động | tự động một phần | ghi quyết định, làm tay]
  vì:         <điều người dùng đã nói, hoặc «tôi đoán: …»>
  nhánh loại: <phương án khác>; thắng khi <hoàn cảnh>
  kéo theo:   <điều nó buộc hoặc loại ở tầng khác; thứ plugin không dựng>
  đổi:        <nói câu gì để đổi; sau khi dựng thì đổi là việc tay hay không>
```

Tầng chỉ có một đáp án, hoặc không áp dụng, vẫn một dòng như hiện nay. Dòng «vì» không được là lý do
chung của phương án: nó phải nêu một chỗ rẽ đã có câu trả lời, một câu người dùng đã nói, hoặc một giả
định có đánh dấu.

**Thẻ không kéo theo từ mới** (thêm ngày 01/12). Thẻ nói bằng lời về sản phẩm trước, tên kỹ thuật của
phương án đứng trong ngoặc. Mỗi thẻ đưa vào nhiều nhất một từ kỹ thuật người dùng chưa dùng, kèm một
mệnh đề giải thích ngay tại chỗ. Nhánh bị loại nào chỉ nói được bằng một từ mới nữa thì không lên thẻ:
nó nằm trong blueprint, và hiện ra khi người dùng hỏi «còn cách nào khác?». Lý do: ở lượt mô phỏng
người mới, mỗi lời giải thích đều đúng và dễ hiểu, nhưng bốn vòng từ mới làm người dùng duyệt vì mệt.

**Duyệt cuối.** Thứ tự mới: (1) giả định còn lại, mỗi dòng nói đổi nó thì tầng nào đổi; (2) mỗi tầng
một dòng, gồm lựa chọn và chỗ rẽ nó dựa vào; (3) điều kéo theo do `blueprint.py consequences` in ra;
(4) phản biện; (5) bản chạy thử, gồm việc tay và tệp xung đột. Lời kết là một câu hỏi duyệt, không
phải «anh muốn sửa gì?» kèm danh sách gợi ý.

**Khi người dùng đổi một câu trả lời.** Máy chạy `blueprint.py dependents` như hiện nay, đánh dấu các
tầng phụ thuộc là `needs_review`, suy lại, và trình lại thẻ của đúng các tầng đã đổi, kèm một dòng
«tầng còn lại không đổi vì …».

### 5.4 Quan hệ giữa các tầng là dữ liệu

Hai thay đổi trong `references/layers.toml`:

1. **Sửa cạnh thiếu.** `delivery` phụ thuộc thêm `quality`, vì thứ lớp `container` sinh ra khác nhau
   giữa hai bậc. Người dựng rà lại các cạnh còn lại theo cùng câu hỏi: lựa chọn ở tầng A có làm đổi
   thứ tầng B sinh ra không.
2. **Thêm bảng `[[consequence]]`.** Mỗi hàng có `when` (một hay nhiều điều kiện, mỗi điều kiện là một
   lựa chọn của tầng, `tầng.khoá = giá trị`, hoặc một câu trả lời của chỗ rẽ), `say` (một câu tiếng Anh
   nói được với người dùng), và `layers` (các tầng liên quan). Hàng không chặn gì:
   nó là điều phải nói ra. Việc chặn tổ hợp sai vẫn ở chỗ cũ (`apply.py`, `blueprint.py check`), để
   một phép kiểm chỉ ở một chỗ (luật 8).

Các hàng của bản đầu, lấy từ lời đang nằm rải trong trang tầng và từ hai phiên thử:

| Khi | Điều kéo theo |
| --- | --- |
| `delivery.deploy = container` và `quality.level = starter` | Chỉ có image và chạy thử ở máy; đưa lên staging và cổng duyệt production đến ở bậc `team` |
| `stack.preset` là `ts-api` hay `fastapi` | Kho này không có màn hình: tầng thiết kế không áp dụng, màn hình là một kho khác |
| `stack.preset = react-vite` | Không có máy chủ: không giữ được khoá bí mật, không dùng được lớp `ai` |
| `ai.ai_tier = agent` | Kéo theo ontology mẫu và lớp `mcp` |
| `governance` có `github-agents` | Cần bậc `team`, GitHub App, một khoá và tiền API |
| `quality.level = team` | Thêm chính sách ai quyết việc gộp, sổ việc ngoài kho, và các lần người được gọi mà `make autonomy` in ra |
| `domain` có gieo khái niệm và `users` là nhiều tổ chức | Khái niệm gốc là tổ chức thuê; mọi bản ghi thuộc đúng một tổ chức; việc lọc theo tổ chức là việc tay |

Lệnh mới `blueprint.py consequences FILE` in các câu `say` đang đúng với blueprint đó. Skill dùng nó
cho dòng «kéo theo» của thẻ và cho duyệt cuối.

### 5.5 Blueprint

Thêm một khối `brief` ở cấp cao và hai khoá ở mỗi tầng. Khoá giữ tiếng Anh; nội dung của `understood`,
`why`, `rejected`, `manual_steps` viết bằng `docs_language`.

```yaml
status: designing
depth: guided
conversation_language: vi
docs_language: vi
brief:
  understood: "CRM cho môi giới bất động sản: khách, bất động sản, giao dịch"
  forks:
    users: {answer: many, source: user}
    surface: {answer: server-first, source: user}
    workplace: {answer: one-person-one-machine, source: user}
    sensitive: {answer: "yes", source: derived}
    ai_need: {answer: none, source: assumed}
layers:
  quality:
    status: decided
    source: derived
    because: [sensitive, users]
    automation: automated
    choice: {level: team}
    why: "Kho giữ dữ liệu cá nhân của khách của nhiều công ty"
    rejected:
      - {option: starter, wins_when: "một người, một máy, không giữ dữ liệu cá nhân"}
    manual_steps: []
```

- `source` của một chỗ rẽ hay một tầng là một trong bốn giá trị: `user` (người dùng nêu thẳng),
  `derived` (suy ra từ điều người dùng nói), `assumed` (máy đoán), `proposed` (giá trị của các bản
  trước, vẫn được nhận, skill mới không ghi nữa).
- `because` nêu `id` của các chỗ rẽ mà lựa chọn dựa vào.
- `rejected` hiện không được kiểm, và đang có hai dạng: một chuỗi (hai phiên thử), hoặc `{option, why}`
  (các blueprint mẫu và thiết kế 04/11). Cả hai vẫn được nhận. Skill mới ghi `{option, wins_when}`, có
  thể kèm `why`.
- `blueprint.py check` thêm bốn phép kiểm: `source` phải là một trong bốn giá trị; mọi `id` trong
  `brief.forks` và `because` phải có trong `layers.toml`; `answer` phải là một câu trả lời có tên của
  chỗ rẽ đó; và bậc phải khớp với bậc suy ra (5.2). Blueprint không có khối `brief` vẫn hợp lệ, và
  không bị kiểm bậc.

Tệp mới `references/blueprint.md` là mẫu định dạng: một blueprint đầy đủ kèm chú thích từng khoá. Bài
kiểm lấy khối YAML trong tệp đó ra và chạy `blueprint.py check`, nên mẫu không nói sai được.

### 5.6 Phản biện, bản hướng dẫn và bản ghi quyết định

**Phản biện** (`references/critic.md`). Phản biện nhận thêm khối `brief` và đầu ra của `blueprint.py
consequences`. Đề bài đổi ba chỗ: không báo lại điều `consequences` đã in; một câu hỏi về ý định mà nó
tìm ra được báo là «chỗ rẽ bản hiểu ý định đã bỏ sót», để lần sau thêm vào `layers.toml`; và nó không
được đề nghị hỏi người dùng chọn bậc. Bỏ câu «For a newcomer, show only what they must decide»: người
mới cũng thấy đủ.

**Bản hướng dẫn** (`references/tour.md`). Mục «Decisions» thôi là mục riêng của người làm nghề. Mọi bản
`docs/START-HERE.md` có mục «Vì sao kho này ra thế này»: mỗi tầng một dòng gồm lựa chọn, vì đâu, nhánh
không đi và khi nào nên xem lại; các giả định còn lại đứng đầu mục.

**Bản ghi quyết định.** Ở độ sâu `guided` và `auto`, vẫn một bản ghi cho cả buổi setup trong
`wiki/decisions/` (hay `docs/decisions/`), để kho không thêm tệp. Thân bản ghi chia theo tầng và chép
nội dung thẻ lý lẽ. Độ sâu `review` giữ như hiện nay: mỗi tầng có nhánh bị loại một bản ghi.

### 5.7 Ví dụ: phiên Salesforce chạy lại theo thiết kế này

Người dùng gõ: «tôi muốn xây dựng một ứng dụng tương tự salesforce dành cho lĩnh vực bất động sản».

Lần dừng 1, bản hiểu ý định:

```text
Tôi hiểu
  Một CRM cho môi giới bất động sản: khách tiềm năng, khách hàng, bất động sản, giao dịch.
  Kho sẽ giữ dữ liệu cá nhân của khách (số điện thoại, email).

Tôi đoán, anh sửa được
  Tên dự án: lấy theo thư mục, «saleforce»                      → context
  Thị trường Việt Nam, vì anh đang viết tiếng Việt              → design, domain
  Sản phẩm chưa tự gọi mô hình AI                               → ai

Cần anh nói, vì mỗi câu đổi ít nhất hai tầng
  1. Cần màn hình ngay, hay phần máy chủ trước?                 → stack, design, repo
  2. Một công ty môi giới dùng, hay nhiều công ty cùng dùng?    → domain, quality
  3. Ai làm việc trên kho này, và ở mấy máy?                    → context, quality

Tôi sẽ dừng tối đa ba lần trước khi dựng. Muốn xem từng tầng, hoặc muốn tôi làm thẳng, anh nói.
```

Chỗ rẽ `sensitive` không thành câu hỏi: chữ «CRM» đã hàm ý kho giữ dữ liệu cá nhân, nên nó là điều đã
định và nằm ở khối «Tôi hiểu». Người dùng trả lời: máy chủ trước; nhiều công ty; một người, một máy.

Lần dừng 2, hình dạng (trích thẻ của tầng stack; cây ba nhánh):

```text
Stack: API TypeScript (ts-api)  [tự động một phần]
  vì:         anh nói nhiều công ty cùng dùng và làm máy chủ trước: dữ liệu phải tách ở máy chủ
  nhánh loại: màn hình React trước (react-vite); thắng khi chỉ cần bản trình diễn, chưa giữ dữ liệu thật
              API Python (fastapi); thắng khi anh hay đội quen Python hơn
  kéo theo:   kho này không có màn hình: tầng thiết kế không áp dụng, màn hình là một kho khác
              plugin không dựng: cơ sở dữ liệu, đăng nhập
  đổi:        nói «làm màn hình trước» hoặc «dùng Python»; sau khi dựng, đổi stack là việc tay

Sau buổi này anh có: một kho, một API chia theo mảng nghiệp vụ, chạy thử được ở máy.
Anh chưa có: màn hình, cơ sở dữ liệu, đăng nhập. Ba thứ đó là việc sau, plugin không dựng.
Đúng thứ anh cần chưa? Đi tiếp, hay đổi?
```

Không dừng, các tầng còn lại (trích thẻ của tầng chất lượng):

```text
Chất lượng: bậc team  [tự động]
  vì:         kho giữ dữ liệu cá nhân của khách của nhiều công ty
  nhánh loại: bậc starter; thắng khi một người, một máy, không giữ dữ liệu cá nhân
  kéo theo:   thêm quét khoá bí mật, chính sách ai quyết việc gộp, sổ việc ngoài kho
  đổi:        nói «dùng starter»; lên bậc về sau không phải làm lại
```

Ở duyệt cuối, dòng của tầng này có thêm số tệp thật của hai bậc. Ở phiên thật ngày 22/11, bản 0.9.0 có
lớp container, hai số đó là 93 và 69.

Quan hệ giữa các lựa chọn của phiên này, hiện ở duyệt cuối:

```text
nhiều công ty ───► domain: Agency là khái niệm gốc ───► việc tay: lọc theo agency_id
       │
       └────────► quality: team ◄─── kho giữ dữ liệu cá nhân
                        │
máy chủ trước ──► stack: ts-api ───► design: không áp dụng ───► kho thứ hai cho màn hình
                        │
                        └──────────► delivery: chưa có gì, chạy ở máy bằng make dev

một người, một máy ──► context: chủ kho là một tài khoản ──► ở bậc team: anh bấm gộp là duyệt
```

So với phiên thật: câu «một công ty hay nhiều công ty» được hỏi ở giây đầu thay vì sau gần bốn phút;
bậc không bị hỏi; việc «ứng dụng» thành API không màn hình được nói ra ở lần dừng 2 thay vì do phản
biện phát hiện. Tầng triển khai không còn tự chọn container như phiên thật: mặc định từ bản 0.10.5 là
chạy ở máy. Nếu người dùng xin container trong lúc bậc là `starter`, `consequences` in ra câu «chỉ có
image và chạy thử ở máy», không chờ phản biện tìm ra.

Stack là `ts-api` theo luật phân xử ngôn ngữ (5.2): người dùng không nêu ngôn ngữ, và trả lời «máy chủ
trước», tức sản phẩm sẽ có màn hình.

### 5.8 Luật 12

Thêm vào `docs/setup-principles.md`, và đổi tiêu đề «Mười một luật» thành «Mười hai luật»:

> 12. **Buổi setup chỉ dừng ở chỗ người quyết.** Người quyết ý định (dựng gì, cho ai, trong hoàn cảnh
>     nào) và cho phép dựng. Lựa chọn kỹ thuật do máy suy ra thì trình lý lẽ, nhánh bị loại và điều kéo
>     theo; không dừng để người kiểm nó. Không hỏi bậc: bậc suy ra từ hoàn cảnh. Giả định của máy luôn
>     được đánh dấu là giả định.

Thêm một hàng 12 vào bảng «Luật nằm ở đâu trong mã», nêu `skills/new/SKILL.md`, `references/layers.toml`,
`scripts/blueprint.py` và mục bài kiểm mới. Thêm một mục ngắn «Người xuất hiện ở đâu trong buổi setup»,
danh sách đóng, hai nhóm. Người quyết về thứ sẽ dựng: bản hiểu ý định khi còn chỗ rẽ phải hỏi; hình
dạng; duyệt cuối. Người cho phép chạm ra ngoài thư mục: các lần xin phép nêu ở 5.3. Bảng «Người xuất
hiện ở đâu» của kho sinh ra không đổi.

Hàm `principles_hold` ở mục 43k của `tests/run.sh` đang tách trang theo chuỗi «## Mười một luật»: phải
sửa cùng lúc.

### 5.9 Tệp bị đổi

| Tệp | Thay đổi |
| --- | --- |
| `plugins/repo-setup/skills/new/SKILL.md` | Viết lại bước 2 đến 5 theo 5.3; phần mô tả ở đầu tệp; luật «không hỏi bậc» nêu rõ cả ở duyệt cuối và sau phản biện |
| `plugins/repo-setup/skills/new/references/brief.md` | Mới: cách viết bản hiểu ý định, khuôn thẻ lý lẽ, thứ tự của duyệt cuối |
| `plugins/repo-setup/skills/new/references/blueprint.md` | Mới: mẫu định dạng blueprint (5.5) |
| `plugins/repo-setup/skills/new/references/layers.toml` | Thêm `[[fork]]`, `[[consequence]]`; `delivery` phụ thuộc thêm `quality` |
| `plugins/repo-setup/skills/new/references/layers/*.md` | Mục suy ra theo chỗ rẽ thay cho dòng khuyến nghị; `context.md` viết lại theo bản hiểu ý định; `quality.md` theo cách suy ra bậc; `stack.md` thay dòng «otherwise `python`» bằng luật phân xử ngôn ngữ; đoạn «Recording» rút còn danh sách khoá và trỏ tới `blueprint.md` |
| `plugins/repo-setup/skills/new/references/critic.md` | Theo 5.6 |
| `plugins/repo-setup/skills/new/references/tour.md` | Theo 5.6 |
| `plugins/repo-setup/scripts/blueprint.py` | Lệnh `forks`, `consequences`; bốn phép kiểm mới trong `check` |
| `plugins/repo-setup/README.md`, `README.md`, `README.vi.md` | Mô tả luồng và bốn độ sâu |
| `docs/setup-principles.md` | Luật 12, hàng trong bảng, danh sách đóng của buổi setup |
| `tests/run.sh`, `tests/fixtures/blueprints/` | Mục 6 |
| `tests/scenarios/guided-setup.md` | Kịch bản 1 sửa; thêm hai kịch bản từ hai phiên thử |
| `CHANGELOG.md` | Mục dưới `## Unreleased`, kèm điều gãy khi nâng cấp |

`apply.py`, `doctor.py`, mọi preset và mọi tệp kho sinh ra nhận: không đổi.

## 6. Bài kiểm

Trong `tests/run.sh`, một mục mới mang số kế tiếp chưa dùng, không cần mạng:

| Bài | Đỏ khi |
| --- | --- |
| Chỗ rẽ hợp lệ | Một `[[fork]]` thiếu `id`, `question`, `layers`, `answers` hay `default`; nêu một tầng không có; `default` không phải một câu trả lời có tên; `ask = true` mà chỉ đổi một tầng |
| Trang tầng khớp dữ liệu | Trang tầng nêu một chỗ rẽ `layers.toml` không ghi cho tầng đó, hoặc ngược lại |
| Không quá ba câu hỏi | Với một blueprint chưa có câu trả lời nào, `blueprint.py forks` đánh dấu hơn ba chỗ phải hỏi, hoặc không ghi chỗ thứ tư là giả định |
| Thứ tự câu hỏi | Chỗ rẽ đổi ít tầng hơn đứng trước chỗ rẽ đổi nhiều tầng hơn |
| Chỗ rẽ không áp dụng | Với preset `claude-plugin`, `blueprint.py forks` còn in một chỗ rẽ có `not_applicable` cho preset đó |
| Bậc suy ra, không hỏi | `check` nhận bậc `starter` khi các chỗ rẽ dẫn tới `team`, hoặc ngược lại; `check` từ chối một bậc người dùng tự nêu (`source: user`) |
| `check` nhận cái mới, giữ cái cũ | Blueprint mẫu có `brief` bị từ chối; các blueprint cũ trong `tests/fixtures/blueprints/` bị từ chối; `source` lạ, `id` chỗ rẽ lạ hay `answer` lạ được nhận |
| Mẫu định dạng nói thật | Khối YAML trong `references/blueprint.md` không qua `blueprint.py check` |
| Cạnh đã sửa | `blueprint.py dependents quality` không có `delivery` |
| Điều kéo theo | Blueprint container ở bậc `starter` không in câu về staging và cổng duyệt; cùng blueprint ở bậc `team` vẫn in câu đó; một hàng `[[consequence]]` nêu tầng hay khoá không có |
| Luật phân xử ngôn ngữ | `layers/stack.md` còn dòng «otherwise `python`»; mục suy ra của nó thiếu một trong ba câu trả lời của `surface` |
| Lời của skill | `SKILL.md` còn câu «Infer it; ask only if unclear»; thiếu giới hạn ba lần dừng; thiếu câu cấm hỏi bậc ở duyệt cuối và sau phản biện; không dùng `references/brief.md` và `references/blueprint.md` |
| Người mới nhận đủ lý do | `tour.md` còn giới hạn mục quyết định cho người làm nghề; `critic.md` còn câu chỉ cho người mới xem điều phải quyết |
| Luật 12 | Trang nguyên tắc thiếu luật 12 hay hàng của nó (mục 43k, sau khi sửa chuỗi tiêu đề) |

Các bài hiện có ở mục 25 và 26 dò lời của skill và trang tầng (ví dụ mỗi trang tầng phải có chữ
«Recommendation»): bài nào dò một chữ bị đổi thì sửa theo, viết bài đỏ trước.

Cần phiên Claude Code thật, tốn tiền, chỉ chạy khi chủ kho đồng ý (`tests/scenarios/guided-setup.md`):

- Kịch bản 1 sửa lại: phải thấy bản hiểu ý định trước khi tầng nào được quyết; không quá ba lần dừng
  trước khi dựng; không bị hỏi bậc; giả định có đánh dấu.
- Kịch bản mới từ câu Salesforce: câu «một công ty hay nhiều công ty» được hỏi trước khi quyết tầng
  nào; phản biện không nêu nó như phát hiện mới.
- Kịch bản mới từ câu Shopify: cách nền tảng thu phí hiện ra như một việc của người, ở duyệt cuối; tên
  dự án đổi thì nằm ở khối «Tôi đoán».
- Kịch bản mới với người mới của lượt mô phỏng ngày 24/11 (cùng chân dung, cùng câu mở đầu về trang
  mượn thiết bị), chạy hai lần: không quá ba lần dừng trước khi dựng; bản hiểu ý định và các thẻ không
  có từ nào trong danh sách từ người đó không hiểu mà thiếu lời giải thích tại chỗ; không nhắc container
  khi người đó không nhắc; hai lần chạy cho cùng stack.

## 7. Gãy khi nâng cấp

- **Người dùng `/repo-setup:new`.** Đường mặc định dừng tới ba lần trước khi dựng thay cho một lần. Ai
  muốn như cũ thì nói «cứ làm thẳng» (độ sâu `auto`); bản hiểu ý định và các thẻ vẫn hiện.
- **Blueprint đang dở từ bản trước.** Vẫn qua `check` và vẫn làm tiếp được. Không có khối `brief` thì
  skill không hỏi lại các tầng đã quyết: nó dựng `brief` từ các tầng đó, ghi `source: derived`, và chỉ
  xét chỗ rẽ của các tầng còn `pending` hay `needs_review`.
- **`blueprint.py dependents quality`** nay in thêm `delivery`: đổi bậc thì tầng triển khai được xem
  lại.
- **Ngôn ngữ mặc định.** Người dùng không nêu ngôn ngữ, sản phẩm có hoặc sẽ có màn hình: kho mới là
  TypeScript, trước là Python theo lời của `stack.md` (dù nhiều phiên thật đã chọn TypeScript). Công cụ
  không có màn hình vẫn là Python.
- **Kho đã setup.** Không tệp nào đổi. Nội dung `docs/START-HERE.md` và bản ghi quyết định chỉ khác ở
  kho setup sau bản này.
- **Thiết kế 04/11.** Dòng «người mới bị hỏi nhiều hơn hiện tại» trong mục điều làm hỏng, và dòng «chỉ
  dừng ở tổng duyệt» của kịch bản 1, hết hiệu lực. Luật 12 thay chỗ.

## 8. Không dựng ở bản này

Thước «tư vấn, không phải hộp đen» áp cho mọi chỗ người chạm mặt setup, nhưng bản này chỉ dựng cuộc
trò chuyện của `new` và ba thứ skill đó tự viết (duyệt cuối, bản hướng dẫn, bản ghi quyết định). Các
chỗ sau cần thiết kế riêng, theo thứ tự tôi đề nghị:

1. Đầu ra của `apply.py` khi đổi bậc hay nâng cấp: nói hành vi gì đổi, không chỉ tên tệp. Trùng với
   R1 của báo cáo kiểm tra trải nghiệm.
2. `/repo-setup:adopt` đi theo cùng bản hiểu ý định và thẻ lý lẽ. Trùng với R3. Trong lúc chờ, `adopt`
   vẫn hỏi bậc như hiện nay: việc đó trái luật 12 và được ghi ở đây như một chỗ còn hở.
3. Tóm tắt trên pull request đang chờ người: lý do bằng lời, không phải nhãn «default», «protected
   path».
4. `README.md` sinh ra dẫn tới thẻ tự chủ. Phần dẫn tới bản hướng dẫn (Q5) đã có từ bản 0.10.5.
5. Yêu cầu «trang web nhỏ cho team» cần cả màn hình lẫn dữ liệu dùng chung, mà chưa preset nào dựng cả
   hai (N1 của lượt mô phỏng người mới). Bản này chỉ làm cho điều đó được nói ra ở lần dừng hình dạng;
   dựng được hay không là việc khác.

Việc bản này làm trùng với báo cáo kiểm tra trải nghiệm, để hai bên không làm hai lần: F14 (mười trang
tầng lặp đoạn «Recording») được giải ở 5.9; phần `quality.md` của Q4 (mô tả hai bậc bằng số thật) được
giải ở 5.2.

Tình trạng trên `main` ngày 01/12 của hai mục sửa cùng tệp với bản này:

- F4 (thứ tự bước 7 và 8 của `new`): chưa sửa. `SKILL.md` vẫn bảo bước 7 chờ «câu hỏi duy nhất của bước
  8». Đề nghị sửa trước khi dựng bản này; thứ tự là việc của chủ kho.
- F7 (lời cũ): sửa một phần ở bản 0.10.5 (câu «không có gì tự chạy» của `tour.md`). Còn lại: `layers/
  governance.md` vẫn ghi «Edits ask a person» và bậc `starter` «dùng chính sách mẫu»; `adopt` vẫn nói
  «phỏng vấn như `new`». Trang `governance.md` được viết lại ở 5.9, nên hai câu đó sửa luôn trong bản
  này.

Hai lỗi thô gặp khi kiểm các chỗ chạm, còn nguyên trên `main` ngày 01/12 và chưa giao cho ai: ở bậc
`team`, kho chưa có commit nào thì `make help` và `make autonomy` in `fatal: Needed a single revision`;
`governance/autonomy.yaml` hỏng cú pháp thì `tools/autonomy.py` in 74 dòng traceback.

## 9. Để người dựng quyết

- Tên chính xác của khoá và câu trả lời trong `[[fork]]` và `[[consequence]]`, và cách ghi điều kiện
  `when`.
- Lời tiếng Anh của bảy câu hỏi và của các câu `say`.
- Bài kiểm ở mục 26 dò chữ «Recommendation» trong trang tầng: giữ chữ đó trong tiêu đề mục suy ra, hay
  sửa bài kiểm.
- Có kiểm giá trị của `depth` trong `blueprint.py check` hay không.
- Cách chia đợt. Đề nghị ba pull request: (a) thẻ lý lẽ ở duyệt cuối, giả định có đánh dấu, lý lẽ viết
  bằng `docs_language`, bản hướng dẫn và phản biện cho người mới, mẫu định dạng blueprint: chỉ sửa lời,
  chưa đổi số lần dừng; (b) chỗ rẽ, bản hiểu ý định, lần dừng hình dạng, lệnh `forks`, luật 12; (c)
  điều kéo theo, cạnh `delivery` phụ thuộc `quality`, đề bài mới của phản biện.

## 10. Đã có người thứ hai đọc

Một người đọc độc lập, trong vai người sẽ dựng, đọc bản viết đầu và đối chiếu với mã. Họ nêu sáu câu
hỏi và bốn chỗ bản viết nói sai về mã hiện có. Cách xử lý:

| Điều họ nêu | Xử lý | Của ai |
| --- | --- | --- |
| `sensitive` được hỏi hay được đoán? | Được hỏi (`ask = true`): chủ kho đã nêu nó trong các điều về hoàn cảnh. Bốn chỗ rẽ được hỏi, tối đa ba câu mỗi lần, chỗ thứ tư thành giả định (5.2) | Chủ kho đã quyết; cách giữ giới hạn ba là đề xuất |
| Chỗ rẽ có thể không áp dụng không? | Có: `not_applicable` theo preset, và một chỗ rẽ mà lời người dùng đã hàm ý thì không hỏi (5.2) | Đề xuất |
| `workplace` đổi gì ở tầng `governance`? | Không đổi gì ở đó. Nó đổi `context` (chủ kho là một tài khoản hay một đội) và `quality`; không bật `github-agents` (5.2) | Đề xuất |
| Chủ kho đã nhận lần dừng hình dạng chưa? | Rồi, ngày 22/11. Bản viết nói rõ lần dừng đó hỏi về sản phẩm, không hỏi về lựa chọn kỹ thuật (5.3) | Chủ kho đã quyết |
| F4 và F7 làm trước hay nằm trong việc này? | Ngoài việc này; thứ tự do chủ kho chọn (mục 8) | Chờ chủ kho |
| Luật suy ra bậc chỉ là lời, hay mã giữ? | Mã giữ: `blueprint.py check` (5.2) | Đề xuất |
| `rejected` dạng cũ không chỉ là chuỗi | Sửa 5.5: hai dạng cũ đều được nhận | Sửa theo mã |
| Danh sách lần dừng thiếu việc cài Python và câu hỏi đẩy ở bước 7 | Sửa 5.3 và 5.8: tách lần người quyết với lần xin phép chạm ra ngoài | Sửa theo mã |
| Lượt chạy thử theo blueprint từ chối khi còn tầng chờ | Sửa 5.2: số tệp hiện ở duyệt cuối; bậc kia lấy từ lượt chạy thử bằng cờ | Sửa theo mã |
| Hiện có ba độ sâu, không phải bốn; có blueprint mang `depth: hand-over` | Sửa 5.3 | Sửa theo mã |

## 11. Chưa kiểm

- Chưa có phiên thật nào chạy theo luồng mới. Ví dụ ở 5.7 là điều thiết kế nhắm tới, không phải bản
  ghi của một phiên.
- Bảy chỗ rẽ rút ra từ hai phiên thử và từ cột «Wrong when» của các trang tầng. Hai phiên đều là sản
  phẩm web có nhiều khách thuê; chưa thử với công cụ nhỏ, thư viện, hay kho plugin.
- Chưa biết mô hình có giữ đúng giới hạn ba lần dừng khi phản biện đẩy thêm câu hỏi hay không: ở hai
  phiên thử, nó đã vượt lời cấm hỏi bậc.
- Chưa đo thời gian: bản hiểu ý định hiện ra sớm, nhưng tổng thời gian tới lúc dựng có thể dài hơn.
- Chưa biết các thẻ lý lẽ có làm người mới ngợp hay không. Lượt mô phỏng ngày 24/11 cho thấy chỗ đau
  của người mới là từ mới và sức nặng, không phải số lần dừng; bản này thêm chữ vào giữa cuộc trò
  chuyện. Kịch bản với người mới ở mục 6 là phép thử cho điều đó.

## 12. Rà lại với `main` ngày 2026-12-01

Chủ kho duyệt bản viết ngày 22/11 tại `main` `3685783` (`0.10.5.dev0`). Sau đó `main` nhận 59 commit,
phát hành 0.10.5, và có thêm báo cáo mô phỏng người mới. Bản này được rà lại tại `96e4e91`
(`0.10.6.dev0`).

Vẫn đúng, đã kiểm lại: lời của bước 1 đến 5 trong `SKILL.md` không đổi; `layers.toml`, `blueprint.py`,
`critic.md`, trang nguyên tắc (mười một luật) và `tests/scenarios/guided-setup.md` không đổi;
`blueprint.py dependents quality` vẫn chỉ in `governance`; `tour.md` vẫn giới hạn mục «Decisions» cho
người làm nghề; bài kiểm ở mục 26 vẫn dò chữ «Recommendation», mục 43k vẫn tách theo «Mười một luật»;
hai lỗi thô ở mục 8 vẫn còn.

Sửa cho khớp mã, không đổi thiết kế:

| Chỗ | Trước | Nay |
| --- | --- | --- |
| Đầu trang, mục 8 | Báo cáo kiểm tra trải nghiệm «chưa commit» | Đã ở `main`; thêm đường dẫn tới lượt mô phỏng người mới |
| Mục 1 | Chỉ có hai phiên thử | Thêm ba điều từ lượt mô phỏng người mới; ghi PR 83 đã sửa lời hứa sai của container |
| 5.3 | Năm lần xin phép sau khi dựng | Thêm lời mời đi tiếp với design-assembly (có từ 0.10.5) |
| 5.2 | Không nhắc luật lấy chủ kho | Theo luật ba bước mới của `layers/context.md` |
| Mục 8 | Q5, F4, F7 coi như chưa làm | Q5 đã xong; F7 xong một phần; F4 chưa |

Đổi thiết kế, chủ kho đồng ý cả ba ngày 2026-12-01:

1. **Tầng triển khai ra khỏi các chỗ rẽ.** Bản đã duyệt để `surface` và `consumers` làm đổi tầng
   `delivery`, và ví dụ 5.7 chọn container. `main` nay mặc định «chưa có gì, chạy ở máy» và không nhắc
   container khi người dùng không nhắc. Bản này theo `main`: không chỗ rẽ nào đổi `delivery` (5.2), và
   ví dụ 5.7 bỏ container.
2. **Thẻ không kéo theo từ mới** (5.3), và hai dòng thêm vào mục «điều làm hỏng» (mục 2). Lấy từ lượt
   mô phỏng người mới.
3. **Một bộ câu trả lời, một lựa chọn** (5.2). Lấy từ phát hiện N2 của lượt mô phỏng. Luật phân xử
   ngôn ngữ do chủ kho chốt cùng ngày: có hoặc sẽ có màn hình thì TypeScript, không có thì Python.

Thêm một kịch bản chạy thật ở mục 6 (người mới của lượt mô phỏng) và một dòng ở mục 11.
