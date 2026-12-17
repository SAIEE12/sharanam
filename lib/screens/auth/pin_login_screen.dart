import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/colors.dart';
import '../../core/motion.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../state/auth_controller.dart';
import '../../state/settings_provider.dart';
import '../../widgets/language_switch.dart';

class PinLoginScreen extends ConsumerStatefulWidget {
  const PinLoginScreen({super.key});

  @override
  ConsumerState<PinLoginScreen> createState() => _PinLoginScreenState();
}

class _PinLoginScreenState extends ConsumerState<PinLoginScreen>
    with TickerProviderStateMixin {
  AuthRole _selectedRole = AuthRole.user;
  String _pin = '';
  bool _isWrong = false;
  bool _isSuccess = false;
  Timer? _clearTimer;

  late final AnimationController _enterController;
  late final AnimationController _shakeController;
  late final AnimationController _successController;
  late final Animation<double> _shakeOffset;
  late final Animation<double> _pulseScale;
  late final Animation<double> _glowScale;
  late final Animation<double> _glowOpacity;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(
      vsync: this,
      duration: AppMotion.pinScreenOpen + AppMotion.pinStagger * 6,
    )..forward();

    _shakeController = AnimationController(
      vsync: this,
      duration: AppMotion.pinShake,
    );
    _shakeOffset = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 10, end: -10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -10, end: 6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6, end: -6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6, end: 0), weight: 1),
    ]).animate(
      CurvedAnimation(parent: _shakeController, curve: AppMotion.easeInOut),
    );

    _successController = AnimationController(
      vsync: this,
      duration: AppMotion.pinGlow,
    );
    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 1),
    ]).animate(
      CurvedAnimation(
        parent: _successController,
        curve: const Interval(0.0, 0.36, curve: AppMotion.easeOut),
      ),
    );
    _glowScale = Tween<double>(begin: 0.3, end: 5.0).animate(
      CurvedAnimation(parent: _successController, curve: AppMotion.easeOut),
    );
    _glowOpacity = Tween<double>(begin: 0.55, end: 0.0).animate(
      CurvedAnimation(parent: _successController, curve: AppMotion.easeOut),
    );
  }

  @override
  void dispose() {
    _clearTimer?.cancel();
    _enterController.dispose();
    _shakeController.dispose();
    _successController.dispose();
    super.dispose();
  }

  void _onDigit(String d) {
    final auth = ref.read(authProvider);
    if (auth.isLockedOut || _isSuccess || _isWrong || _pin.length >= 4) return;
    HapticFeedback.selectionClick();
    setState(() => _pin += d);
    if (_pin.length == 4) {
      _submit();
    }
  }

  void _onBackspace() {
    final auth = ref.read(authProvider);
    if (auth.isLockedOut || _isSuccess || _isWrong || _pin.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submit() async {
    final ok = await ref.read(authProvider.notifier).login(_selectedRole, _pin);
    if (!mounted) return;
    if (ok) {
      HapticFeedback.lightImpact();
      setState(() => _isSuccess = true);
      final reduceMotion =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (!reduceMotion) {
        _successController.forward(from: 0);
      }
      return;
    }

    HapticFeedback.heavyImpact();
    final auth = ref.read(authProvider);
    final appLang = ref.read(settingsProvider).appLanguage;
    final s = AppStrings.of(appLang);
    final triesLeft = AuthController.maxAttemptsPerRound - auth.failedAttempts;
    final msg = auth.isLockedOut
        ? '${s.get('lockedOut')} ${auth.remainingLockSeconds}s'
        : '${s.get('wrongPin')} · $triesLeft';
    SemanticsService.announce(msg, TextDirection.ltr);

    setState(() => _isWrong = true);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!reduceMotion && !auth.isLockedOut) {
      _shakeController.forward(from: 0);
    }

    _clearTimer?.cancel();
    _clearTimer = Timer(AppMotion.pinWrongHold, () {
      if (mounted) {
        setState(() {
          _pin = '';
          _isWrong = false;
        });
      }
    });
  }

  void _switchRole(AuthRole role) {
    if (_selectedRole == role || _isSuccess) return;
    _clearTimer?.cancel();
    setState(() {
      _selectedRole = role;
      _pin = '';
      _isWrong = false;
    });
  }

  void _showForgotDialog(AppStrings s) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          _selectedRole == AuthRole.admin
              ? s.get('forgotAdminPin')
              : s.get('forgotPin'),
        ),
        content: Text(
          _selectedRole == AuthRole.admin
              ? s.get('forgotAdminWarning')
              : s.get('forgotPin'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _stagger(int index, Widget child) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) return child;
    final totalMs =
        (AppMotion.pinScreenOpen + AppMotion.pinStagger * 6).inMilliseconds;
    final start = (AppMotion.pinStagger.inMilliseconds * index) / totalMs;
    final end =
        ((AppMotion.pinStagger.inMilliseconds * index) +
                AppMotion.pinScreenOpen.inMilliseconds) /
            totalMs;
    final anim = CurvedAnimation(
      parent: _enterController,
      curve: Interval(start.clamp(0.0, 1.0), end.clamp(0.0, 1.0),
          curve: AppMotion.defaultCurve),
    );
    return AnimatedBuilder(
      animation: anim,
      builder: (_, c) => Opacity(
        opacity: anim.value,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - anim.value)),
          child: c,
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final appLang = ref.watch(settingsProvider.select((s) => s.appLanguage));
    final auth = ref.watch(authProvider);
    final s = AppStrings.of(appLang);
    final locked = auth.isLockedOut;
    final triesLeft = AuthController.maxAttemptsPerRound - auth.failedAttempts;

    String message = '';
    if (locked) {
      message = '${s.get('lockedOut')} ${auth.remainingLockSeconds}s';
    } else if (_isWrong || auth.errorKey == 'wrongPin') {
      message = '${s.get('wrongPin')} · $triesLeft';
    }

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
              vertical: 16,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 32).clamp(0, double.infinity),
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [LanguageSwitch(height: 36)],
              ),
              const Spacer(),
              _stagger(
                0,
                AnimatedSwitcher(
                  duration: AppMotion.duration(context, AppMotion.langCrossFade),
                  switchInCurve: AppMotion.easeInOut,
                  switchOutCurve: AppMotion.easeInOut,
                  child: Text(
                    s.get('enterPin'),
                    key: ValueKey('title_${appLang.name}'),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _stagger(
                1,
                _RoleToggle(
                  selectedRole: _selectedRole,
                  userLabel: s.get('userRole'),
                  adminLabel: s.get('adminRole'),
                  onChanged: _switchRole,
                ),
              ),
              const SizedBox(height: 22),
              _stagger(
                2,
                Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_isSuccess)
                      AnimatedBuilder(
                        animation: _successController,
                        builder: (_, __) => Opacity(
                          opacity: _glowOpacity.value,
                          child: Transform.scale(
                            scale: _glowScale.value,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.highlight,
                              ),
                            ),
                          ),
                        ),
                      ),
                    AnimatedBuilder(
                      animation: Listenable.merge(
                          [_shakeController, _successController]),
                      builder: (_, child) => Transform.translate(
                        offset: Offset(_shakeOffset.value, 0),
                        child: Transform.scale(
                          scale: _isSuccess ? _pulseScale.value : 1.0,
                          child: child,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (i) {
                          final filled = i < _pin.length;
                          return _PinDot(
                            filled: filled,
                            isError: _isWrong,
                            accent: colors.accent,
                            muted: colors.muted,
                            errorColor: Colors.red.shade700,
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 20,
                child: AnimatedSwitcher(
                  duration: AppMotion.duration(context, AppMotion.pinClear),
                  child: message.isEmpty
                      ? const SizedBox.shrink()
                      : Text(
                          message,
                          key: ValueKey(message),
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontSize: 13,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              AnimatedOpacity(
                duration: AppMotion.duration(context, AppMotion.lockoutFade),
                curve: AppMotion.easeOut,
                opacity: locked ? 0.4 : 1.0,
                child: IgnorePointer(
                  ignoring: locked,
                  child: _PinKeypad(
                    onDigit: _onDigit,
                    onBackspace: _onBackspace,
                    stagger: _stagger,
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _showForgotDialog(s),
                child: Text(
                  s.get('forgotPin'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'NotoSansTelugu',
                    fontSize: 12,
                    color: colors.muted,
                  ),
                ),
              ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleToggle extends StatelessWidget {
  const _RoleToggle({
    required this.selectedRole,
    required this.userLabel,
    required this.adminLabel,
    required this.onChanged,
  });

  final AuthRole selectedRole;
  final String userLabel;
  final String adminLabel;
  final ValueChanged<AuthRole> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isUser = selectedRole == AuthRole.user;
    final duration = AppMotion.duration(context, AppMotion.roleToggle);

    return Container(
      width: 220,
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: duration,
            curve: AppMotion.easeInOutCubic,
            alignment: isUser ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              width: 106,
              height: double.infinity,
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => onChanged(AuthRole.user),
                  borderRadius: BorderRadius.circular(999),
                  child: Center(
                    child: Text(
                      userLabel,
                      style: TextStyle(
                        fontFamily: 'NotoSansTelugu',
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: isUser ? colors.onAccent : colors.text,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => onChanged(AuthRole.admin),
                  borderRadius: BorderRadius.circular(999),
                  child: Center(
                    child: Text(
                      adminLabel,
                      style: TextStyle(
                        fontFamily: 'NotoSansTelugu',
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: !isUser ? colors.onAccent : colors.text,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PinDot extends StatefulWidget {
  const _PinDot({
    required this.filled,
    required this.isError,
    required this.accent,
    required this.muted,
    required this.errorColor,
  });

  final bool filled;
  final bool isError;
  final Color accent;
  final Color muted;
  final Color errorColor;

  @override
  State<_PinDot> createState() => _PinDotState();
}

class _PinDotState extends State<_PinDot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.dotEnter,
    );
    _scale = const AlwaysStoppedAnimation(1.0);
  }

  @override
  void didUpdateWidget(_PinDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion || oldWidget.filled == widget.filled) return;

    if (widget.filled) {
      _controller.duration = AppMotion.dotEnter;
      _scale = TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 0.6, end: 1.3), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 1),
      ]).animate(
        CurvedAnimation(parent: _controller, curve: AppMotion.defaultCurve),
      );
      _controller.forward(from: 0);
    } else {
      _controller.duration = AppMotion.dotDelete;
      _scale = TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.8), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.0), weight: 1),
      ]).animate(
        CurvedAnimation(parent: _controller, curve: AppMotion.easeInOut),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fillColor = widget.isError ? widget.errorColor : widget.accent;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) => Transform.scale(scale: _scale.value, child: child),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.filled ? fillColor : Colors.transparent,
          border: Border.all(
            color: widget.filled ? fillColor : widget.muted,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class _PinKeypad extends StatelessWidget {
  const _PinKeypad({
    required this.onDigit,
    required this.onBackspace,
    required this.stagger,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final Widget Function(int index, Widget child) stagger;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < 3; r++) ...[
          stagger(
            3 + r,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _KeyButton(
                  label: '${r * 3 + 1}',
                  semanticsLabel: 'Digit ${r * 3 + 1}',
                  onTap: () => onDigit('${r * 3 + 1}'),
                ),
                const SizedBox(width: 12),
                _KeyButton(
                  label: '${r * 3 + 2}',
                  semanticsLabel: 'Digit ${r * 3 + 2}',
                  onTap: () => onDigit('${r * 3 + 2}'),
                ),
                const SizedBox(width: 12),
                _KeyButton(
                  label: '${r * 3 + 3}',
                  semanticsLabel: 'Digit ${r * 3 + 3}',
                  onTap: () => onDigit('${r * 3 + 3}'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        stagger(
          6,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 72, height: 72),
              const SizedBox(width: 12),
              _KeyButton(
                label: '0',
                semanticsLabel: 'Digit 0',
                onTap: () => onDigit('0'),
              ),
              const SizedBox(width: 12),
              _KeyButton(
                icon: Icons.backspace_outlined,
                semanticsLabel: 'Delete last digit',
                onTap: onBackspace,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KeyButton extends StatefulWidget {
  const _KeyButton({
    this.label,
    this.icon,
    required this.semanticsLabel,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final String semanticsLabel;
  final VoidCallback onTap;

  @override
  State<_KeyButton> createState() => _KeyButtonState();
}

class _KeyButtonState extends State<_KeyButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final duration = AppMotion.duration(
      context,
      _pressed ? AppMotion.keyDown : AppMotion.keyUp,
    );

    return Semantics(
      button: true,
      label: widget.semanticsLabel,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1.0,
          duration: duration,
          curve: AppMotion.easeOut,
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.easeOut,
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _pressed ? colors.highlight : colors.surface,
              border: Border.all(color: colors.border),
            ),
            child: widget.icon != null
                ? Icon(widget.icon, color: colors.icon)
                : Text(
                    widget.label ?? '',
                    style: TextStyle(
                      fontFamily: 'NotoSansTelugu',
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: colors.text,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
