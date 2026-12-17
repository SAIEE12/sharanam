import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/colors.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../state/settings_provider.dart';
import '../../widgets/language_switch.dart';
import '../../widgets/sun_illustration.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key, required this.onEnter});

  final VoidCallback onEnter;

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  List<LocalizedText> _lines = const [];

  @override
  void initState() {
    super.initState();
    _loadShloka();
  }

  Future<void> _loadShloka() async {
    try {
      final raw = await rootBundle.loadString('assets/data/welcome.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final rawLines = decoded['lines'] as List<dynamic>? ?? const [];
      if (!mounted) return;
      setState(() {
        _lines = rawLines
            .whereType<Map<String, dynamic>>()
            .map(LocalizedText.fromJson)
            .toList();
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final appLang = ref.watch(settingsProvider.select((s) => s.appLanguage));
    final s = AppStrings.of(appLang);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top row
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${AppStrings.brandTe} · ${AppStrings.brandEn}',
                      style: TextStyle(
                        fontFamily: 'NotoSansTelugu',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                    ),
                  ),
                  const LanguageSwitch(),
                ],
              ),
              const SizedBox(height: AppSpacing.gap),

              // Shloka card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      s.get('shloka'),
                      style: TextStyle(
                        fontFamily: 'NotoSansTelugu',
                        fontSize: 12,
                        color: colors.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final line in _lines)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          line.resolveApp(appLang),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'NotoSerifTelugu',
                            fontSize: 15,
                            height: 1.45,
                            color: colors.text,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Arch-shaped frame for Ayyappa image with SunIllustration fallback
              Center(
                child: Container(
                  width: 210,
                  height: 250,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(110),
                      bottom: Radius.circular(24),
                    ),
                    border: Border.all(color: colors.accent, width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/images/ayyappa wallpaper.jpeg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: SunIllustration(width: 190, height: 140),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                s.get('welcomeHeadline'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                s.get('welcomeSubtitle'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'NotoSansTelugu',
                  fontSize: 14,
                  height: 1.4,
                  color: colors.muted,
                ),
              ),
              const SizedBox(height: 20),

              FilledButton(
                onPressed: widget.onEnter,
                child: Text(s.get('enterPoojaSpace')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
