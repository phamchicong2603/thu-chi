# Cấu hình Firebase cho Sổ Thu Chi

Xem tóm tắt trong [README.md](../README.md). Chi tiết từng bước:

1. Tạo project trên Firebase Console.
2. Add Android app, package `com.thuchi.thu_chi`.
3. Tải `google-services.json` → `android/app/google-services.json`.
4. Authentication → Sign-in method → Email/Password → Enable.
5. Firestore Database → Create → paste rules từ `firestore.rules`.
6. Chạy `flutterfire configure` hoặc sửa `lib/firebase_options.dart`.
7. Đặt `kFirebaseEnabled = true` trong `lib/config.dart`.
8. `flutter clean && flutter pub get && flutter run`.

Sau khi bật, đăng ký trên máy A rồi đăng nhập cùng tài khoản trên máy B — dữ liệu thu/chi, danh mục, ví sẽ đồng bộ qua Firestore.
