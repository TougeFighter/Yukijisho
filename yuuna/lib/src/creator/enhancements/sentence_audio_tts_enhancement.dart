import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:yuuna/creator.dart';
import 'package:yuuna/models.dart';
import 'package:yuuna/utils.dart';

/// An enhancement that generates sentence audio using text-to-speech from the
/// text of the [SentenceField].
class SentenceAudioTtsEnhancement extends AudioEnhancement {
  /// Initialise this enhancement with the hardset parameters.
  SentenceAudioTtsEnhancement()
      : super(
          uniqueKey: key,
          label: 'TTS Sentence Audio',
          description:
              'Generate sentence audio from the sentence text with '
              'text-to-speech.',
          icon: Icons.record_voice_over,
          field: AudioSentenceField.instance,
        );

  /// Used to identify this enhancement.
  static const String key = 'sentence_audio_tts';

  final http.Client _client = http.Client();

  @override
  Future<void> enhanceCreatorParams({
    required BuildContext context,
    required WidgetRef ref,
    required AppModel appModel,
    required CreatorModel creatorModel,
    required EnhancementTriggerCause cause,
  }) async {
    AudioExportField audioField = field as AudioExportField;
    String text =
        creatorModel.getFieldController(SentenceField.instance).text.trim();
    if (text.isEmpty) {
      Fluttertoast.showToast(
        msg: t.no_text_to_search,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }

    await audioField.setAudio(
      appModel: appModel,
      creatorModel: creatorModel,
      newAutoCannotOverride: false,
      cause: cause,
      generateAudio: () async {
        return _fetchTtsAudio(
          appModel: appModel,
          text: text,
        );
      },
    );
  }

  /// Fetch speech audio for the given sentence text.
  Future<File?> _fetchTtsAudio({
    required AppModel appModel,
    required String text,
  }) async {
    String languageCode = appModel.targetLanguage.languageCode;
    String tl = languageCode == 'zh' ? 'zh-CN' : languageCode;
    List<String> chunks = _splitText(text);
    if (chunks.isEmpty) {
      return null;
    }

    List<int> bytes = [];
    for (String chunk in chunks) {
      final uri = Uri.https(
        'translate.google.com',
        '/translate_tts',
        <String, String>{
          'ie': 'UTF-8',
          'q': chunk,
          'tl': tl,
          'client': 'tw-ob',
        },
      );
      try {
        final response = await _client.get(uri, headers: const {
          'User-Agent': 'Mozilla/5.0 (Android) AppleWebKit/537.36',
        }).timeout(const Duration(seconds: 15));
        if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
          debugPrint(
              'Sentence TTS failed: HTTP ${response.statusCode} for "$chunk"');
          return null;
        }
        bytes.addAll(response.bodyBytes);
      } catch (error) {
        debugPrint('Sentence TTS failed for "$chunk": $error');
        return null;
      }
    }

    try {
      Directory supportDir = await getApplicationSupportDirectory();
      String ttsPath = '${supportDir.path}/sentenceTts';
      Directory ttsDir = Directory(ttsPath);
      if (ttsDir.existsSync()) {
        ttsDir.deleteSync(recursive: true);
      }
      ttsDir.createSync(recursive: true);

      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      File file = File('$ttsPath/sentence-$timestamp.mp3');
      await file.writeAsBytes(bytes, flush: true);
      return file;
    } catch (error) {
      debugPrint('Sentence TTS save failed: $error');
      return null;
    }
  }

  /// Split text into chunks under the request length limit of the TTS
  /// endpoint, preferring sentence boundaries.
  List<String> _splitText(String text, {int maxLength = 180}) {
    List<String> chunks = [];
    String normalized = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    int start = 0;
    while (start < normalized.length) {
      int end = min(start + maxLength, normalized.length);
      if (end < normalized.length) {
        String candidate = normalized.substring(start, end);
        int cut = -1;
        for (int i = candidate.length - 1; i > 20; i--) {
          if ('.!?。！？；;、,，'.contains(candidate[i])) {
            cut = i + 1;
            break;
          }
        }
        if (cut > 0) {
          end = start + cut;
        }
      }
      String chunk = normalized.substring(start, end).trim();
      if (chunk.isNotEmpty) {
        chunks.add(chunk);
      }
      start = end;
    }
    return chunks;
  }

  @override
  Future<File?> fetchAudio({
    required AppModel appModel,
    required BuildContext context,
    required String term,
    required String reading,
  }) async {
    return _fetchTtsAudio(appModel: appModel, text: term);
  }
}
