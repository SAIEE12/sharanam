import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/colors.dart';
import '../core/motion.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../state/settings_provider.dart';

class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({super.key, this.height = AppSpacing.minTapTarget});

  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final appLang = ref.watch(settingsProvider.select((s) => s.appLanguage));
    final notifier = ref.read(settingsProvider.notifier);
    final isTelugu = appLang == AppLanguage.te;
    final duration = AppMotion.duration(context, AppMotion.langCrossFade);

    return Container(
      width: 132,
      height: height,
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
            curve: AppMotion.defaultCurve,
            alignment: isTelugu ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              width: 62,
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
                  onTap: () => notifier.setAppLanguage(AppLanguage.te),
                  borderRadius: BorderRadius.circular(999),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: duration,
                      curve: AppMotion.defaultCurve,
                      style: TextStyle(
                        fontFamily: 'NotoSansTelugu',
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: isTelugu ? colors.onAccent : colors.muted,
                      ),
                      child: const Text('తెలుగు'),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => notifier.setAppLanguage(AppLanguage.en),
                  borderRadius: BorderRadius.circular(999),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: duration,
                      curve: AppMotion.defaultCurve,
                      style: TextStyle(
                        fontFamily: 'NotoSansTelugu',
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: !isTelugu ? colors.onAccent : colors.muted,
                      ),
                      child: const Text('EN'),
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
