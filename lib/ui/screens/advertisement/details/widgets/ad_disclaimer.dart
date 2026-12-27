import 'package:eClassify/ui/screens/widgets/expandable_text.dart';
import 'package:eClassify/ui/theme/theme_extensions.dart';
import 'package:flutter/material.dart';

class AdDisclaimer extends StatelessWidget {
  const AdDisclaimer({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: ExpandableText(
        text: text,
        maxLines: 2,
        style: context.bodySmall,
      ),
    );
  }
}
