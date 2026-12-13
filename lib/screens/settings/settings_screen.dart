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
                Text(
                  'Settings',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Language
            Text('Language', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            SegmentedButton<ChantLanguage>(
              segments: const [
                ButtonSegment(value: ChantLanguage.te, label: Text('Telugu')),
                ButtonSegment(value: ChantLanguage.en, label: Text('English')),
                ButtonSegment(value: ChantLanguage.both, label: Text('Both')),
              ],
              selected: {settings.language},
              onSelectionChanged: (s) => notifier.setLanguage(s.first),
            ),
            const SizedBox(height: 20),

            // Appearance
            Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            SegmentedButton<AppThemePreference>(
              segments: const [
                ButtonSegment(
                    value: AppThemePreference.light, label: Text('Light')),
                ButtonSegment(
                    value: AppThemePreference.dark, label: Text('Dark')),
                ButtonSegment(
                    value: AppThemePreference.auto, label: Text('Auto')),
              ],
              selected: {settings.themePreference},
              onSelectionChanged: (s) => notifier.setThemePreference(s.first),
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
