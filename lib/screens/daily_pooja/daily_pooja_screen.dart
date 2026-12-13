import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/colors.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../models/chant.dart';
import '../../state/flow_controller.dart';
import '../../state/settings_provider.dart';
import '../../widgets/ambience_bar.dart';
import '../../widgets/step_card.dart';
import '../reader/reader_screen.dart';

class DailyPoojaScreen extends ConsumerStatefulWidget {
  const DailyPoojaScreen({super.key});

  @override
  ConsumerState<DailyPoojaScreen> createState() => _DailyPoojaScreenState();
}

class _DailyPoojaScreenState extends ConsumerState<DailyPoojaScreen> {
  final Map<String, Chant?> _chants = {};

  @override
  void initState() {
    super.initState();
    _loadStepChants();
    _applyWakelock();
  }

  Future<void> _applyWakelock() async {
    if (ref.read(settingsProvider).keepAwake) {
      try {
        await WakelockPlus.enable();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    try {
      WakelockPlus.disable();
    } catch (_) {}
    super.dispose();
  }

  Future<void> _loadStepChants() async {
    final flow = ref.read(flowProvider).flow;
    if (flow == null) return;
    final repo = ref.read(repositoryProvider);
    for (final stepId in flow.steps) {
      final chant = await repo.findChantById(stepId);
      if (mounted) {
        setState(() => _chants[stepId] = chant);
      }
    }
  }

  void _openStep(int index) {
    final flowState = ref.read(flowProvider);
    final flow = flowState.flow;
    if (flow == null || index < 0 || index >= flow.steps.length) return;
    ref.read(flowProvider.notifier).setStep(index);
    final chantId = flow.steps[index];
    final chant = _chants[chantId];

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          categoryId: chant?.categoryId ?? '',
          chantId: chantId,
          inFlow: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final flowState = ref.watch(flowProvider);
    final flow = flowState.flow;
    final steps = flow?.steps ?? const [];
    final currentIdx = flowState.currentStepIndex;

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
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step ${steps.isEmpty ? 0 : currentIdx + 1} of ${steps.length}',
                          style: TextStyle(
                            fontFamily: 'NotoSansTelugu',
                            fontSize: 13,
                            color: colors.muted,
                          ),
                        ),
                        Text(
                          flow?.title.te.isNotEmpty == true
                              ? '${flow!.title.en} · ${flow.title.te}'
                              : (flow?.title.en ?? 'Daily Pooja'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gap),
              Expanded(
                child: ListView.separated(
                  itemCount: steps.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final stepId = steps[index];
                    final chant = _chants[stepId];
                    final status = index < currentIdx
                        ? StepStatus.done
                        : index == currentIdx
                            ? StepStatus.current
                            : StepStatus.next;
                    final title = chant?.title.en.isNotEmpty == true
                        ? chant!.title.en
                        : stepId;
                    final lineCount = chant?.lines.length ?? 0;
                    final subtitle = status == StepStatus.current
                        ? 'Now · 1 of $lineCount'
                        : '$lineCount lines';

                    return StepCard(
                      title: title,
                      subtitle: subtitle,
                      status: status,
                      onTap: () => _openStep(index),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.gap),
              FilledButton(
                onPressed: steps.isEmpty ? null : () => _openStep(currentIdx),
                child: const Text(AppStrings.continueChanting),
              ),
              const SizedBox(height: 12),
              const AmbienceBar(),
            ],
          ),
        ),
      ),
    );
  }
}
