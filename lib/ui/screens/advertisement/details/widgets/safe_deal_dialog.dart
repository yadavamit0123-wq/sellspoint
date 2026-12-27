import 'package:eClassify/data/repositories/chat_safety_repository.dart';
import 'package:eClassify/utils/extensions/lib/translate.dart';
import 'package:flutter/material.dart';

class SafeDealDialog {
  static bool acknowledged = false;

  static Future<bool> confirm(BuildContext context) async {
    final tips = await ChatSafetyRepository.instance.safeDealTips();
    if (tips.isEmpty || !context.mounted) {
      acknowledged = true;
      return true;
    }

    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('safeDeal'.translate(context)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final tip in tips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('• $tip'),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('cancel'.translate(context)),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('continue'.translate(context)),
            ),
          ],
        );
      },
    );
    acknowledged = proceed ?? false;
    return acknowledged;
  }
}
