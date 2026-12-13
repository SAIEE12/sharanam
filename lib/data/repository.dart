import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/category.dart';
import '../models/chant.dart';
import '../models/flow.dart';
import '../models/practice.dart';

class ChantRepository {
  ChantRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  Future<List<Category>> loadCategories() async {
    try {
      final raw = await _bundle.loadString('assets/data/categories.json');
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Category.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<Chant?> loadChant(String categoryId, String chantId) async {
    try {
      final raw = await _bundle
          .loadString('assets/data/chants/$categoryId/$chantId.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return Chant.fromJson(decoded, categoryId: categoryId);
    } catch (_) {
      return null;
    }
  }

  Future<Chant?> findChantById(String chantId) async {
    final categories = await loadCategories();
    for (final cat in categories) {
      if (cat.chants.contains(chantId)) {
        return loadChant(cat.id, chantId);
      }
    }
    return null;
  }

  Future<PoojaFlow?> loadFlow(String flowId) async {
    try {
      final raw = await _bundle.loadString('assets/data/flows/$flowId.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return PoojaFlow.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<Practice?> loadPractice(String practiceId) async {
    try {
      final raw =
          await _bundle.loadString('assets/data/practices/$practiceId.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return Practice.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }
}
