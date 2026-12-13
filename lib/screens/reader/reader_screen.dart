import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/colors.dart';
import '../../core/motion.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../models/chant.dart';
import '../../state/audio_controller.dart';
import '../../state/flow_controller.dart';
import '../../state/reader_controller.dart';
import '../../state/settings_provider.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/word_span.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({
    super.key,
    required this.categoryId,
    required this.chantId,
    this.inFlow = false,
  });

  final String categoryId;
  final String chantId;
  final bool inFlow;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  Chant? _chant;
  ReaderController? _controller;
  final ItemScrollController _scrollController = ItemScrollController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadChant();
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
    _controller?.dispose();
    try {
      WakelockPlus.disable();
    } catch (_) {}
    super.dispose();
  }

  Future<void> _loadChant() async {
    final repo = ref.read(repositoryProvider);
    Chant? chant;
    if (widget.categoryId.isNotEmpty) {
      chant = await repo.loadChant(widget.categoryId, widget.chantId);
    }
    chant ??= await repo.findChantById(widget.chantId);

    if (!mounted) return;

    if (chant != null) {
      final settings = ref.read(settingsProvider);
      final resume = settings.resume;
      final shouldResume =
          settings.rememberPosition && resume.chantId == chant.id;
      _controller = ReaderController(
        chant: chant,
        language: settings.language,
        initialLine: shouldResume ? resume.lineIndex : 0,
        initialWord: shouldResume ? resume.wordIndex : 0,
      );
      _controller!.addListener(_onReaderChanged);
    }

    setState(() {
      _chant = chant;
      _loading = false;
    });
  }

  void _onReaderChanged(ReaderState state) {
    if (!mounted) return;
    setState(() {});
    if (_scrollController.isAttached && _chant != null && _chant!.lines.isNotEmpty) {
      _scrollController.scrollTo(
        index: state.lineIndex,
        alignment: 0.35,
        duration: AppMotion.duration(context, AppMotion.autoScroll),
        curve: AppMotion.defaultCurve,
      );
    }
    final flowState = ref.read(flowProvider);
    ref.read(settingsProvider.notifier).saveResume(
          ResumeData(
            flowId: widget.inFlow ? flowState.flow?.id : null,
            stepIndex: widget.inFlow ? flowState.currentStepIndex : 0,
            chantId: state.chantId,
            lineIndex: state.lineIndex,
            wordIndex: state.wordIndex,
          ),
        );
  }

  void _handleNextStep() {
    final advanced = ref.read(flowProvider.notifier).advanceStep();
    if (!advanced) {
      Navigator.of(context).pop();
      return;
    }
    final nextId = ref.read(flowProvider).currentChantId;
    if (nextId == null) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          categoryId: '',
          chantId: nextId,
          inFlow: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final settings = ref.watch(settingsProvider);
    _controller?.updateLanguage(settings.language);
    final readerState = _controller?.currentState;

    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _chant == null || _chant!.lines.isEmpty
                ? _EmptyChantView(onBack: () => Navigator.of(context).pop())
                : Column(
                    children: [
                      // Top row
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screenPadding,
                          vertical: 12,
                        ),
                        child: Row(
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
                                    '${_chant!.categoryId.toUpperCase()} · ${_chant!.lines.length} ${_chant!.type == ChantType.names108 ? 'names' : 'lines'}',
                                    style: TextStyle(
                                      fontFamily: 'NotoSansTelugu',
                                      fontSize: 12,
                                      color: colors.muted,
                                    ),
                                  ),
                                  Text(
                                    _chant!.title.resolve(settings.language),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => ref
                                  .read(audioControllerProvider)
                                  .setEnabled(!settings.musicEnabled),
                              icon: Icon(
                                settings.musicEnabled
                                    ? Icons.volume_up_outlined
                                    : Icons.volume_off_outlined,
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor: colors.surface,
                                foregroundColor: colors.icon,
                                minimumSize: const Size(
                                  AppSpacing.minTapTarget,
                                  AppSpacing.minTapTarget,
                                ),
                                side: BorderSide(color: colors.border),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Progress Ring
                      ProgressRing(
                        current: (readerState?.lineIndex ?? 0) + 1,
                        total: _chant!.lines.length,
                        size: 92,
                      ),
                      const SizedBox(height: 12),

                      // Reader area
                      Expanded(
                        child: readerState?.isCompleted == true
                            ? _CompletedView(
                                inFlow: widget.inFlow &&
                                    ref.read(flowProvider).hasNextStep,
                                onNextStep: _handleNextStep,
                                onBack: () => Navigator.of(context).pop(),
                              )
                            : GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _controller?.tapAdvance(),
                                onLongPress: () => _controller?.stepBack(),
                                child: ScrollablePositionedList.builder(
                                  itemScrollController: _scrollController,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.screenPadding,
                                    vertical: 48,
                                  ),
                                  itemCount: _chant!.lines.length,
                                  itemBuilder: (context, index) {
                                    final isCurrent =
                                        index == readerState?.lineIndex;
                                    final line = _chant!.lines[index];
                                    if (!isCurrent) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        child: Container(
                                          height: 18,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: colors.skeleton,
                                            borderRadius:
                                                BorderRadius.circular(9),
                                          ),
                                        ),
                                      );
                                    }

                                    final words =
                                        line.wordsFor(settings.language);
                                    final teSize = 34.0 * settings.textScale;
                                    final enSize = 19.0 * settings.textScale;

                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 18,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Wrap(
                                            alignment: WrapAlignment.center,
                                            spacing: 4,
                                            runSpacing: 6,
                                            children: [
                                              for (var w = 0;
                                                  w < words.length;
                                                  w++)
                                                WordSpan(
                                                  word: words[w],
                                                  isHighlighted: w ==
                                                      readerState?.wordIndex,
                                                  fontSize:
                                                      settings.language ==
                                                              ChantLanguage.en
                                                          ? enSize
                                                          : teSize,
                                                ),
                                            ],
                                          ),
                                          if (settings.language ==
                                                  ChantLanguage.both &&
                                              line.en.isNotEmpty) ...[
                                            const SizedBox(height: 10),
                                            Text(
                                              line.en,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontFamily: 'NotoSerifTelugu',
                                                fontSize: enSize,
                                                color: colors.muted,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ),

                      // Hint text
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          AppStrings.tapHint,
                          style: TextStyle(
                            fontFamily: 'NotoSansTelugu',
                            fontSize: 12,
                            color: colors.muted,
                          ),
                        ),
                      ),

                      // Auto speed bar when in Auto mode
                      if (readerState?.mode == ReaderMode.auto)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenPadding,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () =>
                                    _controller?.toggleAutoPlay(),
                                icon: Icon(
                                  readerState!.isAutoPlaying
                                      ? Icons.pause
                                      : Icons.play_arrow,
                                ),
                              ),
                              Expanded(
                                child: Slider(
                                  min: 20,
                                  max: 120,
                                  divisions: 10,
                                  value: readerState.wordsPerMinute.toDouble(),
                                  label: '${readerState.wordsPerMinute} wpm',
                                  onChanged: (v) =>
                                      _controller?.setWpm(v.round()),
                                ),
                              ),
                              Text(
                                '${readerState.wordsPerMinute} wpm',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Control row
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenPadding,
                          4,
                          AppSpacing.screenPadding,
                          16,
                        ),
                        child: Row(
                          children: [
                            SegmentedButton<ReaderMode>(
                              segments: const [
                                ButtonSegment(
                                  value: ReaderMode.tap,
                                  label: Text('Tap'),
                                ),
                                ButtonSegment(
                                  value: ReaderMode.auto,
                                  label: Text('Auto'),
                                ),
                              ],
                              selected: {
                                readerState?.mode ?? ReaderMode.tap,
                              },
                              onSelectionChanged: (sel) =>
                                  _controller?.setMode(sel.first),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () => ref
                                  .read(settingsProvider.notifier)
                                  .setTextScale(settings.textScale - 0.1),
                              icon: const Text('A−'),
                              style: IconButton.styleFrom(
                                backgroundColor: colors.surface,
                                minimumSize: const Size(
                                  AppSpacing.minTapTarget,
                                  AppSpacing.minTapTarget,
                                ),
                                side: BorderSide(color: colors.border),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => ref
                                  .read(settingsProvider.notifier)
                                  .setTextScale(settings.textScale + 0.1),
                              icon: const Text('A+'),
                              style: IconButton.styleFrom(
                                backgroundColor: colors.surface,
                                minimumSize: const Size(
                                  AppSpacing.minTapTarget,
                                  AppSpacing.minTapTarget,
                                ),
                                side: BorderSide(color: colors.border),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _CompletedView extends StatelessWidget {
  const _CompletedView({
    required this.inFlow,
    required this.onNextStep,
    required this.onBack,
  });

  final bool inFlow;
  final VoidCallback onNextStep;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.completed,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: inFlow ? onNextStep : onBack,
            child: Text(inFlow ? AppStrings.nextStep : AppStrings.back),
          ),
        ],
      ),
    );
  }
}

class _EmptyChantView extends StatelessWidget {
  const _EmptyChantView({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(AppStrings.contentComingSoon),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onBack,
            child: const Text(AppStrings.back),
          ),
        ],
      ),
    );
  }
}
