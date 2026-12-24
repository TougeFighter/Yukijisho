import 'package:flutter_test/flutter_test.dart';
import 'package:yuuna/language.dart';
import 'package:yuuna/src/language/implementations/chinese_conversion.dart';
import 'package:yuuna/utils.dart';

void main() {
  final ChineseLanguage chinese = ChineseLanguage.instance;

  setUpAll(() {
    ChineseLanguage.initializeSegmenterFromFile(
      ChineseLanguage.dictionaryAssetPath,
    );
  });

  group('Chinese segmentation', () {
    test('splits simplified Chinese into dictionary words', () {
      expect(
        chinese.textToWords('我喜欢学习中文'),
        ['我', '喜欢', '学习', '中文'],
      );
    });

    test('splits traditional Chinese into dictionary words', () {
      expect(
        chinese.textToWords('我喜歡學習中文'),
        ['我', '喜歡', '學習', '中文'],
      );
    });

    test('keeps dictionary words with several characters whole', () {
      expect(chinese.textToWords('图书馆'), ['图书馆']);
      expect(chinese.textToWords('圖書館'), ['圖書館']);
    });

    test('keeps the source text lossless with Latin and punctuation', () {
      const String text = '我学习Python和C++。 你好！';
      List<String> words = chinese.textToWords(text);

      expect(words.join(), text);
      expect(words, contains('Python'));
      expect(words, contains('C++'));
      expect(words, contains('。'));
      expect(words, contains(' '));
      expect(words, contains('！'));
    });

    test('falls back to single characters without a segmenter', () {
      ChineseLanguage.resetSegmenterForTesting();
      try {
        expect(chinese.textToWords('中文测试'), ['中', '文', '测', '试']);
      } finally {
        ChineseLanguage.initializeSegmenterFromFile(
          ChineseLanguage.dictionaryAssetPath,
        );
      }
    });

    test('returns the first word length for highlighting', () {
      expect(chinese.getGuessHighlightLength(searchTerm: '图书馆很好'), 3);
      expect(chinese.getGuessHighlightLength(searchTerm: '我喜欢学习中文'), 1);
      expect(chinese.getGuessHighlightLength(searchTerm: ''), 0);
    });

    test('handles long highlight input without breaking surrogate pairs', () {
      String longText = '我喜欢学习中文' * 20;
      int length = chinese.getGuessHighlightLength(searchTerm: longText);

      expect(length, greaterThan(0));
      expect(length, lessThanOrEqualTo(64));
    });
  });

  group('Chinese sentence splitting', () {
    test('splits on full-width sentence punctuation', () {
      expect(
        chinese.getSentences('你好。今天天气很好！你呢？'),
        ['你好。', '今天天气很好！', '你呢？'],
      );
    });

    test('keeps closing quotes with the sentence', () {
      expect(
        chinese.getSentences('他说：“你好。”然后离开了。'),
        ['他说：“你好。”', '然后离开了。'],
      );
    });

    test('treats repeated punctuation as one boundary', () {
      expect(
        chinese.getSentences('真的吗？！是的。'),
        ['真的吗？！', '是的。'],
      );
      expect(
        chinese.getSentences('等等……然后呢。'),
        ['等等……', '然后呢。'],
      );
    });

    test('splits on ASCII punctuation and newlines', () {
      expect(
        chinese.getSentences('Hello! How are you? Fine.'),
        ['Hello!', ' How are you?', ' Fine.'],
      );
      expect(
        chinese.getSentences('第一行\n第二行'),
        ['第一行\n', '第二行'],
      );
    });

    test('returns the whole text when there is no boundary', () {
      expect(chinese.getSentences('你好'), ['你好']);
      expect(chinese.getSentences(''), ['']);
    });

    test('selects the sentence around a tapped character', () {
      const String paragraph = '你好。世界。';
      JidoujishoTextSelection selection =
          chinese.getSentenceFromParagraph(
        paragraph: paragraph,
        index: 3,
        startOffset: 3,
        endOffset: 5,
      );

      expect(selection.text, '世界。');
      expect(selection.range.start, 0);
      expect(selection.range.end, 2);
    });
  });

  group('Chinese script conversion', () {
    test('converts simplified and traditional characters', () {
      expect(
        convertChineseCharacters('学习中文', simplifiedToTraditional),
        '學習中文',
      );
      expect(
        convertChineseCharacters('學習中文', traditionalToSimplified),
        '学习中文',
      );
    });

    test('leaves Latin and punctuation unchanged', () {
      expect(convertChineseCharacters('ABC 123！', simplifiedToTraditional),
          'ABC 123！');
      expect(convertChineseCharacters('ABC 123！', traditionalToSimplified),
          'ABC 123！');
    });
  });
}
