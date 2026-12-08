// File placeholder — thay bằng kết quả `flutterfire configure`.
// Khi Firebase chưa bật (kFirebaseEnabled = false), file này không được dùng.
//
// ignore_for_file: lines_longer_than_80_chars

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web không được hỗ trợ trong MVP này.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError('iOS chưa cấu hình trong MVP.');
      default:
        throw UnsupportedError(
          'Nền tảng $defaultTargetPlatform chưa được cấu hình Firebase.',
        );
    }
  }

  /// Thay các giá trị dưới bằng project Firebase của bạn.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_WITH_ANDROID_API_KEY',
    appId: '1:000000000000:android:REPLACE_WITH_APP_ID',
    messagingSenderId: '000000000000',
    projectId: 'thu-chi-REPLACE',
    storageBucket: 'thu-chi-REPLACE.appspot.com',
  );
}
