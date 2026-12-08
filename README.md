# Sổ Thu Chi (Android)

Ứng dụng Flutter native Android quản lý thu/chi cá nhân (kiểu Sổ thu chi MISA): đăng nhập, sổ thu/chi, danh mục, ví/tài khoản, báo cáo tháng. Hỗ trợ đồng bộ nhiều thiết bị qua Firebase Auth + Cloud Firestore.

## Yêu cầu

- Flutter 3.38+ (Dart 3.10+)
- Android Studio / Android SDK (API 36 khuyến nghị)
- Emulator hoặc máy Android thật (USB debugging)
- (Tuỳ chọn) Firebase project để đồng bộ nhiều máy

## Chạy nhanh (chế độ Local — không cần Firebase)

Mặc định `lib/config.dart` có `kFirebaseEnabled = false`. App dùng tài khoản local + lưu dữ liệu trên máy (SharedPreferences) để bạn cài thử ngay.

```bash
flutter pub get
flutter run -d android
# hoặc
flutter build apk --debug
```

APK debug: `build/app/outputs/flutter-apk/app-debug.apk`

1. Mở app → **Đăng ký** email/mật khẩu  
2. Dùng các tab **Sổ / Báo cáo / Danh mục / Ví**  
3. Danh mục tiếng Việt và 2 ví mặc định (Tiền mặt, Tài khoản ngân hàng) được seed sẵn

> Chế độ Local **không** đồng bộ giữa các máy. Bật Firebase bên dưới để sync.

## Bật đồng bộ Firebase (Auth + Firestore)

### 1. Tạo Firebase project

1. Vào [Firebase Console](https://console.firebase.google.com/) → tạo project  
2. Thêm app Android với package name: `com.thuchi.thu_chi`  
3. Tải `google-services.json` → đặt vào `android/app/google-services.json`  
4. Bật **Authentication → Email/Password**  
5. Tạo **Cloud Firestore** (production hoặc test), dán rules từ `firestore.rules`

### 2. Cấu hình Flutter

Cách A — FlutterFire CLI (khuyến nghị):

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=YOUR_PROJECT_ID --platforms=android
```

Cách B — thủ công: điền `lib/firebase_options.dart` theo giá trị trong Console.

### 3. Bật cờ Firebase

Trong `lib/config.dart`:

```dart
const bool kFirebaseEnabled = true;
```

### 4. Rebuild

```bash
flutter clean
flutter pub get
flutter run -d android
```

Plugin `com.google.gms.google-services` chỉ apply khi file `android/app/google-services.json` tồn tại.

## Cấu trúc dữ liệu Firestore

```
users/{uid}
  seeded: bool
  wallets/{walletId}
  categories/{categoryId}
  entries/{entryId}
```

Mỗi user chỉ đọc/ghi dữ liệu của mình (xem `firestore.rules`).

## Tính năng MVP

| Tính năng | Mô tả |
|-----------|--------|
| Đăng ký / Đăng nhập | Email + mật khẩu |
| Sổ thu chi | CRUD giao dịch, lọc theo tháng hiện tại |
| Danh mục | Seed mặc định tiếng Việt + CRUD |
| Ví / tài khoản | Seed Tiền mặt & Ngân hàng + CRUD, tính số dư |
| Báo cáo tháng | Tổng thu/chi, chênh lệch, theo danh mục |

## Package ID

`com.thuchi.thu_chi`

## Ghi chú

- UI tiếng Việt  
- Chỉ nhắm Android trong MVP này (không web/iOS)  
- `google-services.json` **không** commit vào git (đã có trong `.gitignore` của Flutter/Android). Commit file `.example` để tham khảo.
