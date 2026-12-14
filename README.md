# SOLRA

Thư viện cá nhân để theo dõi tủ manga và sách. Mở app là bước vào sảnh thư viện, có các phòng riêng: Truyện tranh, Tiểu thuyết, Khoa học, Lịch sử, Thiếu nhi, Văn học Việt.

## Tính năng

- Sảnh chính với các cửa dẫn vào từng phòng. Có thể đổi tên, thêm, xoá và sắp xếp phòng.
- **Trang trí sảnh**: 8 mẫu có sẵn (Cổ điển, Tết, Giáng sinh, Tối giản, Pastel, Đêm sao, Vườn xanh, Biển xanh), màu nền và 10 hoạ tiết giấy dán tường, biển hiệu (chữ và 7 kiểu), kiểu cửa, màu cánh và khung cửa (chung hoặc riêng từng cửa), đồ trang trí trên cửa và trong sảnh.
- **Tải hình của bạn lên sảnh**: ảnh nền (phủ kín hoặc lặp thành hoạ tiết, chỉnh độ nhạt), logo biển hiệu, hình gắn trên cửa, và các hình trang trí tự thiết kế kéo thả tự do (chỉnh cỡ, xoay, lật).
- **Kiểu cửa tự chỉnh**: độ cong đỉnh, chiều cao, độ dày khung, độ mở cánh; tải ảnh cánh cửa tự thiết kế, ẩn tay nắm.
- Mỗi phòng có giao diện riêng: hình nền, đồ trang trí trên kệ, màu gỗ (10 giao diện).
- Ba kiểu xem: lưới bìa, danh sách, gáy sách trên kệ.
- Theo dõi từng tập: đã có, đã đọc, còn thiếu. Có đánh giá sao, thể loại, giá bìa và ghi chú.
- Ghi giá mua thực tế và ngày mua cho từng tập (khi có mã giảm giá), có nút giảm nhanh -10% đến -50%.
- Trang **Chi tiêu mua sách**: tổng tiền theo tháng, biểu đồ 12 tháng, số tiền tiết kiệm, ngân sách tháng, chi tiêu theo phòng.
- **Một phông chữ chung cho toàn app** (mặc định Be Vietnam Pro), đổi một lần ở ☰ → Phông chữ toàn app là mọi chỗ đổi theo. Có thể **tải phông của riêng bạn** (.ttf, .otf, .woff, .woff2, tối đa 8 MB); phông tải lên dùng được cho toàn app và cho từng bộ sách, và có trong file sao lưu.
- Ảnh bìa thật, hoặc bìa tự tạo với 20 màu, 8 hoạ tiết và 14 phông chữ tiếng Việt (mặc định một phông cho cả tên, tác giả, NXB; có thể tách riêng).
- **Lịch phát hành**: lịch tháng các tập sắp ra (nhập tay hoặc từ file Excel theo lịch NXB công bố), đánh dấu bộ đang theo dõi, bấm "Đã mua" để đưa tập lên kệ. **Nhắc lịch**: banner trong app, thông báo Android kể cả khi tắt app, trên web có thông báo trình duyệt, file .ics và nút Google Lịch.
- **Nhập hàng loạt từ Excel** theo file mẫu [`templates/SOLRA_mau_nhap_sach.xlsx`](templates/SOLRA_mau_nhap_sach.xlsx): xem trước, báo lỗi từng dòng, gộp hoặc thay khi trùng tên.
- Tập mua từ trước khi dùng app có thể đánh dấu **"Không nhớ ngày mua"**: vẫn tính vào tổng chi, không tính vào tháng nào.
- Xuất Excel (trang Manga, Sách, Tổng hợp, Lịch sử mua). Sao lưu và khôi phục bằng file JSON.

## Dùng ngay trên web (không cần tài khoản)

**https://solra31.github.io/solra/** (GitHub Pages, phục vụ từ thư mục `docs/`)

Dữ liệu lưu trong trình duyệt của từng máy (IndexedDB), chạy được khi không có mạng, và cài được lên màn hình chính như một app. Nhớ sao lưu định kỳ: xoá dữ liệu trình duyệt sẽ xoá luôn thư viện.

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| `web/solra.html` | Mã nguồn giao diện SOLRA (bản gốc, cũng là bản chạy trên claude.ai) |
| `docs/` | Bản web độc lập cho GitHub Pages (tạo bằng `scripts/build-site.sh`) |
| `scripts/build-site.sh` | Tạo `docs/` và `android/assets/` từ `web/solra.html` |
| `android/` | App Android dạng WebView, chạy offline |
| `android/assets/index.html` | Bản giao diện đóng gói trong app |
| `android/src/` | `MainActivity.java`: WebView, chọn ảnh, lưu file vào Tải xuống/SOLRA, nút Back |
| `android/build.sh` | Script build `SOLRA.apk` không cần Gradle |

## Build APK

Cần JDK 11 trở lên và Android SDK có `platforms;android-34` và `build-tools;34.0.0`.

```bash
export ANDROID_HOME=/đường/dẫn/tới/android-sdk
export R8_JAR=/đường/dẫn/tới/r8-8.5.35.jar   # cần khi dùng JDK 21: d8 của build-tools 34 bị lỗi với lớp lồng
cd android && ./build.sh
```

File `r8-8.5.35.jar` tải từ Google Maven: `https://dl.google.com/android/maven2/com/android/tools/r8/8.5.35/r8-8.5.35.jar`.

Script sẽ tạo `android/SOLRA.apk`. Lần đầu chạy, nó tạo file ký `solra.keystore`. Hãy giữ file này (không đưa lên Git) để các bản cập nhật sau cài đè được lên bản cũ.

## Dữ liệu

App Android lưu dữ liệu ngay trên điện thoại bằng IndexedDB (sức chứa theo dung lượng trống của máy, thường hàng GB). Từ bản 1.4, dữ liệu cũ trong localStorage tự chuyển sang khi mở app. Bản web trên claude.ai lưu theo tài khoản claude.ai, ảnh lưu trong kho file của artifact.

Muốn chuyển dữ liệu giữa hai bản, dùng **☰ → Sao lưu ra file** rồi **Khôi phục từ file**. File sao lưu (bản 2) chứa cả ảnh bìa, ảnh nền phòng và hình trang trí sảnh. Xem dung lượng đã dùng ở **☰ → Dung lượng đã dùng**.
