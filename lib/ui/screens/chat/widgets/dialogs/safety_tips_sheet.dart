import 'package:eClassify/data/cubits/safety_tips_cubit.dart';
import 'package:eClassify/utils/extensions/lib/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SafetyTipsSheet {
  static Future<void> show(BuildContext context) async {
    final cubit = context.read<FetchSafetyTipsListCubit>();
    if (cubit.getList() == null) {
      await cubit.fetchSafetyTips();
    }
    if (!context.mounted) return;
    final tips = cubit.getList() ?? const [];
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            shrinkWrap: true,
            children: [
              Text(
                'safetyTips'.translate(context),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (tips.isEmpty)
                Text('safetyTips'.translate(context))
              else
                for (final tip in tips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('• ${tip.translatedName ?? ''}'),
                  ),
            ],
          ),
        );
      },
    );
  }
}
