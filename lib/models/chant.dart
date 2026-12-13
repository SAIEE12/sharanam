import '../core/strings.dart';

enum ChantType { names108, verses, ghosha }

ChantType chantTypeFromString(String? value) {
  switch (value) {
    case 'names108':
      return ChantType.names108;
    case 'ghosha':
      return ChantType.ghosha;
    case 'verses':
    default:
      return ChantType.verses;
  }
}

/// Splits [text] on whitespace only, preserving Telugu conjuncts intact.
List<String> splitWords(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return const [];
  return trimmed.split(RegExp(r'\s+'));
}

class ChantLine {
  const ChantLine({required this.te, required this.en});

  final String te;
  final String en;

  factory ChantLine.fromJson(Map<String, dynamic> json) {
    return ChantLine(
      te: (json['te'] as String?) ?? '',
      en: (json['en'] as String?) ?? '',
    );
  }

  List<String> wordsFor(ChantLanguage lang) {
    switch (lang) {
      case ChantLanguage.te:
        return splitWords(te.isNotEmpty ? te : en);
      case ChantLanguage.en:
        return splitWords(en.isNotEmpty ? en : te);
      case ChantLanguage.both:
        return splitWords(te.isNotEmpty ? te : en);
    }
  }
}

class Chant {
  const Chant({
    required this.id,
    required this.type,
    required this.title,
    required this.lines,
    this.categoryId = '',
  });

  final String id;
  final ChantType type;
  final LocalizedText title;
  final List<ChantLine> lines;
  final String categoryId;

  factory Chant.fromJson(
    Map<String, dynamic> json, {
    String categoryId = '',
  }) {
    final rawLines = json['lines'] as List<dynamic>? ?? const [];
    return Chant(
      id: (json['id'] as String?) ?? '',
      type: chantTypeFromString(json['type'] as String?),
      title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>?),
      lines: rawLines
          .whereType<Map<String, dynamic>>()
          .map(ChantLine.fromJson)
          .toList(),
      categoryId: categoryId,
    );
  }
}
