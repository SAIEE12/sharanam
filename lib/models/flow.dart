import '../core/strings.dart';

class PoojaFlow {
  const PoojaFlow({
    required this.id,
    required this.title,
    required this.steps,
  });

  final String id;
  final LocalizedText title;
  final List<String> steps;

  factory PoojaFlow.fromJson(Map<String, dynamic> json) {
    return PoojaFlow(
      id: (json['id'] as String?) ?? '',
      title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>?),
      steps: (json['steps'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
