import 'package:flutter/material.dart';
import '../core/colors.dart';

class WordSpan extends StatelessWidget {
  const WordSpan({
    super.key,
    required this.word,
    required this.isHighlighted,
    required this.fontSize,
  });

  final String word;
  final bool isHighlighted;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isHighlighted ? colors.highlight : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        word,
        style: TextStyle(
          fontFamily: 'NotoSerifTelugu',
          fontSize: fontSize,
          height: 1.45,
          color: isHighlighted ? colors.onHighlight : colors.text,
          fontWeight: isHighlighted ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    );
  }
}
