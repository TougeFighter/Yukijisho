import 'dart:io';
import 'dart:math';

import 'package:dart_jieba/dart_jieba.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:yuuna/dictionary.dart';
import 'package:yuuna/language.dart';
import 'package:yuuna/models.dart';

import 'package:yuuna/src/language/implementations/chinese_conversion.dart';

/// Language implementation of Mandarin Chinese.
class ChineseLanguage extends Language {
  ChineseLanguage._privateConstructor()
      : super(
          languageName: '中文',
          languageCode: 'zh',
          countryCode: 'CN',
          threeLetterCode: 'zho',
          preferVerticalReading: false,
          textDirection: TextDirection.ltr,
          isSpaceDelimited: false,
          textBaseline: TextBaseline.ideographic,
          helloWorld: '你好世界',
          prepareSearchResults: prepareSearchResultsChineseLanguage,
          standardFormat: YomichanFormat.instance,
          defaultFontFamily: 'NotoSansSC',
        );

  /// Get the singleton instance of this language.
  static ChineseLanguage get instance => _instance;

  static final ChineseLanguage _instance =
      ChineseLanguage._privateConstructor();

  static JiebaSegmenter? _segmenter;
  static bool _segmenterInitialised = false;

  /// The bundled jieba dictionary asset path.
  static const String dictionaryAssetPath =
      'assets/language/chinese/jieba/dict.big.txt';

  /// Versioned file name for the bundled jieba dictionary.
  static const String _dictionaryFileName = 'jieba_dict_v1.txt';

  /// Maximal number of UTF-16 code units sent to segmentation for a tap.
  static const int _highlightWindow = 64;

  @override
  Future<void> prepareResources() async {
    if (_segmenterInitialised) {
      return;
    }

    try {
      Directory supportDirectory = await getApplicationSupportDirectory();
      Directory chineseDirectory =
          Directory(p.join(supportDirectory.path, 'chinese'));

      if (!chineseDirectory.existsSync()) {
        chineseDirectory.createSync(recursive: true);
      }

      File dictionaryFile =
          File(p.join(chineseDirectory.path, _dictionaryFileName));

      if (!dictionaryFile.existsSync() ||
          dictionaryFile.lengthSync() < 1024 * 1024) {
        ByteData data = await rootBundle
            .load('assets/language/chinese/jieba/dict.big.txt');
        List<int> bytes =
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        await dictionaryFile.writeAsBytes(bytes, flush: true);
      }

      initializeSegmenterFromFile(dictionaryFile.path);
    } catch (error, stack) {
      debugPrint('Chinese segmenter could not be initialised: $error');
      debugPrint('$stack');
    }
  }

  /// Initialises the jieba segmenter from a dictionary file on disk.
  ///
  /// Exposed so tests can load the bundled dictionary directly.
  @visibleForTesting
  static void initializeSegmenterFromFile(String dictionaryPath) {
    JiebaSegmenter segmenter = JiebaSegmenter();
    segmenter.initializeSync(dictPath: dictionaryPath);
    _segmenter = segmenter;
    _segmenterInitialised = true;
  }

  /// Clears the loaded segmenter. Exposed for tests.
  @visibleForTesting
  static void resetSegmenterForTesting() {
    _segmenter = null;
    _segmenterInitialised = false;
  }

  static bool _isHanRune(int rune) {
    return (rune >= 0x3400 && rune <= 0x4DBF) ||
        (rune >= 0x4E00 && rune <= 0x9FFF) ||
        (rune >= 0xF900 && rune <= 0xFAFF);
  }

  static bool _isAsciiWordRune(int rune) {
    return (rune >= 0x30 && rune <= 0x39) ||
        (rune >= 0x41 && rune <= 0x5A) ||
        (rune >= 0x61 && rune <= 0x7A) ||
        rune == 0x2B || // +
        rune == 0x23 || // #
        rune == 0x26 || // &
        rune == 0x2E || // .
        rune == 0x5F || // _
        rune == 0x25 || // %
        rune == 0x2D || // -
        rune == 0x27; // '
  }

  static bool _isWhitespaceRune(int rune) {
    return rune == 0x20 ||
        rune == 0x09 ||
        rune == 0x0A ||
        rune == 0x0D ||
        rune == 0x3000 ||
        rune == 0xFEFF;
  }

  List<String> _segmentHan(String text) {
    if (text.isEmpty) {
      return [];
    }

    JiebaSegmenter? segmenter = _segmenter;
    if (segmenter == null || !_segmenterInitialised) {
      return text.runes.map((rune) => String.fromCharCode(rune)).toList();
    }

    try {
      List<String> words = segmenter.cut(text, hmm: true);
      if (words.isNotEmpty && words.join() == text) {
        return words;
      }
    } catch (error) {
      debugPrint('Chinese segmentation failed: $error');
    }

    return text.runes.map((rune) => String.fromCharCode(rune)).toList();
  }

  @override
  List<String> textToWords(String text) {
    List<String> words = [];
    if (text.isEmpty) {
      return words;
    }

    StringBuffer hanBuffer = StringBuffer();
    StringBuffer asciiBuffer = StringBuffer();

    void flushHan() {
      if (hanBuffer.isEmpty) {
        return;
      }
      words.addAll(_segmentHan(hanBuffer.toString()));
      hanBuffer.clear();
    }

    void flushAscii() {
      if (asciiBuffer.isEmpty) {
        return;
      }
      words.add(asciiBuffer.toString());
      asciiBuffer.clear();
    }

    for (int rune in text.runes) {
      String character = String.fromCharCode(rune);

      if (_isHanRune(rune)) {
        flushAscii();
        hanBuffer.write(character);
      } else if (_isAsciiWordRune(rune)) {
        flushHan();
        asciiBuffer.write(character);
      } else {
        flushHan();
        flushAscii();

        if (_isWhitespaceRune(rune)) {
          words.add(character);
        } else {
          words.add(character);
        }
      }
    }

    flushHan();
    flushAscii();

    return words;
  }

  @override
  int getGuessHighlightLength({required String searchTerm}) {
    if (searchTerm.isEmpty) {
      return 0;
    }

    String window = searchTerm;
    if (window.length > _highlightWindow) {
      int end = _highlightWindow;
      int lastUnit = window.codeUnitAt(end - 1);
      if (lastUnit >= 0xD800 && lastUnit <= 0xDBFF) {
        end -= 1;
      }
      window = window.substring(0, end);
    }

    List<String> words = textToWords(window);
    for (String word in words) {
      String trimmed = word.trim();
      if (trimmed.isNotEmpty) {
        return trimmed.length;
      }
    }

    return 1;
  }

  @override
  List<String> getSentences(String text) {
    if (text.isEmpty) {
      return [text];
    }

    const String boundaries = '。！？!?…\n';
    const String closing = '」』”’）】》"\'';

    List<String> sentences = [];
    List<String> characters =
        text.runes.map((rune) => String.fromCharCode(rune)).toList();
    StringBuffer buffer = StringBuffer();
    bool inBoundary = false;

    for (int i = 0; i < characters.length; i++) {
      String character = characters[i];
      if (inBoundary) {
        if (boundaries.contains(character) || closing.contains(character)) {
          buffer.write(character);
          continue;
        }
        sentences.add(buffer.toString());
        buffer.clear();
        inBoundary = false;
      }

      buffer.write(character);
      if (boundaries.contains(character)) {
        inBoundary = true;
      }
    }

    if (buffer.isNotEmpty) {
      sentences.add(buffer.toString());
    }

    return sentences.isEmpty ? [text] : sentences;
  }
}

bool _looksLikePinyin(String searchTerm) {
  return RegExp(r"^[A-Za-z\u00C0-\u024F\u0300-\u036F0-9\s'\-]+$")
      .hasMatch(searchTerm);
}

Set<String> _scriptCandidates(String searchTerm) {
  Set<String> candidates = {searchTerm};
  String traditional =
      convertChineseCharacters(searchTerm, simplifiedToTraditional);
  String simplified =
      convertChineseCharacters(searchTerm, traditionalToSimplified);
  if (traditional.isNotEmpty) {
    candidates.add(traditional);
  }
  if (simplified.isNotEmpty) {
    candidates.add(simplified);
  }
  return candidates;
}

/// Builds a Unicode-aware wildcard matcher for Chinese search.
///
/// Isar matches `?` against one UTF-8 byte, so a Chinese character needs three
/// `?` marks there. Chinese search filters candidates in Dart instead.
RegExp _wildcardRegExp(String pattern) {
  StringBuffer buffer = StringBuffer('^');
  for (int rune in pattern.runes) {
    if (rune == 0x2A) {
      buffer.write('.*');
    } else if (rune == 0x3F) {
      buffer.write('.');
    } else {
      buffer.write(RegExp.escape(String.fromCharCode(rune)));
    }
  }
  buffer.write(r'$');
  return RegExp(
    buffer.toString(),
    caseSensitive: false,
    unicode: true,
    dotAll: true,
  );
}

String _trimToMaxLength(String text, int maxLength) {
  if (text.length <= maxLength) {
    return text;
  }
  int end = maxLength;
  int lastUnit = text.codeUnitAt(end - 1);
  if (lastUnit >= 0xD800 && lastUnit <= 0xDBFF) {
    end -= 1;
  }
  return text.substring(0, end);
}

/// Top-level function for use in compute. See [Language] for details.
Future<int?> prepareSearchResultsChineseLanguage(
    DictionarySearchParams params) async {
  String searchTerm = params.searchTerm
      .replaceAll('\r\n', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  searchTerm = _trimToMaxLength(searchTerm, 32);

  if (searchTerm.isEmpty) {
    return null;
  }

  final Isar database = await Isar.open(
    globalSchemas,
    directory: params.directoryPath,
    maxSizeMiB: 8192,
  );

  final int maximumHeadings = params.maximumDictionarySearchResults;
  final int maximumTerms = params.maximumDictionaryTermsInResult;
  final Map<int, DictionaryHeading> uniqueHeadingsById = {};
  int bestLength = 0;

  int limit() {
    return max(0, maximumHeadings - uniqueHeadingsById.length);
  }

  bool canAdd() {
    return uniqueHeadingsById.length < maximumHeadings;
  }

  void addHeadings(Iterable<DictionaryHeading> headings) {
    for (DictionaryHeading heading in headings) {
      if (!canAdd()) {
        break;
      }
      uniqueHeadingsById.putIfAbsent(heading.id, () => heading);
    }
  }

  List<DictionaryHeading> findExactTerm(String term) {
    if (term.isEmpty || !canAdd()) {
      return [];
    }
    return database.dictionaryHeadings
        .where()
        .termEqualTo(term)
        .filter()
        .entriesIsNotEmpty()
        .limit(limit())
        .findAllSync();
  }

  List<DictionaryHeading> findExactReading(String reading) {
    if (reading.isEmpty || !canAdd()) {
      return [];
    }
    return database.dictionaryHeadings
        .where()
        .readingEqualTo(reading)
        .filter()
        .entriesIsNotEmpty()
        .limit(limit())
        .findAllSync();
  }

  final bool shouldSearchWildcards = params.searchWithWildcards &&
      (searchTerm.contains('※') ||
          searchTerm.contains('？') ||
          searchTerm.contains('*') ||
          searchTerm.contains('?'));

  if (shouldSearchWildcards) {
    String matchesTerm =
        searchTerm.replaceAll('※', '*').replaceAll('？', '?');
    String noAsterisks = matchesTerm.replaceAll('*', '');
    bool questionMarkOnly = !matchesTerm.contains('*');
    // Isar only needs the literal parts and `*` here. Dart checks `?`
    // against whole characters after the candidates are loaded.
    String isarPattern = matchesTerm.replaceAll('?', '*');
    RegExp wildcardPattern = _wildcardRegExp(matchesTerm);

    List<DictionaryHeading> wildcardHeadings = [];
    try {
      List<DictionaryHeading> candidates;
      if (questionMarkOnly) {
        candidates = database.dictionaryHeadings
            .where()
            .termLengthEqualTo(matchesTerm.length)
            .filter()
            .termMatches(isarPattern, caseSensitive: false)
            .and()
            .entriesIsNotEmpty()
            .findAllSync();
      } else {
        candidates = database.dictionaryHeadings
            .where()
            .termLengthGreaterThan(noAsterisks.length, include: true)
            .filter()
            .termMatches(isarPattern, caseSensitive: false)
            .and()
            .entriesIsNotEmpty()
            .findAllSync();
      }
      wildcardHeadings = candidates
          .where((heading) => wildcardPattern.hasMatch(heading.term))
          .take(limit())
          .toList();
    } catch (error) {
      debugPrint('Chinese wildcard search failed: $error');
    }

    addHeadings(wildcardHeadings);
    if (uniqueHeadingsById.isNotEmpty) {
      bestLength = searchTerm.length;
    }
  } else {
    bool foundFullMatch = false;

    for (String candidate in _scriptCandidates(searchTerm)) {
      List<DictionaryHeading> results = findExactTerm(candidate);
      if (results.isNotEmpty) {
        foundFullMatch = true;
        addHeadings(results);
      }
    }

    if (_looksLikePinyin(searchTerm)) {
      Set<String> readingCandidates = {
        searchTerm,
        searchTerm.toLowerCase(),
      };
      for (String candidate in readingCandidates) {
        List<DictionaryHeading> results = findExactReading(candidate);
        if (results.isNotEmpty) {
          foundFullMatch = true;
          addHeadings(results);
        }
      }
    }

    if (foundFullMatch) {
      bestLength = searchTerm.length;
    }

    if (bestLength == 0) {
      for (int length = searchTerm.length - 1; length > 0; length--) {
        String prefix = searchTerm.substring(0, length);
        int lastUnit = prefix.codeUnitAt(prefix.length - 1);
        if (lastUnit >= 0xD800 && lastUnit <= 0xDBFF) {
          continue;
        }

        List<DictionaryHeading> prefixResults = [];
        for (String candidate in _scriptCandidates(prefix)) {
          prefixResults.addAll(findExactTerm(candidate));
        }

        if (prefixResults.isNotEmpty) {
          addHeadings(prefixResults);
          bestLength = length;
          break;
        }
      }
    }

    if (uniqueHeadingsById.isEmpty) {
      List<DictionaryHeading> startsWithResults = database.dictionaryHeadings
          .where()
          .termStartsWith(searchTerm)
          .filter()
          .entriesIsNotEmpty()
          .sortByTermLength()
          .limit(limit())
          .findAllSync();

      if (startsWithResults.isNotEmpty) {
        addHeadings(startsWithResults);
        bestLength = searchTerm.length;
      }
    }
  }

  List<DictionaryHeading> headings = [];
  for (DictionaryHeading heading in uniqueHeadingsById.values) {
    try {
      heading.entries.loadSync();
    } catch (_) {}
    if (heading.entries.isNotEmpty) {
      headings.add(heading);
    }
  }

  if (headings.isEmpty) {
    return null;
  }

  headings.sort((a, b) {
    int popularityCompare = b.popularitySum.compareTo(a.popularitySum);
    if (popularityCompare != 0) {
      return popularityCompare;
    }
    int entryCountCompare = b.entries.length.compareTo(a.entries.length);
    if (entryCountCompare != 0) {
      return entryCountCompare;
    }
    return a.term.length.compareTo(b.term.length);
  });

  DictionarySearchResult unsortedResult = DictionarySearchResult(
    searchTerm: searchTerm,
    bestLength: bestLength,
  );
  unsortedResult.headings.addAll(headings);

  late int resultId;
  database.writeTxnSync(() async {
    database.dictionarySearchResults.deleteBySearchTermSync(searchTerm);
    resultId = database.dictionarySearchResults.putSync(unsortedResult);
  });

  preloadResultSync(resultId);

  headings = headings.sublist(0, min(headings.length, maximumTerms));
  List<int> headingIds = headings.map((e) => e.id).toList();

  DictionarySearchResult result = DictionarySearchResult(
    id: resultId,
    searchTerm: searchTerm,
    bestLength: bestLength,
    headingIds: headingIds,
  );

  database.writeTxnSync(() async {
    result.headings.addAll(headings);
    resultId =
        database.dictionarySearchResults.putSync(result, saveLinks: false);

    int countInSameHistory = database.dictionarySearchResults.countSync();
    if (params.maximumDictionarySearchResults < countInSameHistory) {
      int surplus = countInSameHistory - params.maximumDictionarySearchResults;
      database.dictionarySearchResults
          .where()
          .limit(surplus)
          .build()
          .deleteAllSync();
    }
  });

  return resultId;
}
