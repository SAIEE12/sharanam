import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';

import 'package:devo_app/core/strings.dart';
import 'package:devo_app/models/category.dart';
import 'package:devo_app/models/chant.dart';
import 'package:devo_app/models/flow.dart';
import 'package:devo_app/models/practice.dart';
import 'package:devo_app/state/reader_controller.dart';

void main() {
  group('Word splitter', () {
    test('splits on whitespace only and preserves Telugu conjuncts', () {
      const line = 'ఓం మహాశాస్త్రే   నమః';
      final words = splitWords(line);
      expect(words, ['ఓం', 'మహాశాస్త్రే', 'నమః']);
    });

    test('returns empty list for blank text', () {
      expect(splitWords('   '), isEmpty);
    });
  });

  group('ReaderController state machine', () {
    const chant = Chant(
      id: 'ayyappa-108',
      type: ChantType.names108,
      title: LocalizedText(te: 'అయ్యప్ప', en: 'Ayyappa'),
      lines: [
        ChantLine(te: 'ఓం మహాశాస్త్రే నమః', en: 'Om Mahaashaastre Namah'),
        ChantLine(te: 'ఓం శివపుత్రాయ నమః', en: 'Om Shivaputraaya Namah'),
      ],
    );

    test('tapAdvance moves word by word and line by line to completion', () {
      final controller = ReaderController(
        chant: chant,
        language: ChantLanguage.te,
      );
      expect(controller.state.lineIndex, 0);
      expect(controller.state.wordIndex, 0);

      controller.tapAdvance();
      expect(controller.state.wordIndex, 1);

      controller.tapAdvance();
      expect(controller.state.wordIndex, 2);

      // End of line 0 -> moves to line 1, word 0
      controller.tapAdvance();
      expect(controller.state.lineIndex, 1);
      expect(controller.state.wordIndex, 0);

      controller.tapAdvance();
      controller.tapAdvance();
      controller.tapAdvance();
      expect(controller.state.isCompleted, isTrue);

      // Long press steps back from completed
      controller.stepBack();
      expect(controller.state.isCompleted, isFalse);
      expect(controller.state.lineIndex, 1);
      expect(controller.state.wordIndex, 2);
      controller.dispose();
    });

    test('setWpm clamps between 20 and 120', () {
      final controller = ReaderController(
        chant: chant,
        language: ChantLanguage.te,
      );
      controller.setWpm(10);
      expect(controller.state.wordsPerMinute, 20);
      controller.setWpm(200);
      expect(controller.state.wordsPerMinute, 120);
      controller.dispose();
    });
  });

  group('JSON parsing', () {
    test('parses Category, Chant, PoojaFlow, and Practice', () {
      final catJson = jsonDecode(
        '{"id":"ayyappa","title":{"te":"అయ్యప్ప","en":"Ayyappa"},"icon":"hill_star","music":"audio/ayyappa.mp3","chants":["ayyappa-108"]}',
      ) as Map<String, dynamic>;
      final cat = Category.fromJson(catJson);
      expect(cat.id, 'ayyappa');
      expect(cat.chants, ['ayyappa-108']);

      final chantJson = jsonDecode(
        '{"id":"ayyappa-108","type":"names108","title":{"te":"అయ్యప్ప","en":"Ayyappa"},"lines":[{"te":"ఓం మహాశాస్త్రే నమః","en":"Om Mahaashaastre Namah"}]}',
      ) as Map<String, dynamic>;
      final chant = Chant.fromJson(chantJson);
      expect(chant.type, ChantType.names108);
      expect(chant.lines.length, 1);

      final flowJson = jsonDecode(
        '{"id":"morning","title":{"te":"ఉదయ పూజ","en":"Morning Pooja"},"steps":["ayyappa-108"]}',
      ) as Map<String, dynamic>;
      final flow = PoojaFlow.fromJson(flowJson);
      expect(flow.steps, ['ayyappa-108']);

      final practiceJson = jsonDecode(
        '{"id":"shambhavi-mudra","title":{"te":"","en":"Shambhavi Mudra"},"steps":[{"text":{"te":"","en":""},"seconds":0}]}',
      ) as Map<String, dynamic>;
      final practice = Practice.fromJson(practiceJson);
      expect(practice.isEmptyContent, isTrue);
    });
  });
}
