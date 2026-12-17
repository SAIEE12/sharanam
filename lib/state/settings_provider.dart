import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/strings.dart';
import '../data/repository.dart';

class ResumeData {
  const ResumeData({
    this.flowId,
    this.stepIndex = 0,
    this.chantId,
    this.lineIndex = 0,
    this.wordIndex = 0,
  });

  final String? flowId;
  final int stepIndex;
  final String? chantId;
  final int lineIndex;
  final int wordIndex;
}

class SettingsState {
  const SettingsState({
    this.appLanguage = AppLanguage.te,
    this.language = ChantLanguage.both,
    this.themePreference = AppThemePreference.light,
    this.textScale = 1.0,
    this.volume = 0.6,
    this.musicEnabled = true,
    this.musicPerGod = true,
    this.keepAwake = true,
    this.rememberPosition = true,
    this.autoLock = true,
    this.resume = const ResumeData(),
  });

  final AppLanguage appLanguage;
  final ChantLanguage language;
  final AppThemePreference themePreference;
  final double textScale;
  final double volume;
  final bool musicEnabled;
  final bool musicPerGod;
  final bool keepAwake;
  final bool rememberPosition;
  final bool autoLock;
  final ResumeData resume;

  ThemeMode get themeMode {
    switch (themePreference) {
      case AppThemePreference.light:
        return ThemeMode.light;
      case AppThemePreference.dark:
        return ThemeMode.dark;
      case AppThemePreference.auto:
        return ThemeMode.system;
    }
  }

  SettingsState copyWith({
    AppLanguage? appLanguage,
    ChantLanguage? language,
    AppThemePreference? themePreference,
    double? textScale,
    double? volume,
    bool? musicEnabled,
    bool? musicPerGod,
    bool? keepAwake,
    bool? rememberPosition,
    bool? autoLock,
    ResumeData? resume,
  }) {
    return SettingsState(
      appLanguage: appLanguage ?? this.appLanguage,
      language: language ?? this.language,
      themePreference: themePreference ?? this.themePreference,
      textScale: textScale ?? this.textScale,
      volume: volume ?? this.volume,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      musicPerGod: musicPerGod ?? this.musicPerGod,
      keepAwake: keepAwake ?? this.keepAwake,
      rememberPosition: rememberPosition ?? this.rememberPosition,
      autoLock: autoLock ?? this.autoLock,
      resume: resume ?? this.resume,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier(this._prefs) : super(_loadFromPrefs(_prefs));

  final SharedPreferences? _prefs;

  static SettingsState _loadFromPrefs(SharedPreferences? prefs) {
    if (prefs == null) return const SettingsState();
    final appLangIdx = prefs.getInt('appLanguage') ?? AppLanguage.te.index;
    final langIdx = prefs.getInt('language') ?? ChantLanguage.both.index;
    final themeIdx =
        prefs.getInt('themePreference') ?? AppThemePreference.light.index;
    return SettingsState(
      appLanguage: AppLanguage.values[appLangIdx.clamp(0, AppLanguage.values.length - 1)],
      language: ChantLanguage.values[langIdx.clamp(0, ChantLanguage.values.length - 1)],
      themePreference: AppThemePreference
          .values[themeIdx.clamp(0, AppThemePreference.values.length - 1)],
      textScale: (prefs.getDouble('textScale') ?? 1.0).clamp(0.8, 1.6),
      volume: (prefs.getDouble('volume') ?? 0.6).clamp(0.0, 1.0),
      musicEnabled: prefs.getBool('musicEnabled') ?? true,
      musicPerGod: prefs.getBool('musicPerGod') ?? true,
      keepAwake: prefs.getBool('keepAwake') ?? true,
      rememberPosition: prefs.getBool('rememberPosition') ?? true,
      autoLock: prefs.getBool('autoLock') ?? true,
      resume: ResumeData(
        flowId: prefs.getString('resume_flowId'),
        stepIndex: prefs.getInt('resume_stepIndex') ?? 0,
        chantId: prefs.getString('resume_chantId'),
        lineIndex: prefs.getInt('resume_lineIndex') ?? 0,
        wordIndex: prefs.getInt('resume_wordIndex') ?? 0,
      ),
    );
  }

  void setAppLanguage(AppLanguage lang) {
    state = state.copyWith(appLanguage: lang);
    _prefs?.setInt('appLanguage', lang.index);
  }

  void setAutoLock(bool enabled) {
    state = state.copyWith(autoLock: enabled);
    _prefs?.setBool('autoLock', enabled);
  }

  void setLanguage(ChantLanguage lang) {
    state = state.copyWith(language: lang);
    _prefs?.setInt('language', lang.index);
  }

  void cycleLanguage() {
    final next = ChantLanguage
        .values[(state.language.index + 1) % ChantLanguage.values.length];
    setLanguage(next);
  }

  void setThemePreference(AppThemePreference pref) {
    state = state.copyWith(themePreference: pref);
    _prefs?.setInt('themePreference', pref.index);
  }

  void toggleTheme() {
    final next = state.themePreference == AppThemePreference.dark
        ? AppThemePreference.light
        : AppThemePreference.dark;
    setThemePreference(next);
  }

  void setTextScale(double scale) {
    final clamped = scale.clamp(0.8, 1.6);
    state = state.copyWith(textScale: clamped);
    _prefs?.setDouble('textScale', clamped);
  }

  void setVolume(double volume) {
    final clamped = volume.clamp(0.0, 1.0);
    state = state.copyWith(volume: clamped);
    _prefs?.setDouble('volume', clamped);
  }

  void setMusicEnabled(bool enabled) {
    state = state.copyWith(musicEnabled: enabled);
    _prefs?.setBool('musicEnabled', enabled);
  }

  void setMusicPerGod(bool enabled) {
    state = state.copyWith(musicPerGod: enabled);
    _prefs?.setBool('musicPerGod', enabled);
  }

  void setKeepAwake(bool enabled) {
    state = state.copyWith(keepAwake: enabled);
    _prefs?.setBool('keepAwake', enabled);
  }

  void setRememberPosition(bool enabled) {
    state = state.copyWith(rememberPosition: enabled);
    _prefs?.setBool('rememberPosition', enabled);
  }

  void saveResume(ResumeData resume) {
    if (!state.rememberPosition) return;
    state = state.copyWith(resume: resume);
    if (resume.flowId != null) {
      _prefs?.setString('resume_flowId', resume.flowId!);
    }
    _prefs?.setInt('resume_stepIndex', resume.stepIndex);
    if (resume.chantId != null) {
      _prefs?.setString('resume_chantId', resume.chantId!);
    }
    _prefs?.setInt('resume_lineIndex', resume.lineIndex);
    _prefs?.setInt('resume_wordIndex', resume.wordIndex);
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

final repositoryProvider = Provider<ChantRepository>((ref) => ChantRepository());

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsNotifier(prefs);
});
