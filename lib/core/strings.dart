enum ChantLanguage { te, en, both }

enum AppThemePreference { light, dark, auto }

class LocalizedText {
  const LocalizedText({required this.te, required this.en});

  final String te;
  final String en;

  factory LocalizedText.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const LocalizedText(te: '', en: '');
    return LocalizedText(
      te: (json['te'] as String?) ?? '',
      en: (json['en'] as String?) ?? '',
    );
  }

  String resolve(ChantLanguage lang) {
    switch (lang) {
      case ChantLanguage.te:
        return te.isNotEmpty ? te : en;
      case ChantLanguage.en:
        return en.isNotEmpty ? en : te;
      case ChantLanguage.both:
        if (te.isNotEmpty && en.isNotEmpty) return '$te\n$en';
        return te.isNotEmpty ? te : en;
    }
  }
}

class AppStrings {
  AppStrings._();

  static const String greetingTe = 'శుభోదయం';
  static const String greetingEn = 'Good morning';
  static const String morningPoojaTe = 'ఉదయ పూజ';
  static const String eveningPoojaTe = 'సాయంత్ర పూజ';
  static const String begin = 'Begin';
  static const String open = 'Open';
  static const String ambience = 'Ambience';
  static const String ambienceNote = 'Soft instrumental track for focus';
  static const String continueChanting = 'Continue chanting';
  static const String tapHint = 'Tap anywhere to glide to the next word';
  static const String completed = 'Completed';
  static const String nextStep = 'Next step';
  static const String back = 'Back';
  static const String contentComingSoon = 'Content coming soon';
}
