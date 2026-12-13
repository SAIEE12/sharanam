import '../core/strings.dart';

class Category {
  const Category({
    required this.id,
    required this.title,
    required this.icon,
    required this.music,
    required this.chants,
  });

  final String id;
  final LocalizedText title;
  final String icon;
  final String music;
  final List<String> chants;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: (json['id'] as String?) ?? '',
      title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>?),
      icon: (json['icon'] as String?) ?? 'sparkles',
      music: (json['music'] as String?) ?? 'audio/home.mp3',
      chants: (json['chants'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
