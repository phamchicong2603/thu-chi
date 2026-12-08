import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../config.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
  });

  final String uid;
  final String email;
  final String? displayName;
}

abstract class AuthService {
  Stream<AppUser?> authStateChanges();
  AppUser? get currentUser;
  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> register({
    required String email,
    required String password,
    String? displayName,
  });
  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  AppUser _map(User user) => AppUser(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
      );

  @override
  Stream<AppUser?> authStateChanges() =>
      _auth.authStateChanges().map((u) => u == null ? null : _map(u));

  @override
  AppUser? get currentUser {
    final u = _auth.currentUser;
    return u == null ? null : _map(u);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _map(cred.user!);
  }

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (displayName != null && displayName.trim().isNotEmpty) {
      await cred.user!.updateDisplayName(displayName.trim());
    }
    return _map(cred.user!);
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

/// Auth cục bộ (SharedPreferences) khi chưa gắn Firebase.
/// Dùng để chạy MVP / demo trên máy; bật Firebase để đồng bộ nhiều thiết bị.
class LocalAuthService implements AuthService {
  LocalAuthService(this._prefs);

  final SharedPreferences _prefs;
  final _uuid = const Uuid();
  final _controller = ValueNotifier<AppUser?>(null);

  static const _sessionKey = 'local_auth_session';
  static const _usersKey = 'local_auth_users';

  Future<void> init() async {
    final raw = _prefs.getString(_sessionKey);
    if (raw == null) {
      _controller.value = null;
      return;
    }
    final map = jsonDecode(raw) as Map<String, dynamic>;
    _controller.value = AppUser(
      uid: map['uid'] as String,
      email: map['email'] as String,
      displayName: map['displayName'] as String?,
    );
  }

  Map<String, dynamic> _users() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<void> _saveUsers(Map<String, dynamic> users) async {
    await _prefs.setString(_usersKey, jsonEncode(users));
  }

  Future<void> _setSession(AppUser user) async {
    await _prefs.setString(
      _sessionKey,
      jsonEncode({
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
      }),
    );
    _controller.value = user;
  }

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _controller.value;
    yield* Stream.multi((listener) {
      void onChange() => listener.add(_controller.value);
      _controller.addListener(onChange);
      listener.onCancel = () => _controller.removeListener(onChange);
    });
  }

  @override
  AppUser? get currentUser => _controller.value;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final users = _users();
    final key = email.trim().toLowerCase();
    final record = users[key] as Map<String, dynamic>?;
    if (record == null || record['password'] != password) {
      throw Exception('Email hoặc mật khẩu không đúng.');
    }
    final user = AppUser(
      uid: record['uid'] as String,
      email: key,
      displayName: record['displayName'] as String?,
    );
    await _setSession(user);
    return user;
  }

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final users = _users();
    final key = email.trim().toLowerCase();
    if (users.containsKey(key)) {
      throw Exception('Email đã được đăng ký.');
    }
    if (password.length < 6) {
      throw Exception('Mật khẩu cần ít nhất 6 ký tự.');
    }
    final user = AppUser(
      uid: _uuid.v4(),
      email: key,
      displayName: displayName?.trim(),
    );
    users[key] = {
      'uid': user.uid,
      'password': password,
      'displayName': user.displayName,
    };
    await _saveUsers(users);
    await _setSession(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(_sessionKey);
    _controller.value = null;
  }
}

Future<AuthService> createAuthService(SharedPreferences prefs) async {
  if (kFirebaseEnabled) {
    return FirebaseAuthService();
  }
  final local = LocalAuthService(prefs);
  await local.init();
  return local;
}
