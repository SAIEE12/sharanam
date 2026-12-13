import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/strings.dart';
import '../models/chant.dart';

enum ReaderMode { tap, auto }

class ReaderState {
  const ReaderState({
    required this.chantId,
    this.lineIndex = 0,
    this.wordIndex = 0,
    this.mode = ReaderMode.tap,
    this.wordsPerMinute = 50,
    this.isAutoPlaying = false,
    this.isCompleted = false,
  });

  final String chantId;
  final int lineIndex;
  final int wordIndex;
  final ReaderMode mode;
  final int wordsPerMinute;
  final bool isAutoPlaying;
  final bool isCompleted;

  ReaderState copyWith({
    String? chantId,
    int? lineIndex,
    int? wordIndex,
    ReaderMode? mode,
    int? wordsPerMinute,
    bool? isAutoPlaying,
    bool? isCompleted,
  }) {
    return ReaderState(
      chantId: chantId ?? this.chantId,
      lineIndex: lineIndex ?? this.lineIndex,
      wordIndex: wordIndex ?? this.wordIndex,
      mode: mode ?? this.mode,
      wordsPerMinute: wordsPerMinute ?? this.wordsPerMinute,
      isAutoPlaying: isAutoPlaying ?? this.isAutoPlaying,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class ReaderController extends StateNotifier<ReaderState> {
  ReaderController({
    required Chant chant,
    required ChantLanguage language,
    int initialLine = 0,
    int initialWord = 0,
  })  : _chant = chant,
        _language = language,
        super(
          ReaderState(
            chantId: chant.id,
            lineIndex: chant.lines.isEmpty
                ? 0
                : initialLine.clamp(0, chant.lines.length - 1),
            wordIndex: initialWord,
            isCompleted: chant.lines.isEmpty,
          ),
        );

  final Chant _chant;
  ChantLanguage _language;
  Timer? _autoTimer;

  ReaderState get currentState => state;

  void updateLanguage(ChantLanguage language) {
    _language = language;
  }

  List<String> _wordsAt(int lineIdx) {
    if (lineIdx < 0 || lineIdx >= _chant.lines.length) return const [];
    return _chant.lines[lineIdx].wordsFor(_language);
  }

  void tapAdvance() {
    if (_chant.lines.isEmpty || state.isCompleted) return;

    final currentWords = _wordsAt(state.lineIndex);
    if (state.wordIndex + 1 < currentWords.length) {
      state = state.copyWith(wordIndex: state.wordIndex + 1);
      return;
    }

    if (state.lineIndex + 1 < _chant.lines.length) {
      state = state.copyWith(
        lineIndex: state.lineIndex + 1,
        wordIndex: 0,
      );
      return;
    }

    stopAuto();
    state = state.copyWith(isCompleted: true);
  }

  void stepBack() {
    if (_chant.lines.isEmpty) return;

    if (state.isCompleted) {
      final lastLine = _chant.lines.length - 1;
      final lastWords = _wordsAt(lastLine);
      state = state.copyWith(
        isCompleted: false,
        lineIndex: lastLine,
        wordIndex: lastWords.isEmpty ? 0 : lastWords.length - 1,
      );
      return;
    }

    if (state.wordIndex > 0) {
      state = state.copyWith(wordIndex: state.wordIndex - 1);
      return;
    }

    if (state.lineIndex > 0) {
      final prevLine = state.lineIndex - 1;
      final prevWords = _wordsAt(prevLine);
      state = state.copyWith(
        lineIndex: prevLine,
        wordIndex: prevWords.isEmpty ? 0 : prevWords.length - 1,
      );
    }
  }

  void setMode(ReaderMode mode) {
    if (mode == ReaderMode.tap) {
      stopAuto();
      state = state.copyWith(mode: mode, isAutoPlaying: false);
    } else {
      state = state.copyWith(mode: mode, isAutoPlaying: true);
      _startAutoTimer();
    }
  }

  void toggleAutoPlay() {
    if (state.mode != ReaderMode.auto) {
      setMode(ReaderMode.auto);
      return;
    }
    if (state.isAutoPlaying) {
      stopAuto();
    } else {
      state = state.copyWith(isAutoPlaying: true);
      _startAutoTimer();
    }
  }

  void setWpm(int wpm) {
    final clamped = wpm.clamp(20, 120);
    state = state.copyWith(wordsPerMinute: clamped);
    if (state.isAutoPlaying) {
      _startAutoTimer();
    }
  }

  void stopAuto() {
    _autoTimer?.cancel();
    _autoTimer = null;
    if (state.isAutoPlaying) {
      state = state.copyWith(isAutoPlaying: false);
    }
  }

  void _startAutoTimer() {
    _autoTimer?.cancel();
    final intervalMs = (60000 / state.wordsPerMinute).round();
    _autoTimer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (state.isCompleted) {
        stopAuto();
      } else {
        tapAdvance();
      }
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }
}
