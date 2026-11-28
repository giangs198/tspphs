# Đóng Hàng Việt — V0.2 (bản thử nghiệm)

Bản Việt hóa không chính thức, dựa trên [PackingProof Mobile](https://github.com/PackingProof/PackingProof-Mobile), source 0.5.31+11061, commit `6685f0f2478d2c806fb4cbcca16d64e3cf1aed73` do người dùng cung cấp. Giấy phép mã nguồn AGPL-3.0; xem `LICENSE` và `BRAND_POLICY.md`. Không phải bản phát hành của dự án gốc.

## Phạm vi

- Tiếng Việt mặc định trong Flutter, locale `vi-VN`, định dạng ngày/tháng/năm của các nhãn lịch sử được điều chỉnh.
- Dịch 767 vị trí chuỗi Dart trong 67 tệp từ bản gốc; giữ `const`, mã lệnh, khóa lưu trữ, cấu trúc API, namespace và định dạng tên tệp tương thích.
- Bổ sung lớp dịch các thông báo lỗi native đã biết ở một số điểm hiển thị, không thay đổi lỗi gốc dùng cho phân loại. Một số lỗi Kotlin/Swift, thông báo Desktop, plugin hệ thống và nhật ký vẫn có thể chứa tiếng Trung/Anh.
- 20 tệp âm báo tiếng Việt tạo bằng eSpeak ngoại tuyến; giọng tổng hợp đơn giản, không phải giọng neural. TTS động dùng giọng hệ thống vi-VN, cần có gói giọng Việt trên thiết bị. Có thể tái tạo các tệp bằng `dart run tool/generate_speech_assets.dart` nếu đã cài eSpeak và FFmpeg. Nếu cần, đặt `ESPEAK_EXE`/`FFMPEG_EXE` là đường dẫn tệp thực thi.
- Tên và icon riêng; Android applicationId `app.donghangviet.mobile`, iOS bundle ID chính `app.donghangviet.mobile`. Bản Android gốc và bản Việt hóa có dữ liệu ứng dụng riêng. Không tự chuyển lịch sử cũ; hãy sao lưu trước.
- V0.2 chỉ có giao diện tiếng Việt mặc định. Chưa có bộ chuyển ngôn ngữ Anh/Trung theo thời gian chạy. Chưa sửa nhận diện vận đơn Việt Nam hoặc chương trình Desktop.
- Các công cụ và tài liệu gốc (bao gồm workflow phát hành gốc, đã chuyển vào `docs/upstream-workflows/`) được giữ làm tham khảo; không dùng workflow/script phát hành chính thức của upstream để phát hành fork. Không cài APK chính thức để cập nhật bản Việt hóa.

## Build Android trên Windows

Cài Flutter SDK **3.44.1** (theo CI upstream), JDK 17, Android Studio/SDK, chấp nhận giấy phép Android (`flutter doctor --android-licenses`) và chạy `flutter doctor -v`. Không cần eSpeak/FFmpeg để build vì MP3 đã được đóng gói.

Mở CMD trong thư mục chứa `pubspec.yaml` và chạy:

```bat
flutter pub get
flutter analyze lib --no-fatal-infos --no-fatal-warnings
flutter test test/vi_text_test.dart test/app_build_config_test.dart test/speech_asset_manifest_test.dart
flutter build apk --debug --target-platform android-arm64
```

Hoặc chạy `BUILD_VI_WINDOWS.bat`. Nếu thành công, APK ở `build/app/outputs/flutter-apk/app-debug.apk`. APK debug chỉ để kiểm thử nội bộ; cần ký riêng bản release trước khi dùng chính thức. Source upstream chỉ đóng gói ARM64.

## Build bằng GitHub Actions (không cần Flutter trên máy)

1. Tạo repository GitHub riêng; đẩy **toàn bộ nội dung thư mục source**, kể cả `.github` và các thư mục `plugins` (không upload nguyên ZIP). Có thể để private cho thử nghiệm cá nhân. Không ghi đè repository chính thức.
2. Vào Actions → **Build Vietnamese Android APK** → Run workflow.
3. Khi job thành công, tải artifact `DongHangViet-V0.2-test-APK`, giải nén để lấy APK debug.
4. Cài trên điện thoại Android ARM64, cấp quyền camera/micrô theo nhu cầu. Không gỡ bản gốc và không xóa dữ liệu cũ.

## Kiểm thử trước khi dùng thực tế

- Mở app lần đầu, cấp quyền, kiểm tra cài đặt và chữ Việt không bị cắt trên màn hình nhỏ.
- Quét mã vận đơn thật, quay/dừng, quét đơn tiếp theo, quét lại cùng mã, cảnh báo mã trùng.
- Xem lại MP4, kiểm tra watermark, âm thanh và tìm kiếm; thử mất dung lượng, khóa màn hình và camera bị chiếm.
- Kết nối Desktop qua LAN, kiểm tra tải video, xác minh sao lưu và giữ/xóa theo chính sách. Không thử xóa bằng video bằng chứng thật chưa sao lưu.
- Kiểm tra tiếng Việt trên từng màn hình, giọng đọc, lỗi khi thiếu quyền. Chụp ảnh màn hình nếu còn chuỗi Trung.

## Trạng thái kiểm tra

Đã kiểm tra tĩnh chuỗi Dart, giữ các định dạng lưu trữ/regex nhận dạng theo source gốc, kiểm tra cấu trúc XML/plist và manifest/hash âm thanh. **Chưa chạy Flutter analyze/test/build APK hoặc kiểm thử thiết bị** do môi trường chỉnh sửa không có Flutter/Android SDK. Bộ test UI/golden gốc còn các kỳ vọng tiếng Trung chưa chuyển hết; không coi việc chưa chạy test là đã đạt. Workflow mới chạy kiểm tra tĩnh và các test smoke đã lựa chọn, không thay cho bộ test hồi quy đầy đủ.

Khi phân phối bản sửa đổi, ghi rõ nguồn, cung cấp mã nguồn tương ứng và các thông báo giấy phép theo AGPL-3.0; không dùng thương hiệu/icon chính thức để gây nhầm lẫn.
