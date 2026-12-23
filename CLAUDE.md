# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Dự án

SkyBus (`skysoft_bus`): ứng dụng Flutter dành cho hành khách của hệ thống giám sát xe buýt Skysoft (Android + iOS). Hành khách xem xe buýt gần mình trên bản đồ, tra cứu tuyến, mua vé (thanh toán bằng QR chuyển khoản), xem vé đã mua và đọc thẻ xe buýt qua NFC. Giao diện bằng tiếng Việt.

## Lệnh thường dùng

```bash
flutter pub get                  # cài dependency
flutter run                      # chạy trên thiết bị/emulator đang kết nối
flutter analyze                  # kiểm tra lint (flutter_lints, xem analysis_options.yaml)
flutter test                     # chạy test (hiện chưa có thư mục test/)
flutter test test/foo_test.dart  # chạy một file test
flutter build apk --release      # build Android release; ký app bằng android/key.properties nếu có
flutter build ipa                # build iOS release
```

`analysis_options.yaml` tắt `constant_identifier_names` và `non_constant_identifier_names`, nên các hằng viết HOA_GẠCH_DƯỚI (`F_ACCOUNT_ID`, `HOME_TAB`, ...) là có chủ ý.

## Kiến trúc

App không dùng thư viện quản lý state hay DI. Các tầng gồm:

- **`lib/utils/global.dart`**: các biến global có thể thay đổi, dùng chung toàn app. Gồm `baseUrl` (địa chỉ backend; đổi giữa `dev.skysoft.vn` và `tracking.skysoft.vn` tại đây), `skymapUrl`, các đối tượng phiên `loginRequest`, `signUpRequest`, `loginResponse`, màu theme, `routeObserver`, hàm `showToast()` và `saveData`/`readData` (bọc `FlutterSecureStorage`). Các màn hình đọc/ghi trực tiếp vào những biến này.
- **`lib/utils/http_service.dart`**: một instance `httpService` duy nhất. Giữ phiên bằng cookie: lưu `set-cookie` và gửi lại ở mọi request. Coi HTTP 200 **và cả 400** là phản hồi JSON hợp lệ; các mã khác thì ném `Exception` kèm thông báo tiếng Việt.
- **`lib/service/`**: lớp bọc API mỏng. `AdminService` lo đăng nhập, đăng ký, kích hoạt hành khách. `BusService` lo tuyến xe, xe gần đây, vé và thẻ. `MapService` tra địa chỉ từ tọa độ qua `skymapUrl`. Hầu hết đều là `POST $baseUrl/rest/...`. **Quy ước:** mỗi hàm bắt exception và trả về `XxxResponse("FAIL", e.toString())` thay vì ném lỗi, nên nơi gọi kiểm tra `response.errorMessage.isEmpty` để biết thành công.
- **`lib/models/`**: `fromJson`/`toJson` viết tay, không dùng code generation. Mọi `*Response` đều kế thừa `ActionResult` (`errorCode`, `errorMessage`). Tên khóa JSON luôn lấy từ các hằng trong `lib/utils/fields.dart` (`F_*`). Giá trị có thể null thì bọc bằng `nvl()` trong `string_utils.dart`.
- **`lib/utils/fields.dart` / `constants.dart`**: tên trường API, id tab, khóa lưu trữ, `PRIVATE_BUS_KEY`, cùng các mã quyền/module dùng chung với nền tảng giám sát Skysoft. Nhiều hằng trong đó app này không dùng tới.

### Luồng chạy app

1. `main.dart` khởi tạo Firebase, bọc app trong `ToastificationWrapper` rồi mở `SplashScreen`.
2. `SplashScreen` thu thập thông tin thiết bị và phiên bản app vào `loginRequest` và `signUpRequest`, rồi kiểm tra mạng. Nếu mất mạng thì chờ đến khi có kết nối lại.
3. Nếu secure storage có `F_ACCOUNT_ID`, splash tự đăng nhập lại: gửi `authenKey = md5("$accountID-$time-$deviceID-$secureKey-$PRIVATE_BUS_KEY")` tới `AdminService.login`, thành công thì lưu kết quả vào biến global `loginResponse`. Đăng nhập thất bại không chặn app: người dùng tiếp tục ở chế độ khách.
4. `MainScreen` gồm một `PageView` và thanh điều hướng dưới, dựng từ `getPages()` (`lib/utils/page_router.dart`). Các tab là Trang chủ (bản đồ), Vé (chỉ hiện khi `loginResponse.fullName` khác rỗng, tức là đã đăng nhập) và Tài khoản. Trạng thái "đã đăng nhập" được xét qua `loginResponse`, không qua Firebase.
5. Đăng nhập bằng OTP số điện thoại của Firebase (`login_screen.dart` → `confirm_phone_login.dart`). Sau đó backend kích hoạt hành khách, và app lưu `F_ACCOUNT_ID`, `F_SECURE_KEY` vào secure storage.

### Bản đồ

- `home_screen.dart` dùng `google_maps_flutter`. Bản đồ nền riêng của Skysoft được phục vụ qua `SkyMapTileProvider` (`$skymapUrl/web_tile.jsp`) dưới dạng tile overlay. Loại bản đồ và tùy chọn hiển thị giao thông được lưu bằng `saveData`.
- `image_utils.dart` tự vẽ marker xe buýt (`BitmapDescriptor`) trên canvas. `map_helper.dart` bọc phần xin quyền và lấy vị trí của `geolocator`.
- Key Google Maps đặt trong `AndroidManifest.xml` và `ios/Runner/AppDelegate.swift`. Cấu hình Firebase nằm ở `android/app/google-services.json` / `ios/Runner/GoogleService-Info.plist`.

### Khác

- Đọc thẻ NFC (`flutter_nfc_kit`) nằm ở `screens/profile/card_screen.dart`. Phía Android, `MainActivity.kt` xử lý intent NFC.
- Ảnh QR của vé được chụp bằng `screenshot` và lưu vào thư viện ảnh qua `downloadQrCode()` trong `global.dart`.
- Các màn hình import `package:material_ui/material_ui.dart` (một package trên pub.dev re-export Material) ở chỗ thường thấy `package:flutter/material.dart`. Khi sửa file nào thì theo kiểu import sẵn có của file đó.

## graphify

Dự án có knowledge graph tại graphify-out/, chứa các node trung tâm (god node), cấu trúc cộng đồng và quan hệ giữa các file.

Quy tắc:
- Khi có graphify-out/graph.json, hãy dùng graph trước lần grep, tìm kiếm hay đọc file nguồn đầu tiên cho một câu hỏi về code, và đưa quy tắc này vào mọi prompt subagent có khám phá code. Để tra cứu cấu trúc chính xác, chạy lệnh gọn trả về `file:line`: `graphify def NAME`, `graphify callers NAME` / `graphify callees NAME` (thêm `--depth 3` để xem cả nơi gọi của nơi gọi), `graphify chain FROM TO`, `graphify importers FILE`, `graphify tests NAME` hoặc `graphify outline FILE`. `callers` đã tự đối chiếu với rg, nên không cần grep lại để xác nhận. Dùng `graphify query "<câu hỏi>"` cho câu hỏi rộng về một tính năng trải qua nhiều file. Chỉ đọc file gốc ở những dòng mà các lệnh này chỉ tới. Dùng `graphify path "<A>" "<B>"` để xem quan hệ và `graphify explain "<khái niệm>"` cho một khái niệm cụ thể. Khi câu trả lời nằm dưới một tiêu đề Markdown, `graphify section "<tiêu đề>"` in ra nội dung mục đó, không cần mở file .md.
- Nếu có graphify-out/wiki/index.md, dùng nó để định hướng tổng quát thay vì duyệt mã nguồn.
- Chỉ đọc graphify-out/GRAPH_REPORT.md khi cần xem kiến trúc tổng thể, hoặc khi query/path/explain không đủ ngữ cảnh.
- Sau khi sửa code, chạy `graphify update .` để cập nhật graph (chỉ phân tích AST, không tốn phí API).
- graphify-out/graph.json khi đã commit sẽ bị ghi lại toàn bộ sau mỗi lần build, nên diff lớn của file này trong pull request là bình thường. Đừng coi đó là thay đổi thừa, cũng đừng đề xuất bỏ bước build lại graph hay các hook của nó.
