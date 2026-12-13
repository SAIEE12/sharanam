import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/colors.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../state/audio_controller.dart';
import '../../state/settings_provider.dart';
import '../../widgets/ambience_bar.dart';
import '../../widgets/sun_illustration.dart';
import '../reader/reader_screen.dart';

class IshaScreen extends ConsumerStatefulWidget {
  const IshaScreen({super.key});

  @override
  ConsumerState<IshaScreen> createState() => _IshaScreenState();
}

class _IshaScreenState extends ConsumerState<IshaScreen> {
  @override
  void initState() {
    super.initState();
    // Ambience pill is off by default on the Isha screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioControllerProvider).setEnabled(false);
    });
  }

  Future<void> _openPractice(String id, String title) async {
    final practice = await ref.read(repositoryProvider).loadPractice(id);
    if (!mounted) return;
    if (practice == null || practice.isEmptyContent) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: const Text(AppStrings.contentComingSoon),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final lang = ref.watch(settingsProvider.select((s) => s.language));

    final items = [
      (
        id: 'shambhavi-mudra',
        title: 'Shambhavi Mudra',
        icon: Icons.self_improvement_outlined,
        isChant: false,
      ),
      (
        id: 'guru-pooja',
        title: 'Guru Pooja',
        icon: Icons.spa_outlined,
        isChant: true,
      ),
      (
        id: 'angamardana',
        title: 'Angamardana',
        icon: Icons.accessibility_new_outlined,
        isChant: false,
      ),
      (
        id: 'upa-yoga',
        title: 'Upa-yoga',
        icon: Icons.air_outlined,
        isChant: false,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  const Spacer(),
                  OutlinedButton(
                    onPressed: () =>
                        ref.read(settingsProvider.notifier).cycleLanguage(),
                    child: Text(lang.name.toUpperCase()),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Isha',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ),
                  const SunIllustration(
                    width: 68,
                    height: 68,
                    showHills: false,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gap),
              Expanded(
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Material(
                      color: colors.surface,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                      child: InkWell(
                        onTap: () {
                          if (item.isChant) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ReaderScreen(
                                  categoryId: 'isha',
                                  chantId: item.id,
                                ),
                              ),
                            );
                          } else {
                            _openPractice(item.id, item.title);
                          }
                        },
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 68),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.cardRadius),
                            border: Border.all(color: colors.border),
                          ),
                          child: Row(
                            children: [
                              Icon(item.icon, color: colors.icon, size: 26),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: TextStyle(
                                    fontFamily: 'NotoSansTelugu',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: colors.text,
                                  ),
                                ),
                              ),
                              Icon(Icons.chevron_right, color: colors.muted),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.gap),
              const AmbienceBar(),
            ],
          ),
        ),
      ),
    );
  }
}
