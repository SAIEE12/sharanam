import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/colors.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../state/auth_controller.dart';
import '../../state/settings_provider.dart';
import '../../widgets/language_switch.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  // 0: Admin PIN, 1: Confirm Admin PIN, 2: User PIN, 3: Confirm User PIN
  int _stage = 0;
  String _pin = '';
  String _adminPin = '';
  String _userPin = '';
  String? _errorKey;

  void _onDigit(String d) {
    if (_pin.length >= 4) return;
    setState(() {
      _pin += d;
      _errorKey = null;
    });
    if (_pin.length == 4) {
      _advanceStage();
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _errorKey = null;
    });
  }

  Future<void> _advanceStage() async {
    if (_stage == 0) {
      setState(() {
        _adminPin = _pin;
        _pin = '';
        _stage = 1;
      });
    } else if (_stage == 1) {
      if (_pin != _adminPin) {
        setState(() {
          _pin = '';
          _stage = 0;
          _errorKey = 'pinsDoNotMatch';
        });
        return;
      }
      setState(() {
        _pin = '';
        _stage = 2;
      });
    } else if (_stage == 2) {
      setState(() {
        _userPin = _pin;
        _pin = '';
        _stage = 3;
      });
    } else if (_stage == 3) {
      if (_pin != _userPin) {
        setState(() {
          _pin = '';
          _stage = 2;
          _errorKey = 'pinsDoNotMatch';
        });
        return;
      }
      await ref
          .read(authProvider.notifier)
          .completeSetup(adminPin: _adminPin, userPin: _userPin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final appLang = ref.watch(settingsProvider.select((s) => s.appLanguage));
    final s = AppStrings.of(appLang);

    final titleKey = switch (_stage) {
      0 => 'setupAdminPin',
      1 => 'confirmAdminPin',
      2 => 'setupUserPin',
      _ => 'confirmUserPin',
    };

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: 16,
          ),
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [LanguageSwitch()],
              ),
              const Spacer(),
              Text(
                s.get(titleKey),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _pin.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? colors.accent : Colors.transparent,
                      border: Border.all(
                        color: filled ? colors.accent : colors.muted,
                        width: 1.5,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              if (_errorKey != null)
                Text(
                  s.get(_errorKey!),
                  style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                )
              else
                const SizedBox(height: 18),
              const SizedBox(height: 20),
              _PinKeypad(onDigit: _onDigit, onBackspace: _onBackspace),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinKeypad extends StatelessWidget {
  const _PinKeypad({required this.onDigit, required this.onBackspace});

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    Widget keyBtn(String digit) => InkWell(
          onTap: () => onDigit(digit),
          customBorder: const CircleBorder(),
          child: Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surface,
              border: Border.all(color: colors.border),
            ),
            child: Text(
              digit,
              style: TextStyle(
                fontFamily: 'NotoSansTelugu',
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: colors.text,
              ),
            ),
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ]) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              keyBtn(row[0]),
              const SizedBox(width: 20),
              keyBtn(row[1]),
              const SizedBox(width: 20),
              keyBtn(row[2]),
            ],
          ),
          const SizedBox(height: 14),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 68, height: 68),
            const SizedBox(width: 20),
            keyBtn('0'),
            const SizedBox(width: 20),
            InkWell(
              onTap: onBackspace,
              customBorder: const CircleBorder(),
              child: Container(
                width: 68,
                height: 68,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.surface,
                  border: Border.all(color: colors.border),
                ),
                child: Icon(Icons.backspace_outlined, color: colors.icon),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
