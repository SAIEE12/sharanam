import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/colors.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../state/audio_controller.dart';
import '../../state/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: 16,
          ),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  style: IconButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor: colors.text,
                    minimumSize: const Size(
                      AppSpacing.minTapTarget,
                      AppSpacing.minTapTarget,
                    ),
                    side: BorderSide(color: colors.border),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Settings',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Language
            Text('Language', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            _PillSelector<ChantLanguage>(
              options: const [
                (ChantLanguage.te, 'Telugu'),
                (ChantLanguage.en, 'English'),
                (ChantLanguage.both, 'Both'),
              ],
              selected: settings.language,
              onSelected: notifier.setLanguage,
            ),
            const SizedBox(height: 20),

            // Appearance
            Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            _PillSelector<AppThemePreference>(
              options: const [
                (AppThemePreference.light, 'Light'),
                (AppThemePreference.dark, 'Dark'),
                (AppThemePreference.auto, 'Auto'),
              ],
              selected: settings.themePreference,
              onSelected: notifier.setThemePreference,
            ),
            const SizedBox(height: 20),

            // Text size slider with live ఓం preview
            Text('Text size', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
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
                    'ఓం',
                    style: TextStyle(
                      fontFamily: 'NotoSerifTelugu',
                      fontSize: 34 * settings.textScale,
                      color: colors.text,
                    ),
                  ),
                  Slider(
                    min: 0.8,
                    max: 1.6,
                    divisions: 8,
                    value: settings.textScale,
                    onChanged: notifier.setTextScale,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Ambience volume
            Text('Ambience volume',
                style: Theme.of(context).textTheme.titleLarge),
            Slider(
              min: 0.0,
              max: 1.0,
              value: settings.volume,
              onChanged: (v) =>
                  ref.read(audioControllerProvider).setVolume(v),
            ),
            const SizedBox(height: 12),

            SwitchListTile(
              title: const Text('Keep screen awake'),
              value: settings.keepAwake,
              onChanged: notifier.setKeepAwake,
            ),
            SwitchListTile(
              title: const Text('Change music with each god'),
              value: settings.musicPerGod,
              onChanged: notifier.setMusicPerGod,
            ),
            SwitchListTile(
              title: const Text('Remember where I stopped'),
              value: settings.rememberPosition,
              onChanged: notifier.setRememberPosition,
            ),
          ],
        ),
      ),
    );
  }
}

class _PillSelector<T> extends StatelessWidget {
  const _PillSelector({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              onTap: () => onSelected(options[i].$1),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.minTapTarget,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: options[i].$1 == selected
                      ? colors.accent
                      : colors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: options[i].$1 == selected
                        ? colors.accent
                        : colors.border,
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    options[i].$2,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'NotoSansTelugu',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: options[i].$1 == selected
                          ? colors.onAccent
                          : colors.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
