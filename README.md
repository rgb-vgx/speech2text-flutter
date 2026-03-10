# Speech to Text Real-Time

Ứng dụng Flutter nhận diện giọng nói thành văn bản theo thời gian thực, hỗ trợ tiếng Việt sử dụng API nhận diện giọng nói gốc của Android/iOS.

## Tính năng

- Nhận diện giọng nói thời gian thực với ngôn ngữ tiếng Việt (vi-VN)
- Tự động tiếp tục lắng nghe sau mỗi lần nhận kết quả
- Hiển thị lịch sử bản ghi âm với timestamp
- Theo dõi mức độ âm thanh theo thời gian thực
- Yêu cầu quyền microphone tự động
- Xóa lịch sử bản ghi

## Kiến trúc

```text
lib/
├── main.dart                 # Điểm khởi đầu ứng dụng
├── core/
│   └── constants.dart        # Hằng số (tên app, locale mặc định)
├── models/
│   └── speech_result.dart    # Model dữ liệu kết quả nhận diện
├── services/
│   └── speech_service.dart   # Service xử lý nhận diện giọng nói
├── screens/
│   └── speech_screen.dart    # Màn hình chính
└── widgets/
    └── transcript_view.dart  # Widget hiển thị bản ghi âm
```

## Yêu cầu

- Flutter SDK >= 3.0.0
- Dart SDK >= 3.11.0
- Android API level 21+ hoặc iOS 10+
- Quyền truy cập microphone

## Cài đặt

1. Clone repository:

   ```bash
   git clone <repo-url>
   cd speech_2_text_real_time
   ```

2. Cài đặt dependencies:

   ```bash
   flutter pub get
   ```

3. Chạy ứng dụng:

   ```bash
   flutter run
   ```

## Dependencies chính

| Package | Version | Mục đích |
| --- | --- | --- |
| `speech_to_text` | ^7.0.0 | Nhận diện giọng nói native |
| `permission_handler` | ^11.0.0 | Quản lý quyền microphone |
| `cupertino_icons` | ^1.0.8 | Icon iOS |

## Cấu hình quyền

### Android

File `android/app/src/main/AndroidManifest.xml` đã được cấu hình:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.INTERNET"/>
```

### iOS

File `ios/Runner/Info.plist` đã được cấu hình:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>This app needs access to the microphone for speech recognition</string>
```

## Sử dụng

1. Mở ứng dụng — app sẽ tự động yêu cầu quyền microphone
2. Nhấn nút tròn ở giữa màn hình để bắt đầu ghi âm (màu xanh)
3. Nói bình thường — văn bản sẽ xuất hiện theo thời gian thực
4. Nhấn lại nút để dừng (màu đỏ khi đang ghi)
5. Nhấn icon thùng rác trên thanh tiêu đề để xóa lịch sử

## Luồng hoạt động

```text
Người dùng nói
     ↓
SpeechService (speech_to_text plugin)
     ↓
Stream phát kết quả văn bản
     ↓
SpeechScreen nhận và lưu SpeechResult
     ↓
TranscriptView hiển thị danh sách
```

## Nền tảng hỗ trợ

| Nền tảng | Trạng thái |
| --- | --- |
| Android | Hỗ trợ |
| iOS | Hỗ trợ |
| Web | Hỗ trợ một phần (phụ thuộc trình duyệt) |
| Windows / macOS / Linux | Hỗ trợ một phần |

> Khuyến nghị chạy trên Android hoặc iOS để có trải nghiệm tốt nhất.
