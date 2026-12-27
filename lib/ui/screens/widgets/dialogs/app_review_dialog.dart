import 'package:eClassify/ui/theme/theme.dart';
import 'package:eClassify/ui/theme/theme_extensions.dart';
import 'package:eClassify/utils/app_icons.dart';
import 'package:eClassify/utils/constant.dart';
import 'package:eClassify/utils/extensions/extensions.dart';
import 'package:flutter/material.dart';

enum AppReviewAction { later, exit, rate }

class AppReviewDialog {
  static Future<AppReviewAction?> show(BuildContext context) {
    return showDialog<AppReviewAction>(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: context.color.secondaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          insetPadding: EdgeInsets.symmetric(
            horizontal: Constant.horizontalPadding * 2,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppIcons.star,
                  size: 42,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'rateAppTitle'.translate(context),
                  style: context.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'rateAppMessage'.translate(context),
                  style: context.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () =>
                            Navigator.pop(context, AppReviewAction.later),
                        child: Text('later'.translate(context)),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () =>
                            Navigator.pop(context, AppReviewAction.exit),
                        child: Text('exitApp'.translate(context)),
                      ),
                    ),
                    Expanded(
                      child: FilledButton(
                        onPressed: () =>
                            Navigator.pop(context, AppReviewAction.rate),
                        child: Text('rateUs'.translate(context)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
