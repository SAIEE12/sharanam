import '../core/strings.dart';

class PracticeStep {
  const PracticeStep({required this.text, required this.seconds});

  final LocalizedText text;
  final int seconds;

  factory PracticeStep.fromJson(Map<String, dynamic> json) {
    return PracticeStep(
      text: LocalizedText.fromJson(json['text'] as Map<String, dynamic>?),
      seconds: (json['seconds'] as num?)?.toInt() ?? 0,
    );
  }
}

class Practice {
  const Practice({
    required this.id,
    required this.title,
    required this.steps,
  });

  final String id;
  final LocalizedText title;
  final List<PracticeStep> steps;

  bool get isEmptyContent =>
      steps.isEmpty ||
      steps.every(
        (s) => s.text.te.trim().isEmpty && s.text.en.trim().isEmpty,
      );

  factory Practice.fromJson(Map<String, dynamic> json) {
    final rawSteps = json['steps'] as List<dynamic>? ?? const [];
    return Practice(
      id: (json['id'] as String?) ?? '',
      title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>?),
      steps: rawSteps
          .whereType<Map<String, dynamic>>()
          .map(PracticeStep.fromJson)
          .toList(),
    );
  }
}
