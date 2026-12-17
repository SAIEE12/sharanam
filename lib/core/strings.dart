enum AppLanguage { te, en }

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

  String resolveApp(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.te:
        return te.isNotEmpty ? te : en;
      case AppLanguage.en:
        return en.isNotEmpty ? en : te;
    }
  }
}

class AppStrings {
  AppStrings._(this.lang);

  final AppLanguage lang;

  static AppStrings of(AppLanguage lang) => AppStrings._(lang);

  String _pick(String te, String en) => lang == AppLanguage.te ? te : en;

  static const String brandTe = 'శరణం';
  static const String brandEn = 'Sharanam';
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

  // Keys map for completeness testing
  static const Map<String, ({String te, String en})> entries = {
    'brand': (te: 'శరణం', en: 'Sharanam'),
    'tagline': (te: 'మీ దైనందిన దివ్య పూజ', en: 'Your Daily Divine Ritual'), // TODO: verify Telugu translation
    'greeting': (te: 'శుభోదయం', en: 'Good morning'),
    'morningPooja': (te: 'ఉదయ పూజ', en: 'Morning Pooja'),
    'eveningPooja': (te: 'సాయంత్ర పూజ', en: 'Evening Pooja'),
    'begin': (te: 'ప్రారంభించండి', en: 'Begin'), // TODO: verify Telugu translation
    'open': (te: 'తెరవండి', en: 'Open'), // TODO: verify Telugu translation
    'ambience': (te: 'నేపథ్య సంగీతం', en: 'Ambience'), // TODO: verify Telugu translation
    'ambienceNote': (te: 'ధ్యానం కోసం మృదువైన సంగీతం', en: 'Soft instrumental track for focus'), // TODO: verify Telugu translation
    'continueChanting': (te: 'జపం కొనసాగించండి', en: 'Continue chanting'), // TODO: verify Telugu translation
    'tapHint': (te: 'తదుపరి పదానికి వెళ్ళడానికి ఎక్కడైనా తాకండి', en: 'Tap anywhere to glide to the next word'), // TODO: verify Telugu translation
    'completed': (te: 'పూర్తయింది', en: 'Completed'), // TODO: verify Telugu translation
    'nextStep': (te: 'తదుపరి దశ', en: 'Next step'), // TODO: verify Telugu translation
    'back': (te: 'వెనుకకు', en: 'Back'), // TODO: verify Telugu translation
    'contentComingSoon': (te: 'విషయం త్వరలో వస్తుంది', en: 'Content coming soon'), // TODO: verify Telugu translation
    'welcomeHeadline': (te: 'స్వామియే శరణం అయ్యప్ప', en: 'Swamiye Saranam Ayyappa'),
    'welcomeSubtitle': (te: 'మీ పూజా మందిరానికి స్వాగతం', en: 'Welcome to your pooja space'), // TODO: verify Telugu translation
    'enterPoojaSpace': (te: 'పూజా మందిరంలోకి ప్రవేశించండి', en: 'Enter Pooja Space'),
    'shloka': (te: 'శ్లోకం', en: 'Shloka'),
    'enterPin': (te: 'పిన్ నమోదు చేయండి', en: 'Enter your PIN'),
    'userRole': (te: 'వినియోగదారు', en: 'User'), // TODO: verify Telugu translation
    'adminRole': (te: 'అడ్మిన్', en: 'Admin'), // TODO: verify Telugu translation
    'forgotPin': (te: 'పిన్ మర్చిపోయారా? అడ్మిన్‌ను రీసెట్ చేయమని అడగండి.', en: 'Forgot your PIN? Ask the admin to reset it.'), // TODO: verify Telugu translation
    'forgotAdminPin': (te: 'అడ్మిన్ పిన్ మర్చిపోయారా?', en: 'Forgot Admin PIN?'), // TODO: verify Telugu translation
    'forgotAdminWarning': (te: 'అడ్మిన్ పిన్ మర్చిపోతే, యాప్ డేటాను క్లియర్ చేయడం ఒక్కటే మార్గం. ఇది సేవ్ చేసిన పురోగతిని తొలగిస్తుంది.', en: 'If you forget the Admin PIN, the only way back is clearing app data. This erases saved progress.'), // TODO: verify Telugu translation
    'wrongPin': (te: 'తప్పు పిన్', en: 'Incorrect PIN'), // TODO: verify Telugu translation
    'lockedOut': (te: 'చాలా ప్రయత్నాలు. వేచి ఉండండి:', en: 'Too many attempts. Wait:'), // TODO: verify Telugu translation
    'setupAdminPin': (te: 'అడ్మిన్ పిన్ సెట్ చేయండి', en: 'Create Admin PIN'), // TODO: verify Telugu translation
    'confirmAdminPin': (te: 'అడ్మిన్ పిన్ నిర్ధారించండి', en: 'Confirm Admin PIN'), // TODO: verify Telugu translation
    'setupUserPin': (te: 'యూజర్ పిన్ సెట్ చేయండి', en: 'Create User PIN'), // TODO: verify Telugu translation
    'confirmUserPin': (te: 'యూజర్ పిన్ నిర్ధారించండి', en: 'Confirm User PIN'), // TODO: verify Telugu translation
    'pinsDoNotMatch': (te: 'పిన్‌లు సరిపోలలేదు. మళ్ళీ ప్రయత్నించండి.', en: 'PINs do not match. Try again.'), // TODO: verify Telugu translation
    'settings': (te: 'సెట్టింగ్స్', en: 'Settings'), // TODO: verify Telugu translation
    'appLanguage': (te: 'యాప్ భాష', en: 'App language'), // TODO: verify Telugu translation
    'chantDisplay': (te: 'మంత్రం భాష', en: 'Chant display'), // TODO: verify Telugu translation
    'appearance': (te: 'రూపం', en: 'Appearance'), // TODO: verify Telugu translation
    'textSize': (te: 'అక్షరాల పరిమాణం', en: 'Text size'), // TODO: verify Telugu translation
    'ambienceVolume': (te: 'సంగీతం శబ్దం', en: 'Ambience volume'), // TODO: verify Telugu translation
    'keepAwake': (te: 'స్క్రీన్ ఆన్‌లో ఉంచండి', en: 'Keep screen awake'), // TODO: verify Telugu translation
    'musicPerGod': (te: 'ప్రతి దేవుడికి వేరే సంగీతం', en: 'Change music with each god'), // TODO: verify Telugu translation
    'rememberStopped': (te: 'ఆపిన చోటు గుర్తుంచుకోండి', en: 'Remember where I stopped'), // TODO: verify Telugu translation
    'autoLock': (te: '10 నిమిషాల తర్వాత లాక్ చేయండి', en: 'Lock after 10 min in background'), // TODO: verify Telugu translation
    'pinDisclaimer': (te: 'పిన్ ఈ ఫోన్‌లో మాత్రమే యాప్‌ను రక్షిస్తుంది. ఇది బలమైన భద్రత కాదు.', en: 'The PIN protects the app on this phone only. It is not strong security.'), // TODO: verify Telugu translation
    'adminPanel': (te: 'అడ్మిన్ ప్యానెల్', en: 'Admin Panel'), // TODO: verify Telugu translation
    'changePins': (te: 'పిన్‌లను మార్చండి', en: 'Change PINs'), // TODO: verify Telugu translation
    'resetUserPin': (te: 'యూజర్ పిన్ రీసెట్ చేయండి', en: 'Reset user PIN'), // TODO: verify Telugu translation
    'comingSoon': (te: 'త్వరలో వస్తుంది', en: 'Coming soon'), // TODO: verify Telugu translation
  };

  String get(String key) {
    final entry = entries[key];
    if (entry == null) return key;
    return _pick(entry.te, entry.en);
  }
}
