import 'package:eClassify/data/cubits/report/report_reason_cubit.dart';
import 'package:eClassify/data/repositories/chat_safety_repository.dart';
import 'package:eClassify/utils/extensions/lib/translate.dart';
import 'package:eClassify/utils/helper_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserReportSheet {
  static Future<void> show(BuildContext context, {required int userId}) async {
    final cubit = context.read<ReportReasonCubit>();
    if (cubit.state is! ReportReasonSuccess) {
      cubit.getReasons();
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return BlocProvider.value(
          value: cubit,
          child: _UserReportBody(userId: userId),
        );
      },
    );
  }
}

class _UserReportBody extends StatefulWidget {
  const _UserReportBody({required this.userId});

  final int userId;

  @override
  State<_UserReportBody> createState() => _UserReportBodyState();
}

class _UserReportBodyState extends State<_UserReportBody> {
  final _message = TextEditingController();
  int? _reasonId;
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    if (_reasonId == null && _message.text.trim().isEmpty) {
      HelperUtils.showSnackBarMessage(
        context,
        'writeReasonHere'.translate(context),
      );
      return;
    }
    setState(() => _sending = true);
    try {
      await ChatSafetyRepository.instance.reportUser(
        reportedUserId: widget.userId,
        reasonId: _reasonId,
        message: _message.text.trim().isEmpty ? null : _message.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      HelperUtils.showSnackBarMessage(
        context,
        'userReported'.translate(context),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      HelperUtils.showSnackBarMessage(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
        ),
        child: BlocBuilder<ReportReasonCubit, ReportReasonState>(
          builder: (context, state) {
            if (state is ReportReasonFailure) {
              return Text(state.errorMessage);
            }
            if (state is! ReportReasonSuccess) {
              return const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'reportUser'.translate(context),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                for (final reason in state.reasons)
                  RadioListTile<int>(
                    value: reason.id,
                    groupValue: _reasonId,
                    title: Text(reason.reason.localized),
                    onChanged: (value) => setState(() => _reasonId = value),
                  ),
                TextField(
                  controller: _message,
                  decoration: InputDecoration(
                    hintText: 'writeReasonHere'.translate(context),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _sending ? null : _submit,
                  child: Text('submit'.translate(context)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
