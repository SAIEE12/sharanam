import 'package:flutter_test/flutter_test.dart';

import 'package:devo_app/core/strings.dart';
import 'package:devo_app/state/auth_controller.dart';

class _FakePinStorage implements PinStorage {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async {
    _data[key] = value;
  }
}

void main() {
  group('PinHasher', () {
    test('hashes with random salt and verifies correctly', () {
      final hash1 = PinHasher.hashPin('1234');
      final hash2 = PinHasher.hashPin('1234');
      expect(hash1, isNot(equals(hash2)));
      expect(PinHasher.verifyPin('1234', hash1), isTrue);
      expect(PinHasher.verifyPin('9999', hash1), isFalse);
    });
  });

  group('AuthController lockout', () {
    test('locks out for 30s after 5 wrong attempts and doubles on next round',
        () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      var currentTime = DateTime(2026, 12, 17, 9, 0, 0);
      final storage = _FakePinStorage();
      final controller = AuthController(
        storage: storage,
        now: () => currentTime,
      );

      await controller.completeSetup(adminPin: '1111', userPin: '2222');
      controller.logout();

      for (var i = 0; i < 5; i++) {
        final ok = await controller.login(AuthRole.user, '0000');
        expect(ok, isFalse);
      }
      expect(controller.state.lockoutRound, 1);
      expect(controller.state.remainingLockSeconds, 30);

      // Advance past 30s lockout
      currentTime = currentTime.add(const Duration(seconds: 31));
      for (var i = 0; i < 5; i++) {
        final ok = await controller.login(AuthRole.user, '0000');
        expect(ok, isFalse);
      }
      expect(controller.state.lockoutRound, 2);
      expect(controller.state.remainingLockSeconds, 60);

      controller.dispose();
    });
  });

  group('AppStrings completeness', () {
    test('every key has both non-empty te and en values', () {
      expect(AppStrings.entries, isNotEmpty);
      for (final entry in AppStrings.entries.entries) {
        expect(entry.value.te.trim(), isNotEmpty,
            reason: 'Missing Telugu for ${entry.key}');
        expect(entry.value.en.trim(), isNotEmpty,
            reason: 'Missing English for ${entry.key}');
      }
    });
  });
}
