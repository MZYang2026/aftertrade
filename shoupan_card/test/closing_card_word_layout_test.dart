import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoupan_card/theme/pattern_assets.dart';
import 'package:shoupan_card/theme/tokens.dart';
import 'package:shoupan_card/widgets/closing_card.dart';

/// 盘后卡大字排版：中文竖排成题字列，拉丁字母横排一行。
///
/// 英文界面下用户写的词是拉丁字母，若沿用中文的竖排逻辑会被拆成
/// H / o / l / d 四行，卡面就废了（App Store 英文截图时暴露过这个问题）。
void main() {
  group('盘后卡 · 大字排版', () {
    test('isCjkWord：中文 / 假名 / 谚文算 CJK，纯拉丁不算', () {
      expect(isCjkWord('麻了'), isTrue);
      expect(isCjkWord('忍'), isTrue);
      expect(isCjkWord('ほ'), isTrue);
      expect(isCjkWord('Hold'), isFalse);
      expect(isCjkWord('H'), isFalse);
      expect(isCjkWord(''), isFalse);
    });

    testWidgets('英文单词横排一行，不逐字拆开', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperTheme(),
          home: Scaffold(
            backgroundColor: Paper.paper,
            body: Center(
              child: ClosingCard(
                width: 314,
                date: DateTime(2026, 12, 16),
                mood: MoodPattern.restless,
                word: 'Hold',
                quote: 'Wait ten minutes before deciding.',
                records: 6,
                held: 2,
                discipline: 'Broke',
                cardNo: '0012',
                feel: FeelPattern.crash,
                score: 7,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 整个词是一个 Text，不是 H / o / l / d 四个
      expect(find.text('Hold'), findsOneWidget);
      expect(find.text('H'), findsNothing);
      expect(find.text('o'), findsNothing);
      expect(find.text('l'), findsNothing);
      expect(find.text('d'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('中文词仍竖排成题字列', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperTheme(),
          home: Scaffold(
            backgroundColor: Paper.paper,
            body: Center(
              child: ClosingCard(
                width: 314,
                date: DateTime(2026, 12, 16),
                mood: MoodPattern.restless,
                word: '麻了',
                quote: '今天，记下来了。',
                records: 6,
                held: 2,
                discipline: '破了',
                cardNo: '0012',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('麻'), findsOneWidget);
      expect(find.text('了'), findsOneWidget);
      expect(find.text('麻了'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
