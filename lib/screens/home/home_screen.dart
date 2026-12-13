import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/colors.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../models/category.dart';
import '../../models/flow.dart';
import '../../state/audio_controller.dart';
import '../../state/flow_controller.dart';
import '../../state/settings_provider.dart';
import '../../widgets/ambience_bar.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/rise_in.dart';
import '../../widgets/sun_illustration.dart';
import '../daily_pooja/daily_pooja_screen.dart';
import '../isha/isha_screen.dart';
import '../reader/reader_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  List<Category> _categories = const [];
  PoojaFlow? _morningFlow;
  PoojaFlow? _eveningFlow;

  @override
  void initState() {
    super.initState();
    _loadData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioControllerProvider).playTrack('audio/home.mp3');
    });
  }

  Future<void> _loadData() async {
    final repo = ref.read(repositoryProvider);
    final categories = await repo.loadCategories();
    final morning = await repo.loadFlow('morning');
    final evening = await repo.loadFlow('evening');
    if (!mounted) return;
    setState(() {
      _categories = categories;
      _morningFlow = morning;
      _eveningFlow = evening;
    });
  }

  String _languageLabel(ChantLanguage lang) {
    switch (lang) {
      case ChantLanguage.te:
        return 'తెలుగు';
      case ChantLanguage.en:
        return 'EN';
      case ChantLanguage.both:
        return 'తె + EN';
    }
  }

  void _openFlow(PoojaFlow? flow) {
    if (flow == null) return;
    final settings = ref.read(settingsProvider);
    final initialStep =
        (settings.rememberPosition && settings.resume.flowId == flow.id)
            ? settings.resume.stepIndex
            : 0;
    ref.read(flowProvider.notifier).startFlow(flow, initialStep: initialStep);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const DailyPoojaScreen()),
    );
  }

  void _openCategory(Category category) {
    if (category.id == 'isha') {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const IshaScreen()),
      );
      return;
    }
    if (category.chants.isEmpty) return;
    final chantId = category.chants.first;
    final settings = ref.read(settingsProvider);
    if (settings.musicPerGod) {
      ref.read(audioControllerProvider).playTrack(category.music);
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          categoryId: category.id,
          chantId: chantId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final settings = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final morningCount = _morningFlow?.steps.length ?? 0;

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
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.greetingTe,
                          style: TextStyle(
                            fontFamily: 'NotoSansTelugu',
                            fontSize: 13,
                            color: colors.muted,
                          ),
                        ),
                        Text(
                          AppStrings.greetingEn,
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                      ],
                    ),
                  ),
                  _HeaderPillButton(
                    label: _languageLabel(settings.language),
                    onTap: () =>
                        ref.read(settingsProvider.notifier).cycleLanguage(),
                  ),
                  const SizedBox(width: 8),
                  _HeaderIconButton(
                    icon: isDark
                        ? Icons.wb_sunny_outlined
                        : Icons.nightlight_round_outlined,
                    tooltip: 'Toggle theme',
                    onTap: () =>
                        ref.read(settingsProvider.notifier).toggleTheme(),
                  ),
                  const SizedBox(width: 8),
                  _HeaderIconButton(
                    icon: Icons.settings_outlined,
                    tooltip: 'Settings',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gap),

              // Hero card (Morning Pooja)
              RiseIn(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    children: [
                      const SunIllustration(width: 200, height: 110),
                      const SizedBox(height: 12),
                      Text(
                        AppStrings.morningPoojaTe,
                        style: TextStyle(
                          fontFamily: 'NotoSansTelugu',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Morning Pooja · $morningCount chants',
                        style: TextStyle(
                          fontFamily: 'NotoSansTelugu',
                          fontSize: 13,
                          color: colors.muted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => _openFlow(_morningFlow),
                          child: const Text(AppStrings.begin),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.gap),

              // Evening card
              RiseIn(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.nightlight_round_outlined,
                        color: colors.icon,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          AppStrings.eveningPoojaTe,
                          style: TextStyle(
                            fontFamily: 'NotoSansTelugu',
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: colors.text,
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: () => _openFlow(_eveningFlow),
                        child: const Text(AppStrings.open),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.gap),

              // 3x2 Category Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.gap,
                  crossAxisSpacing: AppSpacing.gap,
                  childAspectRatio: 1.45,
                ),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  return CategoryTile(
                    category: cat,
                    onTap: () => _openCategory(cat),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.gap),

              // Bottom Ambience pill
              const AmbienceBar(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderPillButton extends StatelessWidget {
  const _HeaderPillButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        constraints: const BoxConstraints(
          minWidth: AppSpacing.minTapTarget,
          minHeight: AppSpacing.minTapTarget,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'NotoSansTelugu',
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: colors.text,
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: colors.surface,
        foregroundColor: colors.icon,
        minimumSize: const Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget),
        side: BorderSide(color: colors.border),
      ),
      icon: Icon(icon, size: 20),
    );
  }
}
