# Báo thức iOS native

Ứng dụng SwiftUI native, triển khai iOS 16.0 trở lên. Quy trình build dùng XcodeGen và GitHub Actions trên macOS, tạo artifact `BaoThuc-unsigned.ipa`.

## Giới hạn

Ứng dụng dùng `UNUserNotificationCenter`, tương thích iOS 16+. Thông báo có thể đánh thức màn hình và phát âm thanh đã đóng gói dưới 30 giây; chế độ im lặng của iPhone có thể chặn âm thanh. File âm thanh người dùng chọn được nhập để xem trước/lưu trong app, nhưng iOS không cho biến file đó thành âm thanh notification nền tùy ý sau khi cài app.

## Nhãn dữ liệu

- iOS cụ thể của thiết bị: [Chờ bổ sung]
- Kiểm thử trên iPhone thật: [Chờ bổ sung]
