import 'package:eClassify/ui/screens/widgets/phone_input.dart';
import 'package:eClassify/ui/theme/theme.dart';
import 'package:eClassify/utils/extensions/extensions.dart';
import 'package:eClassify/utils/hive_utils.dart';
import 'package:flutter/material.dart';

/// Shows recently used mobile numbers under the phone field.
class CachedPhoneSuggestions extends StatelessWidget {
  const CachedPhoneSuggestions({required this.controller, super.key});

  final PhoneInputController controller;

  @override
  Widget build(BuildContext context) {
    final phones = HiveUtils.getCachedPhones();
    if (phones.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'recentMobileNumbers'.translate(context),
            style: TextStyle(
              fontSize: context.font.small,
              color: context.color.textColorDark.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: phones.map((phone) {
              final label =
                  '+${phone['phoneCode']} ${phone['number']}';
              return ActionChip(
                label: Text(label),
                onPressed: () {
                  controller.applyCachedNumber(
                    number: phone['number'] ?? '',
                    phoneCode: phone['phoneCode'] ?? '',
                    regionCode: phone['regionCode'] ?? '',
                  );
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
