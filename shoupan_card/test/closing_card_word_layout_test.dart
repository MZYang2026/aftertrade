import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoupan_card/data/demo_seed.dart';
import 'package:shoupan_card/features/today/card_wall.dart';
import 'package:shoupan_card/features/today/today_models.dart';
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

    testWidgets('系统字号调到最大，卡面内部仍按基准排版（大字不被裁）', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperTheme(),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2.35)),
              child: Scaffold(
                backgroundColor: Paper.paper,
                body: Center(
                  // 卡片墙两列缩略的宽度
                  child: ClosingCard(
                    width: 166,
                    date: DateTime(2026, 12, 26),
                    mood: MoodPattern.restless,
                    word: '追',
                    quote: '明天先等十分钟，再决定追不追。',
                    records: 3,
                    held: 2,
                    discipline: '破',
                    cardNo: '0011',
                    feel: FeelPattern.dip,
                    score: 5,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 系统字号 2.35 倍下卡面不溢出（修复前大字下半截被 140 版心裁掉、卡片底部溢出）
      expect(tester.takeException(), isNull);
      // 大字仍是基准 140 版心（FittedBox 缩放前），没有被 2.35 倍系统字号放大
      final wordSize = tester.getSize(find.text('追'));
      expect(wordSize.height, moreOrLessEquals(140, epsilon: 0.5));
      expect(find.text('盘中记录'), findsOneWidget);
    });

    testWidgets('系统字号调到最大，卡片墙网格按字号留高，不溢出', (tester) async {
      final seed = buildDemoSeed(DateTime(2026, 12, 26));
      final days = [
        for (final h in seed.history)
          DayNotes(
            date: h.date,
            notes: const [],
            review: h.day.review,
            feel: h.day.feel,
          ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperTheme(),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2.35)),
              child: Scaffold(
                backgroundColor: Paper.paper,
                body: CardWallView(days: days, today: DateTime(2026, 12, 26)),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('card-wall-grid')), findsOneWidget);
      expect(find.text('追'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
