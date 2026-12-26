import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:yuuna/creator.dart';
import 'package:yuuna/language.dart';
import 'package:yuuna/models.dart';
import 'package:html/parser.dart' as parser;
import 'package:html/dom.dart' as dom;
import 'package:http/http.dart' as http;
import 'package:yuuna/pages.dart';

/// An entity used to neatly return and organise results fetched from Forvo.
class ForvoResult {
  /// Define a result with the given parameters.
  ForvoResult({
    required this.audioUrl,
    required this.contributor,
  });

  /// The URL of the audio recording.
  String audioUrl;

  /// The contributor to attribute the recording to.
  String contributor;
}

/// An enhancement for fetching audio from Forvo.
class ForvoAudioEnhancement extends AudioEnhancement {
  /// Initialise this enhancement with the hardset parameters.
  ForvoAudioEnhancement()
      : super(
          uniqueKey: key,
          label: 'Forvo Audio',
          description: 'Get word audio from Forvo.',
          icon: Icons.spatial_audio_off,
          field: AudioField.instance,
        );

  /// Used to identify this enhancement and to allow a constant value for the
  /// default mappings value of [AnkiMapping].
  static const String key = 'forvo_audio';

  final Map<String, List<ForvoResult>> _forvoCache = {};

  /// Client used to communicate with Forvo.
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
    String? searchTerm;

    if (cause != EnhancementTriggerCause.auto) {
      searchTerm = audioField.getSearchTermWithFallback(
        appModel: appModel,
        creatorModel: creatorModel,
        fallbackSearchTerms: [
          TermField.instance,
          ReadingField.instance,
        ],
      );
    } else {
      searchTerm = creatorModel.getFieldController(TermField.instance).text;

      if (searchTerm.trim().isEmpty) {
        debugPrint('Term audio auto skipped: empty term');
        return;
      }
    }

    if (searchTerm == null || searchTerm.trim().isEmpty) {
      return;
    }

    if (appModel.targetLanguage is ChineseLanguage) {
      // Forvo does not reliably provide Chinese pronunciations, so use the
      // same Mandarin TTS as the dictionary "play audio" action for both
      // automatic and manual term audio.
      File? ttsFile = await _fetchChineseTtsAudio(searchTerm);
      await audioField.setAudio(
        appModel: appModel,
        creatorModel: creatorModel,
        searchTerm: searchTerm,
        newAutoCannotOverride: false,
        cause: cause,
        generateAudio: () async {
          return ttsFile;
        },
      );
      return;
    }

    List<ForvoResult> results = await getForvoResults(
      appModel: appModel,
      searchTerm: searchTerm,
    );

    if (cause != EnhancementTriggerCause.manual) {
      if (results.isNotEmpty) {
        int index = 0;
        ForvoResult result = results[index];

        Directory appDirDoc = await getApplicationDocumentsDirectory();
        String forvoAudioPath = '${appDirDoc.path}/forvoAudio';
        Directory forvoAudioDir = Directory(forvoAudioPath);
        if (forvoAudioDir.existsSync()) {
          forvoAudioDir.deleteSync(recursive: true);
        }
        forvoAudioDir.createSync();

        File file = File('$forvoAudioPath/$index.mp3');
        File networkFile =
            await DefaultCacheManager().getSingleFile(result.audioUrl);
        networkFile.copySync(file.path);

        await audioField.setAudio(
          appModel: appModel,
          creatorModel: creatorModel,
          searchTerm: searchTerm,
          newAutoCannotOverride: false,
          cause: cause,
          generateAudio: () async {
            return file;
          },
        );
      }
    } else {
      if (context.mounted) {
        await showDialog(
          context: context,
          builder: (_) => ForvoAudioDialogPage(
            results: results,
            onSelect: (index) async {
              Directory appDirDoc = await getApplicationDocumentsDirectory();
              String forvoAudioPath = '${appDirDoc.path}/forvoAudio';
              Directory forvoAudioDir = Directory(forvoAudioPath);
              if (forvoAudioDir.existsSync()) {
                forvoAudioDir.deleteSync(recursive: true);
              }
              forvoAudioDir.createSync();

              File file = File('$forvoAudioPath/$index.mp3');
              File networkFile = await DefaultCacheManager()
                  .getSingleFile(results[index].audioUrl);
              networkFile.copySync(file.path);

              await audioField.setAudio(
                appModel: appModel,
                creatorModel: creatorModel,
                searchTerm: searchTerm,
                newAutoCannotOverride: false,
                cause: cause,
                generateAudio: () async {
                  return file;
                },
              );
            },
          ),
        );
      }
    }
  }

  @override
  Future<File?> fetchAudio({
    required AppModel appModel,
    required BuildContext context,
    required String term,
    required String reading,
  }) async {
    // Forvo does not reliably return Chinese pronunciation rows. Use Google's
    // Chinese speech endpoint for the dictionary "play audio" action instead.
    if (appModel.targetLanguage is ChineseLanguage) {
      return _fetchChineseTtsAudio(term);
    }

    List<ForvoResult> results = await getForvoResults(
      appModel: appModel,
      searchTerm: term,
    );

    String temporaryDirectoryPath = (await getTemporaryDirectory()).path;
    String temporaryFileName =
        'jidoujisho-${DateFormat('yyyyMMddTkkmmss').format(DateTime.now())}';

    File file = File('$temporaryDirectoryPath/$temporaryFileName');
    if (results.isEmpty) {
      return null;
    }

    File networkFile =
        await DefaultCacheManager().getSingleFile(results[0].audioUrl);
    networkFile.copySync(file.path);

    return file;
  }

  /// Fetch Mandarin speech for a Chinese dictionary term.
  Future<File?> _fetchChineseTtsAudio(String term) async {
    if (term.trim().isEmpty) {
      return null;
    }

    final uri = Uri.https(
      'translate.google.com',
      '/translate_tts',
      <String, String>{
        'ie': 'UTF-8',
        'q': term.trim(),
        'tl': 'zh-CN',
        'client': 'tw-ob',
      },
    );

    try {
      final response = await _client.get(uri, headers: const {
        'User-Agent': 'Mozilla/5.0 (Android) AppleWebKit/537.36',
      }).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        debugPrint(
            'Chinese TTS failed: HTTP ${response.statusCode} for "$term"');
        return null;
      }

      final directory = await getTemporaryDirectory();
      final file = File(
          '${directory.path}/jidoujisho-zh-${DateTime.now().microsecondsSinceEpoch}.mp3');
      await file.writeAsBytes(response.bodyBytes, flush: true);
      debugPrint(
          'Chinese TTS ok: ${response.bodyBytes.length} bytes for "$term"');
      return file;
    } catch (error) {
      debugPrint('Chinese TTS failed for "$term": $error');
      return null;
    }
  }

  /// Return a list of pronunciations from a search term.
  Future<List<ForvoResult>> getForvoResults(
      {required AppModel appModel, required String searchTerm}) async {
    Codec<String, String> stringToBase64Url = utf8.fuse(base64Url);
    Language language = appModel.targetLanguage;
    String cacheKey = '${language.languageCode}/$searchTerm';

    List<ForvoResult> results = [];
    if (_forvoCache[cacheKey] != null) {
      results = _forvoCache[cacheKey]!;
    } else {
      http.Response response = await _client.get(
        Uri.parse('https://forvo.com/word/${Uri.encodeComponent(searchTerm)}/'),
        headers: const {
          'User-Agent': 'Mozilla/5.0 (Android) AppleWebKit/537.36',
          'Accept-Language': 'zh-CN,zh;q=0.9,en;q=0.8',
        },
      );
      var document = parser.parse(response.body);

      try {
        String className = '';

        // Language Customizable
        if (appModel.targetLanguage is JapaneseLanguage) {
          className = 'pronunciations-list-ja';
        } else if (appModel.targetLanguage is EnglishLanguage) {
          className = 'pronunciations-list-en_usa';
        } else if (appModel.targetLanguage is ChineseLanguage) {
          className = 'pronunciations-list-zh';
        }

        List<dom.Element> liElements = [];
        if (className.isNotEmpty) {
          liElements = document
              .getElementsByClassName(className)
              .expand((element) => element.querySelectorAll('li'))
              .toList();
        }

        // Forvo changed its markup. Keep the old class as the first choice,
        // then accept pronunciation rows that still contain a play handler.
        if (liElements.isEmpty) {
          liElements = document.querySelectorAll('li').where((element) {
            return element.attributes.keys.any((key) => key == 'onclick') ||
                element.querySelector('[onclick]') != null ||
                element.querySelector('[data-url]') != null;
          }).toList();
        }

        results = liElements.map((element) {
          final playElement = element.querySelector('[onclick], [data-url]');
          final onClick = playElement?.attributes['onclick'] ?? '';
          final dataUrl = playElement?.attributes['data-url'] ?? '';
          String? contributor = element.querySelector('[data-p2]')?.attributes['data-p2'];

          if (contributor == null) {
            element.children
                .where((child) =>
                    child.className == 'more' || child.className == 'from')
                .toList()
                .forEach((child) => child.remove());

            contributor = element.text
                .replaceAll(
                    RegExp(r'[\s\S]*?(?=Pronunciation by)Pronunciation by'), '')
                .trim();
          }

          String audioUrl = dataUrl;
          if (audioUrl.isEmpty && onClick.isNotEmpty) {
            final quotedValues = RegExp(r'''['"]([^'"]+)['"]''')
                .allMatches(onClick)
                .map((match) => match.group(1)!)
                .toList();
            final encodedValue = quotedValues.isNotEmpty
                ? quotedValues.last
                : onClick.substring(onClick.indexOf(',') + 1).trim();
            try {
              final fileUrl = stringToBase64Url.decode(encodedValue);
              audioUrl = 'https://audio.forvo.com/mp3/$fileUrl';
            } catch (_) {
              audioUrl = '';
            }
          }

          if (audioUrl.isNotEmpty && !audioUrl.startsWith('http')) {
            audioUrl = 'https://audio.forvo.com/mp3/$audioUrl';
          }

          return ForvoResult(
            audioUrl: audioUrl,
            contributor: contributor ?? '',
          );
        }).where((result) => result.audioUrl.isNotEmpty).toList();

        _forvoCache[cacheKey] = results;
      } catch (error) {
        debugPrint('$error');
      }
    }

    return results;
  }
}
