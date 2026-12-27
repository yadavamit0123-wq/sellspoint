import 'dart:async';

import 'package:eClassify/utils/extensions/extensions.dart';
import 'package:eClassify/utils/helper_utils.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Device speech-to-text helper. Search still uses the existing item search API.
class VoiceSearch {
  VoiceSearch._();

  static final SpeechToText _speech = SpeechToText();
  static Completer<String?>? _active;
  static String _latest = '';
  static bool _initialized = false;

  static void _finish(String? value) {
    final completer = _active;
    if (completer != null && !completer.isCompleted) {
      completer.complete(value);
    }
  }

  static Future<bool> _ensureReady() async {
    if (_initialized && _speech.isAvailable) return true;
    final ready = await _speech.initialize(
      onError: (_) {
        _finish(_latest.isEmpty ? null : _latest);
      },
      onStatus: (status) {
        if (status == 'done') {
          _finish(_latest.isEmpty ? null : _latest);
        } else if (status == 'notListening' && _latest.isNotEmpty) {
          _finish(_latest);
        }
      },
    );
    _initialized = ready;
    return ready;
  }

  static Future<String?> listen(
    BuildContext context, {
    ValueChanged<String>? onPartial,
  }) async {
    try {
      final ready = await _ensureReady();
      if (!ready) {
        if (context.mounted) {
          HelperUtils.showSnackBarMessage(
            context,
            'voiceSearchUnavailable'.translate(context),
          );
        }
        return null;
      }

      if (!context.mounted) return null;

      _latest = '';
      _active = Completer<String?>();

      await _speech.listen(
        onResult: (result) {
          _latest = result.recognizedWords.trim();
          if (_latest.isNotEmpty) {
            onPartial?.call(_latest);
          }
          if (result.finalResult) {
            _finish(_latest.isEmpty ? null : _latest);
          }
        },
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.search,
          listenFor: const Duration(seconds: 8),
          pauseFor: const Duration(seconds: 2),
        ),
      );

      if (context.mounted) {
        HelperUtils.showSnackBarMessage(
          context,
          'voiceSearchListening'.translate(context),
        );
      }

      final spoken = await _active!.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () => _latest.isEmpty ? null : _latest,
      );
      await _speech.stop();
      _active = null;

      if ((spoken == null || spoken.isEmpty) && context.mounted) {
        HelperUtils.showSnackBarMessage(
          context,
          'voiceSearchNoSpeech'.translate(context),
        );
      }
      return spoken;
    } catch (_) {
      await stop();
      if (context.mounted) {
        HelperUtils.showSnackBarMessage(
          context,
          'voiceSearchUnavailable'.translate(context),
        );
      }
      return null;
    }
  }

  static Future<void> stop() async {
    _finish(_latest.isEmpty ? null : _latest);
    _active = null;
    if (_speech.isListening) {
      await _speech.stop();
    }
  }
}
