import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum AuthRole { user, admin }

class PinHasher {
  PinHasher._();

  static const int rounds = 10000;
  static const int saltBytes = 16;

  static String hashPin(String pin, {Uint8List? salt}) {
    final s = salt ?? _randomSalt();
    final pinBytes = utf8.encode(pin);
    var digest = Hmac(sha256, pinBytes).convert(s).bytes;
    for (var i = 1; i < rounds; i++) {
      digest = Hmac(sha256, pinBytes).convert(digest).bytes;
    }
    return '${base64Encode(s)}:${base64Encode(digest)}';
  }

  static bool verifyPin(String pin, String stored) {
    final parts = stored.split(':');
    if (parts.length != 2) return false;
    try {
      final salt = base64Decode(parts[0]);
      final expected = base64Decode(parts[1]);
      final pinBytes = utf8.encode(pin);
      var digest = Hmac(sha256, pinBytes).convert(salt).bytes;
      for (var i = 1; i < rounds; i++) {
        digest = Hmac(sha256, pinBytes).convert(digest).bytes;
      }
      return _constantTimeEquals(digest, expected);
    } catch (_) {
      return false;
    }
  }

  static Uint8List _randomSalt() {
    final rng = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(saltBytes, (_) => rng.nextInt(256)),
    );
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

abstract class PinStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class SecurePinStorage implements PinStorage {
  SecurePinStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
}

class AuthState {
  const AuthState({
    this.initialized = false,
    this.needsSetup = false,
    this.isLoggedIn = false,
    this.role = AuthRole.user,
    this.failedAttempts = 0,
    this.lockoutRound = 0,
    this.lockoutUntil,
    this.remainingLockSeconds = 0,
    this.errorKey,
  });

  final bool initialized;
  final bool needsSetup;
  final bool isLoggedIn;
  final AuthRole role;
  final int failedAttempts;
  final int lockoutRound;
  final DateTime? lockoutUntil;
  final int remainingLockSeconds;
  final String? errorKey;

  bool get isLockedOut =>
      lockoutUntil != null && DateTime.now().isBefore(lockoutUntil!);

  AuthState copyWith({
    bool? initialized,
    bool? needsSetup,
    bool? isLoggedIn,
    AuthRole? role,
    int? failedAttempts,
    int? lockoutRound,
    DateTime? lockoutUntil,
    bool clearLockout = false,
    int? remainingLockSeconds,
    String? errorKey,
    bool clearError = false,
  }) {
    return AuthState(
      initialized: initialized ?? this.initialized,
      needsSetup: needsSetup ?? this.needsSetup,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      role: role ?? this.role,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockoutRound: lockoutRound ?? this.lockoutRound,
      lockoutUntil: clearLockout ? null : (lockoutUntil ?? this.lockoutUntil),
      remainingLockSeconds: remainingLockSeconds ?? this.remainingLockSeconds,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
    );
  }
}

class AuthController extends StateNotifier<AuthState>
    with WidgetsBindingObserver {
  AuthController({
    PinStorage? storage,
    DateTime Function()? now,
  })  : _storage = storage ?? SecurePinStorage(),
        _now = now ?? DateTime.now,
        super(const AuthState()) {
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  static const String _adminKey = 'admin_pin_hash';
  static const String _userKey = 'user_pin_hash';
  static const String defaultUserPin =
      String.fromEnvironment('DEFAULT_USER_PIN', defaultValue: '2003');
  static const String defaultAdminPin =
      String.fromEnvironment('DEFAULT_ADMIN_PIN', defaultValue: '2003');
  static const int maxAttemptsPerRound =
      int.fromEnvironment('MAX_PIN_ATTEMPTS', defaultValue: 5);

  final PinStorage _storage;
  final DateTime Function() _now;
  Timer? _lockTimer;
  DateTime? _backgroundedAt;
  bool autoLockEnabled = true;

  Future<void> _init() async {
    var admin = await _storage.read(_adminKey);
    var user = await _storage.read(_userKey);
    if (admin == null) {
      admin = PinHasher.hashPin(defaultAdminPin);
      await _storage.write(_adminKey, admin);
    }
    if (user == null) {
      user = PinHasher.hashPin(defaultUserPin);
      await _storage.write(_userKey, user);
    }
    if (!mounted) return;
    state = state.copyWith(
      initialized: true,
      needsSetup: false,
    );
  }

  Future<void> completeSetup({
    required String adminPin,
    required String userPin,
  }) async {
    await _storage.write(_adminKey, PinHasher.hashPin(adminPin));
    await _storage.write(_userKey, PinHasher.hashPin(userPin));
    state = state.copyWith(
      needsSetup: false,
      isLoggedIn: true,
      role: AuthRole.user,
      failedAttempts: 0,
      lockoutRound: 0,
      clearLockout: true,
      remainingLockSeconds: 0,
      clearError: true,
    );
  }

  Future<bool> login(AuthRole role, String pin) async {
    if (state.lockoutUntil != null && _now().isBefore(state.lockoutUntil!)) {
      return false;
    }

    final key = role == AuthRole.admin ? _adminKey : _userKey;
    final stored = await _storage.read(key);
    if (stored != null && PinHasher.verifyPin(pin, stored)) {
      _lockTimer?.cancel();
      state = state.copyWith(
        isLoggedIn: true,
        role: role,
        failedAttempts: 0,
        lockoutRound: 0,
        clearLockout: true,
        remainingLockSeconds: 0,
        clearError: true,
      );
      return true;
    }

    final attempts = state.failedAttempts + 1;
    if (attempts >= maxAttemptsPerRound) {
      final nextRound = state.lockoutRound + 1;
      final seconds = 30 * (1 << (nextRound - 1));
      final until = _now().add(Duration(seconds: seconds));
      state = state.copyWith(
        failedAttempts: 0,
        lockoutRound: nextRound,
        lockoutUntil: until,
        remainingLockSeconds: seconds,
        errorKey: 'lockedOut',
      );
      _startLockTimer(until);
    } else {
      state = state.copyWith(
        failedAttempts: attempts,
        errorKey: 'wrongPin',
      );
    }
    return false;
  }

  void _startLockTimer(DateTime until) {
    _lockTimer?.cancel();
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      final diff = until.difference(_now()).inSeconds;
      if (diff <= 0) {
        t.cancel();
        if (mounted) {
          state = state.copyWith(
            clearLockout: true,
            remainingLockSeconds: 0,
            clearError: true,
          );
        }
      } else if (mounted) {
        state = state.copyWith(remainingLockSeconds: diff);
      }
    });
  }

  Future<void> changePin(AuthRole role, String newPin) async {
    final key = role == AuthRole.admin ? _adminKey : _userKey;
    await _storage.write(key, PinHasher.hashPin(newPin));
  }

  void logout() {
    state = state.copyWith(
      isLoggedIn: false,
      clearError: true,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    if (!autoLockEnabled || !state.isLoggedIn) return;
    if (lifecycleState == AppLifecycleState.paused) {
      _backgroundedAt = _now();
    } else if (lifecycleState == AppLifecycleState.resumed) {
      if (_backgroundedAt != null &&
          _now().difference(_backgroundedAt!) >= const Duration(minutes: 10)) {
        logout();
      }
      _backgroundedAt = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lockTimer?.cancel();
    super.dispose();
  }
}

final authProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController();
});
