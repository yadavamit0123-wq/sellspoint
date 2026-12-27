import 'package:eClassify/data/repositories/chat_safety_repository.dart';
import 'package:eClassify/utils/extensions/lib/translate.dart';
import 'package:eClassify/utils/helper_utils.dart';
import 'package:flutter/material.dart';

class AiChatSheet {
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _AiChatBody(),
    );
  }
}

class _AiChatBody extends StatefulWidget {
  const _AiChatBody();

  @override
  State<_AiChatBody> createState() => _AiChatBodyState();
}

class _AiChatBodyState extends State<_AiChatBody> {
  final _controller = TextEditingController();
  String? _reply;
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final message = _controller.text.trim();
    if (message.isEmpty || _loading) return;
    setState(() {
      _loading = true;
      _reply = null;
    });
    final reply = await ChatSafetyRepository.instance.askChat(message);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _reply = reply;
    });
    if (reply == null) {
      HelperUtils.showSnackBarMessage(
        context,
        'somethingWentWrong'.translate(context),
      );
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'aiChat'.translate(context),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'aiChatHint'.translate(context),
              ),
              onSubmitted: (_) => _ask(),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loading ? null : _ask,
              child: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('submit'.translate(context)),
            ),
            if (_reply != null) ...[
              const SizedBox(height: 12),
              Text(_reply!),
            ],
          ],
        ),
      ),
    );
  }
}
