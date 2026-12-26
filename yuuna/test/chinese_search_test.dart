import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:path/path.dart' as p;
import 'package:yuuna/dictionary.dart';
import 'package:yuuna/language.dart';
import 'package:yuuna/models.dart';

String? _isarLibraryPath;

String? _isarLibraryRelativePath() {
  if (Platform.isWindows) {
    return p.join('windows', 'isar.dll');
  } else if (Platform.isLinux) {
    return p.join('linux', 'libisar.so');
  } else if (Platform.isMacOS) {
    return p.join('macos', 'libisar.dylib');
  }
  return null;
}

Future<void> _initializeIsarCore() async {
  final String? relativePath = _isarLibraryRelativePath();
  if (relativePath == null) {
    throw UnsupportedError(
      'Isar search tests are not supported on ${Platform.operatingSystem}.',
    );
  }
  String? libraryPath;
  final File configFile = File('.dart_tool/package_config.json');

  if (configFile.existsSync()) {
    final Map<String, dynamic> config =
        jsonDecode(configFile.readAsStringSync()) as Map<String, dynamic>;
    for (final dynamic package in config['packages'] as List<dynamic>) {
      if (package['name'] == 'isar_flutter_libs') {
        String rootUri = package['rootUri'] as String;
        String root = rootUri.startsWith('file:')
            ? Uri.parse(rootUri).toFilePath()
            : p.normalize(
                p.join(Directory.current.path, '.dart_tool', rootUri));
        String candidate = p.join(root, relativePath);
        if (File(candidate).existsSync()) {
          libraryPath = candidate;
        }
      }
    }
  }

  if (libraryPath == null) {
    throw StateError('$relativePath was not found in isar_flutter_libs.');
  }
  _isarLibraryPath = libraryPath;
  await Isar.initializeIsarCore(libraries: {Abi.current(): libraryPath});
}

Future<void> _addHeading(
  Isar isar,
  Dictionary dictionary, {
  required String term,
  required String reading,
  required double popularity,
  List<String> definitions = const ['meaning'],
}) async {
  final DictionaryHeading probe =
      DictionaryHeading(term: term, reading: reading);
  final DictionaryHeading heading =
      isar.dictionaryHeadings.getSync(probe.id) ?? probe;
  final DictionaryEntry entry = DictionaryEntry(
    definitions: definitions,
    popularity: popularity,
  );
  entry.heading.value = heading;
  entry.dictionary.value = dictionary;

  // Isar 3.1 on desktop does not save links from async writeTxn in tests.
  isar.writeTxnSync(() {
    isar.dictionaryEntrys.putSync(entry);
    heading.entries.add(entry);
    isar.dictionaryHeadings.putSync(heading);
  });
}

/// Runs a search in a separate isolate, like the app does with compute.
///
/// The production search function opens Isar in its own isolate.
Future<Map<String, dynamic>?> _searchInIsolate(
  String directoryPath,
  String term, {
  bool wildcards = false,
  int maxResults = 10,
  int maxTerms = 20,
}) {
  final String libraryPath = _isarLibraryPath!;
  return Isolate.run(() async {
    await Isar.initializeIsarCore(libraries: {Abi.current(): libraryPath});
    final ReceivePort port = ReceivePort();
    try {
      final DictionarySearchParams params = DictionarySearchParams(
        searchTerm: term,
        maximumDictionarySearchResults: maxResults,
        maximumDictionaryTermsInResult: maxTerms,
        enabledDictionaryIds: const [],
        searchWithWildcards: wildcards,
        sendPort: port.sendPort,
        directoryPath: directoryPath,
      );
      final int? id = await prepareSearchResultsChineseLanguage(params);
      if (id == null) {
        return null;
      }
      final Isar isar = Isar.getInstance()!;
      final DictionarySearchResult result =
          isar.dictionarySearchResults.getSync(id)!;
      result.headings.loadSync();
      final Map<String, dynamic> data = <String, dynamic>{
        'id': id,
        'searchTerm': result.searchTerm,
        'bestLength': result.bestLength,
        'headingIds': List<int>.from(result.headingIds),
        'terms': result.headings.map((heading) => heading.term).toList(),
        'definitions': result.headings
            .map((heading) =>
                heading.entries.expand((entry) => entry.definitions).toList())
            .toList(),
      };
      await isar.close();
      return data;
    } finally {
      port.close();
    }
  });
}

List<String> _terms(Map<String, dynamic> result) {
  return List<String>.from(result['terms'] as List<dynamic>);
}

void main() {
  late Directory directory;

  setUpAll(() async {
    await _initializeIsarCore();
  });

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('chinese_search_test_');
    final Isar isar = await Isar.open(
      globalSchemas,
      directory: directory.path,
      maxSizeMiB: 8192,
    );

    final Dictionary dictionary = Dictionary(
      id: 1,
      name: 'Test Chinese Dictionary',
      formatKey: 'test',
      order: 0,
    );

    isar.writeTxnSync(() {
      isar.dictionarys.putSync(dictionary);
    });

    await _addHeading(isar, dictionary,
        term: '学习',
        reading: 'xuexi',
        popularity: 10,
        definitions: ['to study']);
    await _addHeading(isar, dictionary,
        term: '学生', reading: 'xuesheng', popularity: 5);
    await _addHeading(isar, dictionary,
        term: '圖書館', reading: 'tushuguan', popularity: 3);
    await _addHeading(isar, dictionary,
        term: '老师', reading: 'laoshi', popularity: 8);

    await isar.close();
  });

  tearDown(() async {
    if (directory.existsSync()) {
      await directory.delete(recursive: true);
    }
  });

  group('Chinese dictionary search', () {
    test('finds an exact simplified term', () async {
      final Map<String, dynamic>? result =
          await _searchInIsolate(directory.path, '学习');

      expect(result, isNotNull);
      expect(_terms(result!), ['学习']);
      expect(result['bestLength'], 2);
      expect(result['definitions'], [
        ['to study']
      ]);
    });

    test('finds a term by exact pinyin reading', () async {
      for (final String term in ['xuexi', 'XueXi']) {
        final Map<String, dynamic>? result =
            await _searchInIsolate(directory.path, term);

        expect(result, isNotNull, reason: term);
        final Map<String, dynamic> data = result!;
        expect(_terms(data), contains('学习'));
        expect(data['bestLength'], term.length);
      }
    });

    test('finds a traditional heading from simplified input', () async {
      final Map<String, dynamic>? result =
          await _searchInIsolate(directory.path, '图书馆');

      expect(result, isNotNull);
      final Map<String, dynamic> data = result!;
      expect(_terms(data), ['圖書館']);
      expect(data['bestLength'], 3);
    });

    test('finds a simplified heading from traditional input', () async {
      final Map<String, dynamic>? result =
          await _searchInIsolate(directory.path, '學生');

      expect(result, isNotNull);
      expect(_terms(result!), ['学生']);
    });

    test('falls back to the longest matching prefix', () async {
      final Map<String, dynamic>? result =
          await _searchInIsolate(directory.path, '学习中文');

      expect(result, isNotNull);
      final Map<String, dynamic> data = result!;
      expect(_terms(data), ['学习']);
      expect(data['bestLength'], 2);
    });

    test('falls back to startsWith results', () async {
      final Map<String, dynamic>? result =
          await _searchInIsolate(directory.path, '学');

      expect(result, isNotNull);
      expect(_terms(result!).toSet(), {'学生', '学习'});
      expect(result['bestLength'], 1);
    });

    test('matches single-character and multi-character wildcards', () async {
      final Map<String, dynamic>? single = await _searchInIsolate(
        directory.path,
        '学?',
        wildcards: true,
      );
      expect(single, isNotNull);
      expect(_terms(single!).toSet(), {'学生', '学习'});

      final Map<String, dynamic>? fullWidth = await _searchInIsolate(
        directory.path,
        '学？',
        wildcards: true,
      );
      expect(fullWidth, isNotNull);
      expect(_terms(fullWidth!).toSet(), {'学生', '学习'});

      final Map<String, dynamic>? star = await _searchInIsolate(
        directory.path,
        '学*',
        wildcards: true,
      );
      expect(star, isNotNull);
      expect(_terms(star!).toSet(), {'学生', '学习'});

      final Map<String, dynamic>? mixed = await _searchInIsolate(
        directory.path,
        '学?*',
        wildcards: true,
      );
      expect(mixed, isNotNull);
      expect(_terms(mixed!).toSet(), {'学生', '学习'});
    });

    test('does not wildcard search when the option is off', () async {
      final Map<String, dynamic>? result = await _searchInIsolate(
        directory.path,
        '学?',
        wildcards: false,
      );

      expect(result, isNull);
    });

    test('returns null when no heading matches', () async {
      final Map<String, dynamic>? result =
          await _searchInIsolate(directory.path, '不存在的词');

      expect(result, isNull);
    });

    test('normalises whitespace in the search term', () async {
      final Map<String, dynamic>? result =
          await _searchInIsolate(directory.path, '  学习 \n  ');

      expect(result, isNotNull);
      expect(result!['searchTerm'], '学习');
      expect(_terms(result), ['学习']);
    });

    test('respects the maximum heading limit', () async {
      final Map<String, dynamic>? result = await _searchInIsolate(
        directory.path,
        '学?',
        wildcards: true,
        maxResults: 1,
      );

      expect(result, isNotNull);
      expect(_terms(result!).length, 1);
    });

    test('respects the maximum terms per result', () async {
      final Map<String, dynamic>? result = await _searchInIsolate(
        directory.path,
        '学?',
        wildcards: true,
        maxTerms: 1,
      );

      expect(result, isNotNull);
      expect((result!['headingIds'] as List<dynamic>).length, 1);
    });

    test('stores the result in search history', () async {
      final Map<String, dynamic>? result =
          await _searchInIsolate(directory.path, '老师');

      expect(result, isNotNull);
      final Isar isar = await Isar.open(
        globalSchemas,
        directory: directory.path,
        maxSizeMiB: 8192,
      );
      try {
        final DictionarySearchResult? stored =
            isar.dictionarySearchResults.getSync(result!['id'] as int);
        expect(stored, isNotNull);
        expect(stored!.searchTerm, '老师');
      } finally {
        await isar.close();
      }
    });
  });
}
