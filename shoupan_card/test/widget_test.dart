import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shoupan_card/features/review/cover_crop.dart';
import 'package:shoupan_card/features/review/cover_image.dart';
import 'package:shoupan_card/features/review/cover_picker.dart';
import 'package:shoupan_card/features/review/cover_store.dart';
import 'package:shoupan_card/features/review/review_models.dart';
import 'package:shoupan_card/features/review/review_wizard_page.dart';
import 'package:shoupan_card/features/share/card_share_actions.dart';
import 'package:shoupan_card/features/share/card_share_page.dart';
import 'package:shoupan_card/features/today/all_records_page.dart';
import 'package:shoupan_card/features/today/quick_record_sheet.dart';
import 'package:shoupan_card/features/today/today_controller.dart';
import 'package:shoupan_card/features/today/today_models.dart';
import 'package:shoupan_card/main.dart';
import 'package:shoupan_card/theme/pattern_assets.dart';
import 'package:shoupan_card/theme/tokens.dart';
import 'package:shoupan_card/utils/dates.dart';
import 'package:shoupan_card/widgets/closing_card.dart';

/// 走查素材里的合成交易截图，当测试用的真实 PNG 字节
final Uint8List _demoCover = File('assets/previews/demo_cover.png').readAsBytesSync();

/// 内存版封面仓库（测试用：不碰真实文件系统，方法立即完成）
class _MemCoverStore extends CoverStore {
  _MemCoverStore() : super(directory: () async => Directory.systemTemp);

  final Map<String, Uint8List> files = {};
  int seq = 0;

  @override
  Future<String> save(Uint8List bytes) async {
    final path = 'covers/mem_$seq.jpg';
    seq++;
    files[path] = bytes;
    return path;
  }

  @override
  Uint8List? peek(String relativePath) => files[relativePath];

  @override
  Future<Uint8List?> read(String relativePath) async => files[relativePath];

  @override
  Future<void> delete(String relativePath) async {
    files.remove(relativePath);
  }
}

Future<void> _pumpPhone(
  WidgetTester tester,
  TodayController controller, {
  Size size = const Size(390, 844),
  CoverPicker? pickCover,
  CoverStore? coverStore,
  CardShareActions? shareActions,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ShoupanCardApp(
      controller: controller,
      pickCover: pickCover,
      coverStore: coverStore ?? _MemCoverStore(),
      shareActions: shareActions,
    ),
  );
  await tester.pump();
}

/// 等 SnackBar（封存成功提示）自动收起，避免留下未触发的计时器
Future<void> _drainSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

/// 提交「手痒」后等弹层收起、冷静呼吸页淡入完成（此时 3 秒计时已走了约 0.3 秒）
Future<void> _waitForBreath(WidgetTester tester) async {
  final page = find.byKey(const ValueKey('calm-breath-page'));
  for (var i = 0; i < 20 && page.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(page, findsOneWidget);
  // 第一帧让计时 / 淡入转场起步，再走 340ms：淡入（280ms）结束、页面可点
  await tester.pump(const Duration(milliseconds: 40));
  await tester.pump(const Duration(milliseconds: 340));
}

/// 从「收盘后」打开复盘向导
Future<void> _openWizard(WidgetTester tester, TodayController controller) async {
  await tester.tap(find.text('把今天想明白'));
  await tester.pumpAndSettle();
  expect(find.text('复盘 · 第 1 问 / 共 5 问'), findsOneWidget);
}

/// 跳过的次数：从第 2 问一路「跳过这一问」到第 5 问，再点一次「跳过，直接封存」
Future<void> _skipToQ5(WidgetTester tester) async {
  await tester.tap(find.text('跳过这一问'));
  await tester.pumpAndSettle();
  expect(find.text('复盘 · 第 3 问 / 共 5 问'), findsOneWidget);
  await tester.tap(find.text('跳过这一问'));
  await tester.pumpAndSettle();
  expect(find.text('复盘 · 第 4 问 / 共 5 问'), findsOneWidget);
  await tester.tap(find.text('跳过这一问'));
  await tester.pumpAndSettle();
  expect(find.text('复盘 · 第 5 问 / 共 5 问'), findsOneWidget);
}

/// 直接打开复盘向导，返回「封存后回传的草稿」的读取器
Future<ReviewDraft? Function()> _openWizardDirect(
  WidgetTester tester, {
  ReviewDraft initialDraft = const ReviewDraft(mood: MoodPattern.restless),
  int initialPage = 4,
  CoverPicker? pickCover,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  ReviewDraft? result;
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperTheme(),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                result = await showReviewWizard(
                  context,
                  date: DateTime(2026, 12, 16),
                  feel: FeelPattern.crash,
                  initialDraft: initialDraft,
                  pickCover: pickCover,
                  initialPage: initialPage,
                );
              },
              child: const Text('打开向导'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('打开向导'));
  await tester.pumpAndSettle();
  return () => result;
}

/// 打开「调整封面取景」弹层，并等图片在真实事件循环里解码完成
/// （弹层刚打开时是加载态转圈，解码完才显示取景框）
Future<void> _openCropSheet(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('review-cover-crop')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 320));
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
  await tester.pumpAndSettle();
}

/// 在取景框上分步拖动（先越过手势阈值，再继续移动，确保触发 onScaleUpdate）
Future<void> _dragCropFrame(WidgetTester tester, Offset delta) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.byKey(const ValueKey('cover-crop-frame'))),
  );
  // 触摸手势要先超过拖动阈值（约 36px）才被识别，之后再走若干步才会产生位移
  for (var i = 0; i < 8; i++) {
    await gesture.moveBy(delta / 8);
    await tester.pump();
  }
  await gesture.up();
  await tester.pump();
}

void main() {
  test('10 张图案资源 + 演示封面素材均已打包并可读取', () async {
    final assets = <String>[
      for (final m in MoodPattern.values) m.asset,
      for (final f in FeelPattern.values) f.asset,
      'assets/previews/demo_cover.png',
    ];
    expect(assets, hasLength(11));

    for (final asset in assets) {
      final data = await rootBundle.load(asset);
      expect(data.lengthInBytes, greaterThan(10 * 1024), reason: asset);
    }
  });

  testWidgets('盘中态：hero、体感条、手痒卡、记录流齐全', (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.intraday,
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);

    expect(find.text('12 月 16 日 · 周三'), findsOneWidget);
    expect(find.text('连续记录 12 天'), findsOneWidget);
    expect(find.text('今天，\n忍住了吗？'), findsOneWidget);
    expect(find.text('盘中记了 3 条 · 收盘后再花 5 分钟复盘'), findsOneWidget);
    expect(find.text('手痒了？'), findsOneWidget);
    expect(find.text('忍住了'), findsOneWidget);
    expect(find.text('随手记一句'), findsOneWidget);
    expect(find.text('想追一下，但没动'), findsOneWidget);
    expect(find.text('把软件关了，去倒了杯水'), findsOneWidget);
    expect(find.text('跌成这样，是不是该抄底？'), findsOneWidget);
    // 体感 5 格图案 + 悬浮记录键
    expect(find.byType(Image), findsNWidgets(5));
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('体感：点一下选中，再点一下清空', (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      feel: null,
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);

    expect(controller.feel, isNull);

    await tester.tap(find.text('大涨'));
    await tester.pump(const Duration(milliseconds: 220));
    expect(controller.feel, FeelPattern.surge);

    await tester.tap(find.text('大涨'));
    await tester.pump(const Duration(milliseconds: 220));
    expect(controller.feel, isNull);

    expect(tester.takeException(), isNull);
  });

  testWidgets('收盘后 → 五问（含打分/贴话/选截图）→ 盖章封存 → 已复盘 → 修改回填',
      (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.afterClose,
    );
    addTearDown(controller.dispose);
    var pickCalls = 0;
    await _pumpPhone(
      tester,
      controller,
      pickCover: () async {
        pickCalls++;
        return _demoCover;
      },
    );

    // 收盘后未复盘
    expect(find.text('收盘了。\n今天也辛苦了。'), findsOneWidget);
    expect(find.text('复盘 · 5 分钟'), findsOneWidget);
    expect(find.text('把今天想明白'), findsOneWidget);

    await _openWizard(tester, controller);

    // 第 1 问：情绪必选 —— 没选时点「下一步」不前进
    expect(find.text('今天，\n什么感觉？'), findsOneWidget);
    expect(find.text('今日体感'), findsOneWidget);
    expect(find.text('大跌'), findsOneWidget);
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    expect(find.text('复盘 · 第 1 问 / 共 5 问'), findsOneWidget);

    // 选情绪 + 词
    await tester.tap(find.text('躁动'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.tap(find.text('忍'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();

    // 第 2 问：做对了什么 / 做错了什么
    expect(find.text('复盘 · 第 2 问 / 共 5 问'), findsOneWidget);
    expect(find.text('做对了什么？\n做错了什么？'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('review-did-right')),
      '没割，也没加',
    );
    await tester.pump();
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();

    // 第 3 问：选「破了」才展开「破了哪一条」
    expect(find.text('复盘 · 第 3 问 / 共 5 问'), findsOneWidget);
    expect(find.text('按计划\n走了吗？'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-broken-rule')), findsNothing);
    await tester.tap(find.text('破了'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('review-broken-rule')), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('review-broken-rule')),
      '说好不补仓，又补了',
    );
    await tester.pump();
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();

    // 第 4 问：回显今天已选 + 一句话；主按钮变成「下一步」（封存移到第 5 问）
    expect(find.text('复盘 · 第 4 问 / 共 5 问'), findsOneWidget);
    expect(find.text('明天如果\n再来一次，\n我会……'), findsOneWidget);
    expect(find.text('今天：躁动 · 忍 · 破了'), findsOneWidget);
    expect(find.text('封存今天'), findsNothing);
    await tester.enterText(
      find.byKey(const ValueKey('review-tomorrow')),
      '先等十分钟，再决定',
    );
    await tester.pump();
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();

    // 第 5 问（选填）：打分 / 贴一段话 / 放一张截图当封面
    expect(find.text('复盘 · 第 5 问 / 共 5 问'), findsOneWidget);
    expect(find.text('最后，\n再留点什么？'), findsOneWidget);
    expect(find.text('还没打分'), findsOneWidget);
    expect(find.text('放一张截图当封面'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('review-score-7')));
    await tester.pump(const Duration(milliseconds: 240));
    expect(find.text('7'), findsOneWidget);
    expect(find.text('还行'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('review-note')),
      '群里都在喊抄底。我把软件关了，去倒了杯水。',
    );
    await tester.pump();
    expect(find.text('21 / 80'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('review-cover-pick')));
    await tester.tap(find.byKey(const ValueKey('review-cover-pick')));
    await tester.pumpAndSettle();
    expect(pickCalls, 1);
    expect(find.byKey(const ValueKey('review-cover-preview')), findsOneWidget);
    expect(find.text('封面已放好'), findsOneWidget);

    await tester.tap(find.text('封存今天'));
    await tester.pump();

    // 盖章封存动效
    expect(find.text('封存'), findsOneWidget);
    expect(find.text('正在生成今天的盘后卡'), findsOneWidget);
    await tester.pumpAndSettle();

    // 回到今日页：已复盘，卡片内容来自刚才的回答（含第 5 问）
    expect(controller.phase, TodayPhase.reviewed);
    final review = controller.review;
    expect(review.score, 7);
    expect(review.note, '群里都在喊抄底。我把软件关了，去倒了杯水。');
    expect(review.coverPath, startsWith('covers/'));
    expect(controller.coverBytes, isNotNull);
    expect(review.isFull, isTrue);

    expect(find.text('今天，\n封存了。'), findsOneWidget);
    expect(find.text('先等十分钟，再决定。'), findsOneWidget);
    expect(find.text('忍'), findsOneWidget);
    expect(find.text('破'), findsOneWidget);
    expect(find.text('7/10'), findsOneWidget);
    expect(find.text('自评'), findsOneWidget);
    expect(find.text('群里都在喊抄底。我把软件关了，去倒了杯水。'), findsOneWidget);
    expect(find.text('12.16'), findsOneWidget);
    expect(find.textContaining('完整复盘'), findsOneWidget);
    expect(find.text('分享'), findsOneWidget);
    expect(find.text('修改'), findsOneWidget);
    // 封面照片（按取景裁切渲染）+ 压在照片左下角的情绪小圆贴纸（不再是大情绪圆）
    expect(find.byType(CoverImageView), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.add_rounded), findsNothing);
    await _drainSnackBar(tester);

    // 修改：带着已有答案重新进入向导（第 2 问已回填）
    await tester.tap(find.text('修改'));
    await tester.pumpAndSettle();
    expect(find.text('复盘 · 第 1 问 / 共 5 问'), findsOneWidget);
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    expect(find.text('没割，也没加'), findsOneWidget);

    // 一路翻到第 5 问：打分 / 一段话 / 封面都还在
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    expect(find.text('复盘 · 第 5 问 / 共 5 问'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('封面已放好'), findsOneWidget);
    expect(find.text('21 / 80'), findsOneWidget);

    // 中途退出：不改动已封存的回答
    await tester.tap(find.byKey(const ValueKey('review-close')));
    await tester.pumpAndSettle();
    expect(controller.phase, TodayPhase.reviewed);
    expect(controller.review.quote, '先等十分钟，再决定。');
    expect(find.text('今天，\n封存了。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('第 5 问单项交互：打分再点取消、封面取消/失败/移除、粘贴无内容提示',
      (WidgetTester tester) async {
    Future<Uint8List?> Function() picker = () async => null;
    final result = await _openWizardDirect(
      tester,
      pickCover: () => picker(),
    );

    // 打分：点一下选中，再点一下取消，再点另一档
    await tester.tap(find.byKey(const ValueKey('review-score-5')));
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('5'), findsOneWidget);
    expect(find.text('一般'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('review-score-5')));
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('—'), findsOneWidget);
    expect(find.text('还没打分'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('review-score-9')));
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('9'), findsOneWidget);
    expect(find.text('很好'), findsOneWidget);

    // 贴一段话：输入后计数更新
    await tester.enterText(find.byKey(const ValueKey('review-note')), '别在情绪里做决定');
    await tester.pump();
    expect(find.text('8 / 80'), findsOneWidget);

    // 封面：用户取消（返回 null）→ 保持空态，不报错
    await tester.ensureVisible(find.byKey(const ValueKey('review-cover-pick')));
    await tester.tap(find.byKey(const ValueKey('review-cover-pick')));
    await tester.pumpAndSettle();
    expect(find.text('放一张截图当封面'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 封面：选图抛异常 → 显示失败提示，不阻断
    picker = () async => throw Exception('相册打不开');
    await tester.tap(find.byKey(const ValueKey('review-cover-pick')));
    await tester.pumpAndSettle();
    expect(find.textContaining('这张图没读出来'), findsOneWidget);
    expect(find.text('放一张截图当封面'), findsOneWidget);

    // 再试一次成功 → 显示缩略图与「换一张 / 移除」，错误提示消失
    picker = () async => _demoCover;
    await tester.tap(find.byKey(const ValueKey('review-cover-pick')));
    await tester.pumpAndSettle();
    expect(find.text('封面已放好'), findsOneWidget);
    expect(find.textContaining('这张图没读出来'), findsNothing);

    // 移除 → 回到空态
    await tester.tap(find.byKey(const ValueKey('review-cover-remove')));
    await tester.pumpAndSettle();
    expect(find.text('放一张截图当封面'), findsOneWidget);

    // 再选回来，然后封存；结果里带上第 5 问的三项
    await tester.tap(find.byKey(const ValueKey('review-cover-pick')));
    await tester.pumpAndSettle();
    expect(find.text('封面已放好'), findsOneWidget);
    await tester.tap(find.text('封存今天'));
    await tester.pump();
    await tester.pumpAndSettle();

    final draft = result();
    expect(draft, isNotNull);
    expect(draft!.score, 9);
    expect(draft.note, '别在情绪里做决定');
    expect(draft.coverBytes, isNotNull);
    expect(draft.isFull, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('简版复盘：只选情绪，连续跳过四问也能封存', (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.afterClose,
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);
    await _openWizard(tester, controller);

    await tester.tap(find.text('冷静'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();

    // 第 2 → 3 → 4 → 5 问全部跳过，最后在第 5 问「跳过，直接封存」
    expect(find.text('跳过这一问'), findsOneWidget);
    await tester.tap(find.text('跳过这一问'));
    await tester.pumpAndSettle();
    expect(find.text('复盘 · 第 3 问 / 共 5 问'), findsOneWidget);
    await tester.tap(find.text('跳过这一问'));
    await tester.pumpAndSettle();
    expect(find.text('复盘 · 第 4 问 / 共 5 问'), findsOneWidget);
    await tester.tap(find.text('跳过这一问'));
    await tester.pumpAndSettle();
    expect(find.text('复盘 · 第 5 问 / 共 5 问'), findsOneWidget);
    expect(find.text('跳过，直接封存'), findsOneWidget);

    await tester.tap(find.text('跳过，直接封存'));
    await tester.pump();
    expect(find.text('封存'), findsOneWidget);
    await tester.pumpAndSettle();

    expect(controller.phase, TodayPhase.reviewed);
    final review = controller.review;
    expect(review.isFull, isFalse);
    expect(review.mood, MoodPattern.calm);
    expect(review.word, '静'); // 没选词 → 情绪兜底字
    expect(review.quote, '今天，记下来了。');
    expect(review.discipline, '—');
    expect(review.score, isNull);
    expect(review.note, '');
    expect(review.coverPath, isNull);
    expect(controller.coverBytes, isNull);
    expect(review.coverCrop, CoverCrop.initial);
    expect(review.records, 3);
    expect(review.held, 2);
    expect(find.text('静'), findsOneWidget);
    expect(find.text('自评'), findsNothing);
    expect(find.byType(Image), findsOneWidget); // 没有封面时仍是大情绪圆
    expect(find.textContaining('简版复盘 · 也算数'), findsOneWidget);
    await _drainSnackBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('自定义一个词（最多 4 字）会带进盘后卡', (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.afterClose,
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);
    await _openWizard(tester, controller);

    await tester.tap(find.text('上头'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.tap(find.text('＋'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('review-word-custom')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('review-word-custom')),
      '麻了',
    );
    await tester.pump();
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();

    await _skipToQ5(tester);
    await tester.tap(find.text('跳过，直接封存'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(controller.review.word, '麻了');
    expect(controller.review.quote, '今天，记下来了。');
    // 2 个字在盘后卡上竖排成题字列（避开右上角情绪图案）
    expect(find.text('麻'), findsOneWidget);
    expect(find.text('了'), findsOneWidget);
    await _drainSnackBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('左滑可跳屏；未选情绪到第 5 问会被拉回第 1 问', (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.afterClose,
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);
    await _openWizard(tester, controller);

    // 从页头空白/标题处左滑（输入框上的横向拖动是移动光标，不翻页）
    for (var i = 2; i <= 5; i++) {
      final rect = tester.getRect(find.byType(PageView));
      await tester.flingFrom(
        Offset(rect.right - 20, rect.top + 120),
        const Offset(-300, 0),
        1200,
      );
      await tester.pumpAndSettle();
      expect(find.text('复盘 · 第 $i 问 / 共 5 问'), findsOneWidget);
    }

    // 没选情绪：不能封存，主按钮把人拉回第 1 问
    expect(find.text('还差第 1 问 · 去选个感觉'), findsOneWidget);
    expect(find.text('封存今天'), findsNothing);
    await tester.tap(find.text('还差第 1 问 · 去选个感觉'));
    await tester.pumpAndSettle();
    expect(find.text('复盘 · 第 1 问 / 共 5 问'), findsOneWidget);
    expect(controller.phase, TodayPhase.afterClose);

    // 第 1 问跳过 = 今天不复盘，直接退出
    await tester.tap(find.text('跳过这一问'));
    await tester.pumpAndSettle();
    expect(controller.phase, TodayPhase.afterClose);
    expect(find.text('把今天想明白'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('长按日期打开演示弹层，可直接切换三态', (WidgetTester tester) async {
    final controller = TodayController(date: DateTime(2026, 12, 16));
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);

    await tester.longPress(find.text(fullDateLabel(controller.date)));
    await tester.pumpAndSettle();

    expect(find.text('切换今日状态'), findsOneWidget);
    expect(find.text('收盘后 · 未复盘'), findsOneWidget);

    await tester.tap(find.text('已复盘'));
    await tester.pumpAndSettle();

    expect(controller.phase, TodayPhase.reviewed);
    expect(find.text('今天，\n封存了。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('小屏（360×780）三态均无布局溢出', (WidgetTester tester) async {
    final controller = TodayController(date: DateTime(2026, 12, 16));
    addTearDown(controller.dispose);

    for (final phase in TodayPhase.values) {
      controller.setPhase(phase);
      await _pumpPhone(tester, controller, size: const Size(360, 780));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: '$phase');
    }
  });

  testWidgets('小屏（360×780）五问（含第 5 问全部填满）均无布局溢出',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final draft = ReviewDraft(
      mood: MoodPattern.firedUp,
      word: '麻了',
      didRight: '没追高',
      didWrong: '手快加了一笔',
      discipline: Discipline.broken,
      brokenRule: '说好不补仓，又补了',
      tomorrow: '先等十分钟，再决定要不要动',
      score: 8,
      note: '群里都在喊抄底。我把软件关了，去倒了杯水。',
      coverBytes: _demoCover,
    );

    for (var page = 0; page < ReviewWizardPage.questionCount; page++) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperTheme(),
          home: ReviewWizardPage(
            date: DateTime(2026, 12, 16),
            feel: FeelPattern.crash,
            initialDraft: draft,
            initialPage: page,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: 'Q${page + 1}');
    }
  });

  testWidgets('文字题弹起键盘（遮住 320 逻辑像素）时五问均不溢出',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(tester.view.reset);

    final draft = ReviewDraft(
      mood: MoodPattern.restless,
      word: '忍',
      didRight: '没割，也没加',
      discipline: Discipline.broken,
      brokenRule: '说好不补仓，又补了',
      tomorrow: '先等十分钟，再决定',
      score: 7,
      note: '群里都在喊抄底。我把软件关了，去倒了杯水。',
      coverBytes: _demoCover,
    );

    for (var page = 0; page < ReviewWizardPage.questionCount; page++) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperTheme(),
          home: ReviewWizardPage(
            date: DateTime(2026, 12, 16),
            feel: FeelPattern.crash,
            initialDraft: draft,
            initialPage: page,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: '键盘弹出 Q${page + 1}');
    }
  });

  testWidgets('盘后卡：封面 + 打分 + 80 字一段话的极限组合在 240 / 314 宽下都不溢出',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final note = '${'群' * 79}。';
    expect(note.length, 80);
    final cases = <(String, String)>[
      ('忍', '又跌了。没割，也没加。'),
      ('麻了', '明天先等十分钟，再决定要不要动手。'),
      ('麻了麻了', '明天如果再来一次，我会先等十分钟，再决定要不要动手。'),
    ];

    for (final width in [240.0, 314.0]) {
      for (final (word, quote) in cases) {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildPaperTheme(),
            home: Scaffold(
              backgroundColor: Paper.paper,
              body: SingleChildScrollView(
                child: Center(
                  child: ClosingCard(
                    width: width,
                    date: DateTime(2026, 12, 16),
                    mood: MoodPattern.firedUp,
                    feel: FeelPattern.crash,
                    word: word,
                    quote: quote,
                    records: 12,
                    held: 10,
                    discipline: '破',
                    score: 10,
                    note: note,
                    coverBytes: _demoCover,
                    cardNo: '0012',
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$width / $word');
      }
    }

    // 不打分时没有「自评」格
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperTheme(),
        home: Scaffold(
          body: Center(
            child: ClosingCard(
              width: 314,
              date: DateTime(2026, 12, 16),
              mood: MoodPattern.restless,
              word: '忍',
              quote: '又跌了。没割，也没加。',
              records: 3,
              held: 2,
              discipline: '守',
              cardNo: '0012',
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('自评'), findsNothing);
    expect(find.text('群'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('复盘草稿 → 总结：兜底词、句子标点、第 5 问与完整/简版判定', () {
    const draft = ReviewDraft(mood: MoodPattern.restless);
    expect(draft.isFull, isFalse);
    expect(draft.resolvedWord, '躁');
    expect(draft.resolvedQuote, '今天，记下来了。');
    final simple = draft.toSummary(records: 3, held: 2);
    expect(simple.word, '躁');
    expect(simple.discipline, '—');
    expect(simple.disciplineChoice, isNull);
    expect(simple.score, isNull);
    expect(simple.note, '');
    expect(simple.coverPath, isNull);
    expect(simple.coverCrop, CoverCrop.initial);

    const full = ReviewDraft(
      mood: MoodPattern.ease,
      word: '稳',
      didRight: '按计划减了一半',
      discipline: Discipline.half,
    );
    expect(full.isFull, isTrue);
    expect(full.resolvedQuote, '按计划减了一半。');
    final summary = full.toSummary(records: 4, held: 1);
    expect(summary.discipline, '半');
    expect(summary.disciplineChoice, Discipline.half);

    // 第 5 问任一项都算「完整复盘」
    const scored = ReviewDraft(mood: MoodPattern.calm, score: 8);
    expect(scored.isFull, isTrue);
    const noted = ReviewDraft(mood: MoodPattern.calm, note: ' 一句话 ');
    expect(noted.isFull, isTrue);
    final covered = ReviewDraft(mood: MoodPattern.calm, coverBytes: _demoCover);
    expect(covered.isFull, isTrue);

    // copyWith：不传 → 保留；显式传 null → 清空
    final withExtras = ReviewDraft(
      mood: MoodPattern.restless,
      score: 7,
      note: '群里都在喊抄底',
      coverBytes: _demoCover,
    );
    final kept = withExtras.copyWith(word: '忍');
    expect(kept.score, 7);
    expect(kept.note, '群里都在喊抄底');
    expect(kept.coverBytes, isNotNull);
    final cleared = withExtras.copyWith(score: null, coverBytes: null);
    expect(cleared.score, isNull);
    expect(cleared.coverBytes, isNull);
    expect(cleared.note, '群里都在喊抄底');

    // copyWith：coverPath / coverCrop 同样支持保持、覆盖与显式清空
    final dated = ReviewDraft(
      mood: MoodPattern.restless,
      coverBytes: _demoCover,
      coverPath: 'covers/a.jpg',
      coverCrop: const CoverCrop(zoom: 2, cx: .3, cy: .7),
    );
    expect(dated.hasCover, isTrue);
    final keptDated = dated.copyWith(word: '忍');
    expect(keptDated.coverPath, 'covers/a.jpg');
    expect(keptDated.coverCrop, const CoverCrop(zoom: 2, cx: .3, cy: .7));
    final repathed = dated.copyWith(
      coverPath: 'covers/b.jpg',
      coverCrop: const CoverCrop(zoom: 1.5, cx: .4, cy: .6),
    );
    expect(repathed.coverPath, 'covers/b.jpg');
    expect(repathed.coverCrop, const CoverCrop(zoom: 1.5, cx: .4, cy: .6));
    expect(repathed.coverBytes, same(_demoCover));
    final stripped = dated.copyWith(coverBytes: null, coverPath: null);
    expect(stripped.hasCover, isFalse);
    expect(stripped.coverPath, isNull);

    // 总结 → 草稿回填（修改）
    final restored = summary.toDraft();
    expect(restored.mood, MoodPattern.ease);
    expect(restored.word, '稳');
    expect(restored.didRight, '按计划减了一半');
    expect(restored.discipline, Discipline.half);

    // 落盘后：总结只带相对路径与取景；草稿字节不写进总结
    final rich = withExtras.toSummary(
      records: 3,
      held: 2,
      coverPath: 'covers/x.jpg',
    );
    expect(rich.score, 7);
    expect(rich.note, '群里都在喊抄底');
    expect(rich.coverPath, 'covers/x.jpg');
    expect(rich.coverCrop, CoverCrop.initial);
    // 没传 coverPath 又没传字节：不会凭空带出路径
    expect(withExtras.toSummary(records: 3, held: 2).coverPath, isNull);
    final richDraft = rich.toDraft();
    expect(richDraft.score, 7);
    expect(richDraft.note, '群里都在喊抄底');
    expect(richDraft.coverPath, 'covers/x.jpg');
    expect(richDraft.coverBytes, isNull); // 字节由调用方按路径从 CoverStore 读回
  });


  // ------------------------------------------------------------ 封面取景 / 落盘 / 分享（2026-12-21）

  test('CoverCrop：3:4 居中裁切、放大收紧、中心与缩放夹在合法范围', () {
    // 横图 4:3（1600×1200）默认：裁切占原图宽 0.75/1.333=0.5625，高 1，左右居中
    const c = CoverCrop.initial;
    final wide = c.fractionRect(4 / 3);
    expect(wide.width, closeTo(0.5625, 1e-9));
    expect(wide.height, 1);
    expect(wide.left, closeTo((1 - 0.5625) / 2, 1e-9));
    expect(wide.top, 0);

    // 竖图 3:4：整张可见
    expect(c.fractionRect(3 / 4), const Rect.fromLTWH(0, 0, 1, 1));

    // 长竖图 1:2：宽度全用，高度裁到 2/3，上下居中
    final tall = c.fractionRect(0.5);
    expect(tall.width, 1);
    expect(tall.height, closeTo(2 / 3, 1e-9));
    expect(tall.top, closeTo(1 / 6, 1e-9));

    // 放大 2 倍：取景宽高各减半
    final zoomed = const CoverCrop(zoom: 2).fractionRect(4 / 3);
    expect(zoomed.width, closeTo(0.5625 / 2, 1e-9));
    expect(zoomed.height, closeTo(0.5, 1e-9));

    // 像素取景矩形
    final rect = const CoverCrop(zoom: 2)
        .normalized(4 / 3)
        .sourceRect(1600, 1200);
    expect(rect.width, closeTo(1600 * 0.5625 / 2, 1e-6));
    expect(rect.height, closeTo(600, 1e-6));
    expect(rect.center.dx, closeTo(800, 1e-6));
    expect(rect.center.dy, closeTo(600, 1e-6));
    expect(const CoverCrop().sourceRect(0, 0), Rect.zero);

    // 越界中心被夹回：贴边但不出图
    final clamped = const CoverCrop(zoom: 2, cx: 5, cy: -3).normalized(4 / 3);
    final fr = clamped.fractionRect(4 / 3);
    expect(fr.right, closeTo(1, 1e-9));
    expect(fr.top, closeTo(0, 1e-9));
    expect(clamped.cx, closeTo(1 - 0.5625 / 4, 1e-9));
    expect(clamped.cy, closeTo(0.25, 1e-9));

    // 缩放越界被夹到 1–5 倍
    expect(const CoverCrop(zoom: 0.2).normalized(1).zoom, CoverCrop.minZoom);
    expect(const CoverCrop(zoom: 99).normalized(1).zoom, CoverCrop.maxZoom);
    expect(CoverCrop.initial, const CoverCrop(zoom: 1, cx: .5, cy: .5));
    expect(CoverCrop.initial.hashCode, const CoverCrop().hashCode);
    expect(
      const CoverCrop(zoom: 2, cx: .3, cy: .6).copyWith(cx: .4),
      const CoverCrop(zoom: 2, cx: .4, cy: .6),
    );
  });

  test('CoverStore：写入 App 文档目录 covers/、返回相对路径，可读回、可删除、拒绝越界路径', () async {
    final root = await Directory.systemTemp.createTemp('shoupan_cover_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final store = CoverStore(directory: () async => root);

    final path = await store.save(_demoCover);
    expect(path, startsWith('covers/cover_'));
    expect(path, endsWith('.png'));
    final file = File('${root.path}/$path');
    expect(file.existsSync(), isTrue);
    expect(await file.readAsBytes(), _demoCover);
    expect(store.peek(path), _demoCover);

    // 新实例（无内存缓存）也能按相对路径从文件读回
    final fresh = CoverStore(directory: () async => root);
    expect(fresh.peek(path), isNull);
    expect(await fresh.read(path), _demoCover);

    // 不存在 / 越界路径 → null
    expect(await fresh.read('covers/nope.png'), isNull);
    expect(await fresh.read('../secret.png'), isNull);
    expect(await fresh.read('/etc/passwd'), isNull);
    expect(await fresh.read('other/a.png'), isNull);
    await fresh.delete('../secret.png'); // 不抛异常、不碰仓库外文件

    // 按文件头定扩展名：JPEG → .jpg
    final jpg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);
    final jpgPath = await fresh.save(jpg);
    expect(jpgPath, endsWith('.jpg'));
    expect(await fresh.read(jpgPath), jpg);

    // 删除：文件与缓存都没了；再删一次也不报错
    await fresh.delete(path);
    expect(file.existsSync(), isFalse);
    expect(await fresh.read(path), isNull);
    await fresh.delete(path);

    // 连续保存不撞名
    final again = await fresh.save(_demoCover);
    expect(again, isNot(path));
  });

  test('从文件仓库恢复封面：restoreCover 读回字节，缺文件时置空', () async {
    final root = await Directory.systemTemp.createTemp('shoupan_restore_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final store = CoverStore(directory: () async => root);
    final path = await store.save(_demoCover);

    const crop = CoverCrop(zoom: 1.5, cx: .6, cy: .4);
    final controller = TodayController(date: DateTime(2026, 12, 16));
    addTearDown(controller.dispose);
    controller.completeReview(
      ReviewSummary(
        mood: MoodPattern.restless,
        word: '忍',
        quote: '又跌了。',
        records: 3,
        held: 2,
        discipline: '守',
        coverPath: path,
        coverCrop: crop,
      ),
    );
    // 冷启动 / 模拟从 Drift 读回：只有路径与取景，没有字节
    expect(controller.coverBytes, isNull);
    expect(controller.review.coverCrop, crop);
    await controller.restoreCover(store);
    expect(controller.coverBytes, _demoCover);

    final missing = TodayController(date: DateTime(2026, 12, 16));
    addTearDown(missing.dispose);
    missing.completeReview(
      const ReviewSummary(
        mood: MoodPattern.calm,
        word: '静',
        quote: '今天，记下来了。',
        records: 0,
        held: 0,
        discipline: '—',
        coverPath: 'covers/missing.jpg',
      ),
    );
    await missing.restoreCover(store);
    expect(missing.coverBytes, isNull);
  });

  testWidgets('冷启动恢复：已复盘 + 封面路径但无字节时，自动从仓库读回并贴到卡上',
      (WidgetTester tester) async {
    final store = _MemCoverStore();
    store.files['covers/restored.jpg'] = _demoCover;
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.reviewed,
    );
    addTearDown(controller.dispose);
    controller.completeReview(
      const ReviewSummary(
        mood: MoodPattern.restless,
        word: '忍',
        quote: '又跌了。',
        records: 3,
        held: 2,
        discipline: '守',
        coverPath: 'covers/restored.jpg',
        coverCrop: CoverCrop(zoom: 1.5, cx: .4, cy: .6),
      ),
    );
    expect(controller.coverBytes, isNull);

    await _pumpPhone(tester, controller, coverStore: store);
    await tester.pump();
    expect(controller.coverBytes, _demoCover);
    expect(find.byType(CoverImageView), findsOneWidget);
    expect(find.text('忍'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('封面取景：放大、拖动、重置，关闭不保存；完成后随封存进入总结',
      (WidgetTester tester) async {
    final result = await _openWizardDirect(
      tester,
      initialDraft: ReviewDraft(
        mood: MoodPattern.restless,
        coverBytes: _demoCover,
      ),
      initialPage: 4,
    );

    expect(find.byKey(const ValueKey('review-cover-crop')), findsOneWidget);
    await _openCropSheet(tester);
    expect(find.text('调整封面取景'), findsOneWidget);
    expect(find.text('1.0×'), findsOneWidget);

    // ＋ / − 按 0.25 步进
    await tester.tap(find.byKey(const ValueKey('cover-crop-zoom-in')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('cover-crop-zoom-in')));
    await tester.pump();
    expect(find.text('1.5×'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cover-crop-zoom-out')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('cover-crop-zoom-out')));
    await tester.pump();
    expect(find.text('1.0×'), findsOneWidget);

    // 重置：放大 + 拖动后一键回到 3:4 居中
    await tester.tap(find.byKey(const ValueKey('cover-crop-zoom-in')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('cover-crop-zoom-in')));
    await tester.pump();
    await _dragCropFrame(tester, const Offset(64, 0));
    await tester.tap(find.byKey(const ValueKey('cover-crop-reset')));
    await tester.pump();
    expect(find.text('1.0×'), findsOneWidget);

    // 关闭（×）不保存取景
    await tester.tap(find.byKey(const ValueKey('cover-crop-close')));
    await tester.pumpAndSettle();
    expect(find.text('调整封面取景'), findsNothing);

    // 再打开仍是 1.0×；放大到 1.5× 并向左拖，完成后封存
    await _openCropSheet(tester);
    expect(find.text('1.0×'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cover-crop-zoom-in')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('cover-crop-zoom-in')));
    await tester.pump();
    await _dragCropFrame(tester, const Offset(-64, 0));
    expect(find.text('1.5×'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cover-crop-done')));
    await tester.pumpAndSettle();
    expect(find.text('调整封面取景'), findsNothing);

    await tester.tap(find.text('封存今天'));
    await tester.pump();
    await tester.pumpAndSettle();

    final draft = result();
    expect(draft, isNotNull);
    expect(draft!.coverCrop.zoom, 1.5);
    expect(draft.coverCrop.cx, greaterThan(.5));
    expect(draft.coverCrop.cy, closeTo(.5, 1e-9));
    expect(tester.takeException(), isNull);
  });

  testWidgets('封面落盘：封存只存相对路径；修改读回；移除 / 换图清理旧文件',
      (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.afterClose,
    );
    addTearDown(controller.dispose);
    final store = _MemCoverStore();
    var pickCalls = 0;
    await _pumpPhone(
      tester,
      controller,
      coverStore: store,
      pickCover: () async {
        pickCalls++;
        return _demoCover;
      },
    );

    Future<void> toQ5() async {
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text('下一步'));
        await tester.pumpAndSettle();
      }
      expect(find.text('复盘 · 第 5 问 / 共 5 问'), findsOneWidget);
    }

    // 首次封存：新选的图写入仓库，总结只带相对路径
    await _openWizard(tester, controller);
    await tester.tap(find.text('冷静'));
    await tester.pump(const Duration(milliseconds: 220));
    await toQ5();
    await tester.ensureVisible(find.byKey(const ValueKey('review-cover-pick')));
    await tester.tap(find.byKey(const ValueKey('review-cover-pick')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('封存今天'));
    await tester.pump();
    await tester.pumpAndSettle();

    final firstPath = controller.review.coverPath!;
    expect(firstPath, 'covers/mem_0.jpg');
    expect(store.files.keys.toList(), [firstPath]);
    expect(store.files[firstPath], _demoCover);
    expect(controller.coverBytes, _demoCover);
    await _drainSnackBar(tester);

    // 修改：从仓库读回封面字节 → 第 5 问直接显示缩略图
    await tester.tap(find.text('修改'));
    await tester.pumpAndSettle();
    await toQ5();
    expect(find.text('封面已放好'), findsOneWidget);
    expect(find.byType(CoverImageView), findsOneWidget);

    // 移除封面 → 封存：旧文件被删、卡片回到大情绪圆
    await tester.tap(find.byKey(const ValueKey('review-cover-remove')));
    await tester.pumpAndSettle();
    expect(find.text('放一张截图当封面'), findsOneWidget);
    await tester.tap(find.text('封存今天'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(controller.review.coverPath, isNull);
    expect(controller.coverBytes, isNull);
    expect(store.files, isEmpty);
    expect(find.byType(CoverImageView), findsNothing);
    await _drainSnackBar(tester);

    // 再放一张 → 新文件
    await tester.tap(find.text('修改'));
    await tester.pumpAndSettle();
    await toQ5();
    await tester.ensureVisible(find.byKey(const ValueKey('review-cover-pick')));
    await tester.tap(find.byKey(const ValueKey('review-cover-pick')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('封存今天'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(controller.review.coverPath, 'covers/mem_1.jpg');
    expect(store.files.keys.toList(), ['covers/mem_1.jpg']);
    await _drainSnackBar(tester);

    // 只改取景（不换图）：沿用原文件，不产生新文件
    await tester.tap(find.text('修改'));
    await tester.pumpAndSettle();
    await toQ5();
    await _openCropSheet(tester);
    await tester.tap(find.byKey(const ValueKey('cover-crop-zoom-in')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('cover-crop-done')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('封存今天'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(controller.review.coverPath, 'covers/mem_1.jpg');
    expect(controller.review.coverCrop.zoom, 1.25);
    expect(store.files.keys.toList(), ['covers/mem_1.jpg']);
    await _drainSnackBar(tester);

    // 换一张图 → 写新文件并清理旧文件
    await tester.tap(find.text('修改'));
    await tester.pumpAndSettle();
    await toQ5();
    await tester.tap(find.byKey(const ValueKey('review-cover-repick')));
    await tester.pumpAndSettle();
    expect(pickCalls, 3);
    await tester.tap(find.text('封存今天'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(controller.review.coverPath, 'covers/mem_2.jpg');
    expect(store.files.keys.toList(), ['covers/mem_2.jpg']);
    expect(controller.review.coverCrop, CoverCrop.initial); // 换图取景归零
    await _drainSnackBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('分享盘后卡：导出交给存相册 / 系统分享，命名与边界尺寸正确',
      (WidgetTester tester) async {
    final draft = ReviewDraft(
      mood: MoodPattern.restless,
      word: '忍',
      tomorrow: '先等十分钟，再决定',
      score: 7,
      note: '群里都在喊抄底',
      coverBytes: _demoCover,
    );
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.afterClose,
    );
    addTearDown(controller.dispose);
    controller.completeReview(
      draft.toSummary(records: 3, held: 2, coverPath: 'covers/x.jpg'),
      coverBytes: _demoCover,
    );

    final saved = <(Uint8List, String)>[];
    final shared = <(Uint8List, String, Rect?)>[];
    GlobalKey? capturedKey;
    final png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4]);
    final actions = CardShareActions(
      capture: (key) async {
        capturedKey = key;
        return png;
      },
      saveToGallery: (bytes, {required name}) async {
        saved.add((bytes, name));
      },
      share: (bytes, {required name, origin}) async {
        shared.add((bytes, name, origin));
      },
    );
    await _pumpPhone(tester, controller, shareActions: actions);

    await tester.tap(find.text('分享'));
    await tester.pumpAndSettle();
    expect(find.text('分享盘后卡'), findsOneWidget);
    expect(find.text('导出 3 倍图 · 1074 × 1806 PNG'), findsOneWidget);
    // 预览的就是整张盘后卡（含封面取景、打分、一段话）
    expect(find.byType(ClosingCard), findsOneWidget);
    expect(find.byType(CoverImageView), findsOneWidget);
    expect(find.text('7/10'), findsOneWidget);
    expect(find.text('先等十分钟，再决定。'), findsOneWidget);

    // 存相册：先出图再写入，成功后提示
    await tester.tap(find.byKey(const ValueKey('card-share-save')));
    await tester.pumpAndSettle();
    expect(saved, hasLength(1));
    expect(saved.single.$1, png);
    expect(saved.single.$2, 'shoupan-card-20261216');
    expect(find.text('已存到相册'), findsOneWidget);
    // 导出边界包住整张海报：314 卡 + 22×2 留白 = 358×602（×3 = 1074×1806）
    expect(capturedKey, isNotNull);
    final boundary = capturedKey!.currentContext!.findRenderObject();
    expect(boundary, isA<RenderRepaintBoundary>());
    expect(boundary!.paintBounds.size.width, 358);
    expect(boundary.paintBounds.size.height, 602);

    // 分享给朋友：带 iPad 锚点矩形
    await tester.tap(find.byKey(const ValueKey('card-share-system')));
    await tester.pumpAndSettle();
    expect(shared, hasLength(1));
    expect(shared.single.$1, png);
    expect(shared.single.$2, 'shoupan-card-20261216');
    final origin = shared.single.$3;
    expect(origin, isNotNull);
    expect(origin!.width, greaterThan(0));
    expect(origin.height, greaterThan(0));
    expect(find.text('已打开系统分享'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('card-share-close')));
    await tester.pumpAndSettle();
    expect(find.text('今天，\n封存了。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('分享盘后卡：存相册 / 系统分享失败有提示，可重试', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var failSave = true;
    var captures = 0;
    final actions = CardShareActions(
      capture: (key) async {
        captures++;
        return Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);
      },
      saveToGallery: (bytes, {required name}) async {
        if (failSave) throw Exception('相册拒绝了');
      },
      share: (bytes, {required name, origin}) async {
        throw Exception('分享面板打不开');
      },
    );
    final review = const ReviewDraft(mood: MoodPattern.calm, word: '静')
        .toSummary(records: 1, held: 1);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperTheme(),
        home: CardSharePage(
          date: DateTime(2026, 12, 16),
          review: review,
          cardNo: '0012',
          actions: actions,
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('card-share-save')));
    await tester.pumpAndSettle();
    expect(find.text('没存进去，再试一次看看'), findsOneWidget);
    expect(captures, 1);

    failSave = false;
    await tester.tap(find.byKey(const ValueKey('card-share-save')));
    await tester.pumpAndSettle();
    expect(find.text('已存到相册'), findsOneWidget);
    expect(captures, 2);

    await tester.tap(find.byKey(const ValueKey('card-share-system')));
    await tester.pumpAndSettle();
    expect(find.text('没打开分享，再试一次看看'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RepaintBoundary 实际出图：3 倍 PNG（1074 × 1806）', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperTheme(),
        home: Scaffold(
          backgroundColor: Paper.paper,
          body: SingleChildScrollView(
            child: RepaintBoundary(
              key: key,
              child: Container(
                color: Paper.paper,
                padding: const EdgeInsets.all(22),
                child: ClosingCard(
                  width: 314,
                  date: DateTime(2026, 12, 16),
                  mood: MoodPattern.restless,
                  feel: FeelPattern.crash,
                  word: '忍',
                  quote: '先等十分钟，再决定。',
                  records: 3,
                  held: 2,
                  discipline: '守',
                  score: 7,
                  note: '群里都在喊抄底',
                  coverBytes: _demoCover,
                  cardNo: '0012',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final bytes = await tester.runAsync(() => captureCardPng(key));
    expect(bytes, isNotNull);
    expect(bytes!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);

    final size = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final result = Size(
        frame.image.width.toDouble(),
        frame.image.height.toDouble(),
      );
      frame.image.dispose();
      codec.dispose();
      return result;
    });
    expect(size, const Size(1074, 1806));
  });


  // ------------------------------------------------------------ 快速记录面板（02 屏）

  testWidgets('快速记录：悬浮 ＋ 打开弹层，选类型/情绪/写一句/标签（含自定义）→ 记下来入时间线',
      (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.intraday,
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('记一笔'), findsOneWidget);
    expect(find.text('没想好也能记 · 之后可以再改'), findsOneWidget);
    // 类型 4 格都在（默认 = 手痒；第 1 笔演示记录的 kind 标签也叫「手痒」）
    expect(find.byKey(const ValueKey('quick-type-urge')), findsOneWidget);
    expect(find.byKey(const ValueKey('quick-type-thought')), findsOneWidget);
    expect(find.byKey(const ValueKey('quick-type-did')), findsOneWidget);
    expect(find.byKey(const ValueKey('quick-type-hold')), findsOneWidget);

    // 换类型 / 选情绪 / 写一句 / 选标签 + 自定义标签
    await tester.tap(find.byKey(const ValueKey('quick-type-thought')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('躁动'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.enterText(find.byKey(const ValueKey('quick-text')), '有点想加仓');
    await tester.tap(find.byKey(const ValueKey('quick-tag-追高')));
    await tester.pump(const Duration(milliseconds: 160));
    await tester.tap(find.byKey(const ValueKey('quick-tag-FOMO')));
    await tester.pump(const Duration(milliseconds: 160));
    await tester.tap(find.byKey(const ValueKey('quick-tag-add')));
    await tester.pumpAndSettle();
    expect(find.text('自定义标签'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('quick-tag-input')), '手快');
    await tester.tap(find.byKey(const ValueKey('quick-tag-confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('quick-tag-手快')), findsOneWidget);

    // 记下来：关闭弹层、追加到时间线、写入提示
    await tester.tap(find.byKey(const ValueKey('quick-submit')));
    await tester.pumpAndSettle();
    expect(find.text('记一笔'), findsNothing);
    expect(controller.notes, hasLength(4));
    final saved = controller.notes.last;
    expect(saved.time, matches(RegExp(r'^\d{2}:\d{2}$')));
    expect(saved.kind, NoteKind.thought);
    expect(saved.mood, MoodPattern.restless);
    expect(saved.text, '有点想加仓');
    expect(saved.tags, ['追高', 'FOMO', '手快']);
    expect(saved.displayText, '有点想加仓');

    expect(find.text('有点想加仓'), findsOneWidget);
    expect(find.text('记下了 · 今天第 4 笔'), findsOneWidget);
    expect(find.text('盘中记了 4 条 · 收盘后再花 5 分钟复盘'), findsOneWidget);
    expect(find.text('今天 · 4 条'), findsOneWidget);
    await _drainSnackBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('快速记录：从「忍住了」/「随手记一句」进入类型对应，空文字有兜底，× 关闭不记录',
      (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.intraday,
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);

    // 忍住了 → 默认类型「忍住」，什么都不填直接记：空文字按类型兜底
    await tester.tap(find.text('忍住了'));
    await tester.pumpAndSettle();
    expect(find.text('记一笔'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quick-submit')));
    await tester.pumpAndSettle();
    expect(controller.notes, hasLength(4));
    final held = controller.notes.last;
    expect(held.kind, NoteKind.hold);
    expect(held.text, '');
    expect(held.mood, isNull);
    expect(held.tags, isEmpty);
    expect(held.displayText, '忍住了，没动手');
    expect(find.text('忍住了，没动手'), findsOneWidget);
    await _drainSnackBar(tester);

    // 随手记一句 → 默认类型「念头」；× 关闭不产生记录
    await tester.tap(find.text('随手记一句'));
    await tester.pumpAndSettle();
    expect(find.text('记一笔'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quick-record-close')));
    await tester.pumpAndSettle();
    expect(find.text('记一笔'), findsNothing);
    expect(controller.notes, hasLength(4));

    // 再开一次：类型确实是「念头」，短按 mic 给出「按住说话」提示，情绪可点两次取消
    await tester.tap(find.text('随手记一句'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick-mic')));
    await tester.pump();
    expect(find.text('按住说话，松手转成文字'), findsOneWidget);
    await tester.tap(find.text('轻松'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.tap(find.text('轻松'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.tap(find.byKey(const ValueKey('quick-submit')));
    await tester.pumpAndSettle();
    final thought = controller.notes.last;
    expect(thought.kind, NoteKind.thought);
    expect(thought.mood, isNull);
    expect(thought.displayText, '冒出一个念头');
    expect(find.text('冒出一个念头'), findsOneWidget);
    await _drainSnackBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('快速记录：小屏 360×780 与键盘弹起（遮住 320）都不溢出',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.intraday,
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller, size: const Size(360, 780));

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('记一笔'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // 弹层内能滚到「记下来」并提交（默认手痒 → 呼吸页 → 追问页，键盘还在也不溢出）
    await tester.ensureVisible(find.byKey(const ValueKey('quick-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick-submit')));
    await _waitForBreath(tester);
    expect(find.text('吸气'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('calm-skip')));
    await tester.pumpAndSettle();
    expect(find.text('真的下单了吗？'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('ask-no')));
    await tester.pumpAndSettle();
    expect(controller.notes, hasLength(4));
    await _drainSnackBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('快速记录：固定时间戳、初始情绪可取消、返回草稿字段完整',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    TodayNote? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  result = await showQuickRecordSheet(
                    context,
                    initialKind: NoteKind.did,
                    initialMood: MoodPattern.calm,
                    now: DateTime(2026, 12, 16, 14, 37),
                  );
                },
                child: const Text('打开'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    // 初始情绪「冷静」点一下取消
    await tester.tap(find.text('冷静'));
    await tester.pump(const Duration(milliseconds: 220));
    // 自定义标签取消 / 空输入不添加
    await tester.tap(find.byKey(const ValueKey('quick-tag-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick-tag-confirm')));
    await tester.pump();
    expect(find.text('自定义标签'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('quick-tag-input')), '   ');
    await tester.tap(find.byKey(const ValueKey('quick-tag-confirm')));
    await tester.pump();
    expect(find.text('自定义标签'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quick-tag-cancel')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quick-submit')));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.time, '14:37');
    expect(result!.kind, NoteKind.did);
    expect(result!.mood, isNull);
    expect(result!.text, '');
    expect(result!.tags, isEmpty);
    expect(result!.displayText, '记了一笔操作');
  });

  testWidgets('手痒冷静呼吸：吸气 → 呼气 3 秒走完，接着问「真的下单了吗？」→「没有，忍住了」记入时间线',
      (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.intraday,
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);

    await tester.tap(find.text('手痒了？'));
    await tester.pumpAndSettle();
    expect(find.text('记一笔'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('quick-text')), '想追一下');
    await tester.tap(find.byKey(const ValueKey('quick-submit')));
    await _waitForBreath(tester);

    // 弹层已收起，进入呼吸页：吸气 + 文案 + 倒计时 + 跳过呼吸；这 3 秒里还没写进时间线
    expect(find.text('记一笔'), findsNothing);
    expect(find.byKey(const ValueKey('calm-breath-page')), findsOneWidget);
    expect(find.text('手痒 · 先冷静 3 秒'), findsOneWidget);
    expect(find.text('吸气'), findsOneWidget);
    expect(find.text('让冲动和行动，隔 3 秒'), findsOneWidget);
    expect(find.byKey(const ValueKey('calm-countdown')), findsOneWidget);
    expect(find.text('跳过呼吸'), findsOneWidget);
    expect(find.text('真的下单了吗？'), findsNothing);
    expect(controller.notes, hasLength(3));

    // 前 1.5 秒一直是吸气，还没切到呼气
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('吸气'), findsOneWidget);
    expect(find.text('真的下单了吗？'), findsNothing);
    expect(controller.notes, hasLength(3));

    // 过了 1.5 秒切到呼气（此时仍在呼吸，记录还没交出去）
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('呼气'), findsOneWidget);
    expect(find.text('吸气'), findsNothing);
    expect(find.text('真的下单了吗？'), findsNothing);
    expect(controller.notes, hasLength(3));

    // 3 秒走完 → 同一页切到追问「真的下单了吗？」，记录仍未入时间线
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('calm-breath-page')), findsNothing);
    expect(find.byKey(const ValueKey('calm-ask-page')), findsOneWidget);
    expect(find.text('真的下单了吗？'), findsOneWidget);
    expect(find.text('没有，忍住了'), findsOneWidget);
    expect(find.text('下单了'), findsOneWidget);
    expect(find.text('先跳过'), findsOneWidget);
    expect(controller.notes, hasLength(3));

    // 答「没有，忍住了」→ 收起，记录进时间线；库里的 kind 仍是手痒，时间线显示为「忍住」
    await tester.tap(find.byKey(const ValueKey('ask-no')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('calm-ask-page')), findsNothing);
    expect(controller.notes, hasLength(4));
    final saved = controller.notes.last;
    expect(saved.kind, NoteKind.urge);
    expect(saved.acted, isFalse);
    expect(saved.text, '想追一下');
    expect(saved.displayKind, NoteKind.hold);
    expect(controller.heldCount, 3); // 演示 2 条（手痒 + 忍住）+ 这一条
    expect(find.text('想追一下'), findsOneWidget);
    expect(find.text('记下了 · 这次忍住了'), findsOneWidget);
    await _drainSnackBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('手痒追问：跳过呼吸直接问「真的下单了吗？」→「下单了」按做了记；念头 / 做了不经过',
      (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.intraday,
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);

    // 悬浮 ＋ 默认手痒：提交后进呼吸页，点「跳过呼吸」直接到追问
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick-submit')));
    await _waitForBreath(tester);
    expect(find.byKey(const ValueKey('calm-breath-page')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('calm-skip')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('calm-breath-page')), findsNothing);
    expect(find.byKey(const ValueKey('calm-ask-page')), findsOneWidget);
    expect(find.text('真的下单了吗？'), findsOneWidget);
    expect(controller.notes, hasLength(3));

    // 答「下单了」→ kind 仍记手痒（冲动），acted=true（行动）；时间线显示为「做了」+ 兜底句
    await tester.tap(find.byKey(const ValueKey('ask-yes')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('calm-ask-page')), findsNothing);
    expect(controller.notes, hasLength(4));
    final saved = controller.notes.last;
    expect(saved.kind, NoteKind.urge);
    expect(saved.acted, isTrue);
    expect(saved.actedOnUrge, isTrue);
    expect(saved.displayKind, NoteKind.did);
    expect(saved.displayText, '手痒没忍住，下单了');
    expect(controller.heldCount, 2); // 动手了不算「忍住了」
    expect(find.text('手痒没忍住，下单了'), findsOneWidget);
    expect(find.text('记下了 · 下单了，记下这一笔'), findsOneWidget);
    await _drainSnackBar(tester);

    // 非手痒类型：提交后直接记下，不出现呼吸 / 追问
    await tester.tap(find.text('随手记一句'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('calm-breath-page')), findsNothing);
    expect(find.byKey(const ValueKey('calm-ask-page')), findsNothing);
    expect(controller.notes, hasLength(5));
    expect(controller.notes.last.kind, NoteKind.thought);
    expect(controller.notes.last.acted, isNull);
    expect(find.text('记下了 · 今天第 5 笔'), findsOneWidget);
    await _drainSnackBar(tester);

    // 悬浮 ＋ 里手动切成「做了」也不经过
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick-type-did')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('quick-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('calm-ask-page')), findsNothing);
    expect(controller.notes, hasLength(6));
    expect(controller.notes.last.kind, NoteKind.did);
    await _drainSnackBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('手痒追问：点「先跳过」或系统返回 → 记录仍记下，回答留空（仍是手痒）',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    TodayNote? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  result = await showQuickRecordSheet(
                    context,
                    now: DateTime(2026, 12, 16, 10, 45),
                    breathDuration: const Duration(milliseconds: 1200),
                  );
                },
                child: const Text('打开'),
              ),
            ),
          ),
        ),
      ),
    );

    // 第一次：缩短到 1.2 秒，走完自动进追问 →「先跳过」
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick-submit')));
    await _waitForBreath(tester);
    expect(find.text('吸气'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('calm-ask-page')), findsOneWidget);
    expect(result, isNull); // 还没答，记录还没交出去
    await tester.tap(find.byKey(const ValueKey('ask-skip')));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.time, '10:45');
    expect(result!.kind, NoteKind.urge);
    expect(result!.acted, isNull);
    expect(result!.displayKind, NoteKind.urge);
    expect(result!.displayText, '手痒了，先记一笔');

    // 第二次：呼吸中系统返回 → 记录照样交回，回答留空
    result = null;
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick-submit')));
    await _waitForBreath(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.time, '10:45');
    expect(result!.kind, NoteKind.urge);
    expect(result!.acted, isNull);
    expect(find.byKey(const ValueKey('calm-breath-page')), findsNothing);
    expect(find.byKey(const ValueKey('calm-ask-page')), findsNothing);
  });

  test('TodayNote.acted：手痒的回答决定显示类型 / 兜底句 / 是否算忍住了', () {
    const base = TodayNote(time: '10:45', kind: NoteKind.urge, text: '');
    expect(base.acted, isNull);
    expect(base.displayKind, NoteKind.urge);
    expect(base.displayText, '手痒了，先记一笔');
    expect(base.actedOnUrge, isFalse);

    final no = base.withActed(false);
    expect(no.acted, isFalse);
    expect(no.displayKind, NoteKind.hold);
    expect(no.displayText, '手痒了，没下单');
    expect(no.actedOnUrge, isFalse);

    final yes = base.withActed(true);
    expect(yes.acted, isTrue);
    expect(yes.displayKind, NoteKind.did);
    expect(yes.displayText, '手痒没忍住，下单了');
    expect(yes.actedOnUrge, isTrue);

    // 写了文字就显示原文；非手痒类型不受 acted 影响
    expect(
      const TodayNote(time: '10:45', kind: NoteKind.urge, text: '想追一下')
          .withActed(true)
          .displayText,
      '想追一下',
    );
    expect(
      const TodayNote(
        time: '10:45',
        kind: NoteKind.thought,
        text: '',
        acted: true,
      ).displayKind,
      NoteKind.thought,
    );

    // 统计：手痒没下单 / 没答都算忍住了；答了下单了不算
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.intraday,
      notes: const [
        TodayNote(time: '09:30', kind: NoteKind.urge, text: ''),
        TodayNote(time: '09:40', kind: NoteKind.urge, text: '', acted: false),
        TodayNote(time: '09:50', kind: NoteKind.urge, text: '', acted: true),
        TodayNote(time: '10:00', kind: NoteKind.hold, text: ''),
        TodayNote(time: '10:10', kind: NoteKind.thought, text: ''),
      ],
    );
    addTearDown(controller.dispose);
    expect(controller.heldCount, 3);
  });

  testWidgets('这一笔：事后补答 / 改答「真的下单了吗？」→ 时间线徽章与忍住计数同步',
      (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.intraday,
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);
    expect(controller.heldCount, 2);

    // 点第一条手痒记录：详情回填时间、原文、情绪、标签；「真的下单了吗？」可选
    await tester.tap(find.byKey(const ValueKey('note-tile-0')));
    await tester.pumpAndSettle();
    expect(find.text('这一笔'), findsOneWidget);
    expect(find.text('09:47'), findsNWidgets(2));
    expect(find.text('真的下单了吗？'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('detail-text')))
          .controller!
          .text,
      '想追一下，但没动',
    );
    expect(find.byKey(const ValueKey('detail-tag-追高')), findsOneWidget);
    expect(find.byKey(const ValueKey('detail-tag-FOMO')), findsOneWidget);

    // 补答「没有，忍住了」→ 保存修改
    await tester.tap(find.byKey(const ValueKey('detail-acted-no')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('detail-save')));
    await tester.pumpAndSettle();
    expect(find.text('这一笔'), findsNothing);
    expect(controller.notes.first.acted, isFalse);
    expect(controller.notes.first.displayKind, NoteKind.hold);
    // 没下单照旧算忍住了（手痒没答本来也算）
    expect(controller.heldCount, 2);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('note-tile-0')),
        matching: find.text('忍住'),
      ),
      findsOneWidget,
    );
    expect(find.text('已更新这一笔'), findsOneWidget);
    await _drainSnackBar(tester);

    // 再点开改成「下单了」→ 徽章变「做了」，不再算忍住了
    await tester.tap(find.byKey(const ValueKey('note-tile-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('detail-acted-yes')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('detail-save')));
    await tester.pumpAndSettle();
    expect(controller.notes.first.acted, isTrue);
    expect(controller.heldCount, 1);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('note-tile-0')),
        matching: find.text('做了'),
      ),
      findsOneWidget,
    );
    await _drainSnackBar(tester);

    // 再点一次已选的「下单了」= 取消回答，回到「手痒」（没答又算忍住了）
    await tester.tap(find.byKey(const ValueKey('note-tile-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('detail-acted-yes')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('detail-save')));
    await tester.pumpAndSettle();
    expect(controller.notes.first.acted, isNull);
    expect(controller.heldCount, 2);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('note-tile-0')),
        matching: find.text('手痒'),
      ),
      findsOneWidget,
    );
    await _drainSnackBar(tester);

    // 点 × 关闭：改了也不保存
    await tester.tap(find.byKey(const ValueKey('note-tile-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('detail-acted-yes')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('note-detail-close')));
    await tester.pumpAndSettle();
    expect(find.text('这一笔'), findsNothing);
    expect(controller.notes.first.acted, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('这一笔：改类型 / 文字 / 情绪 / 标签；改成非手痒后「真的下单了吗？」收起且回答清空',
      (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.intraday,
      notes: const [
        TodayNote(
          time: '10:05',
          kind: NoteKind.urge,
          text: '想追一下',
          acted: false,
          mood: MoodPattern.restless,
          tags: ['追高', '手快'],
        ),
        TodayNote(time: '10:30', kind: NoteKind.thought, text: '跌成这样，是不是该抄底？'),
      ],
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);
    expect(controller.heldCount, 1);

    // 念头记录没有「真的下单了吗？」
    await tester.tap(find.byKey(const ValueKey('note-tile-1')));
    await tester.pumpAndSettle();
    expect(find.text('这一笔'), findsOneWidget);
    expect(find.text('真的下单了吗？'), findsNothing);

    // 切成手痒 → 出现追问（初始未答）；选「下单了」后再切回念头 → 追问收起、回答清空
    await tester.tap(find.byKey(const ValueKey('detail-type-urge')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('真的下单了吗？'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('detail-acted-yes')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('detail-type-thought')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('真的下单了吗？'), findsNothing);

    // 补一句 + 选情绪 + 选标签
    await tester.enterText(
      find.byKey(const ValueKey('detail-text')),
      '算了，先看着',
    );
    await tester.tap(find.text('躁动'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.tap(find.byKey(const ValueKey('detail-tag-FOMO')));
    await tester.pump(const Duration(milliseconds: 160));
    await tester.tap(find.byKey(const ValueKey('detail-save')));
    await tester.pumpAndSettle();
    final saved = controller.notes[1];
    expect(saved.kind, NoteKind.thought);
    expect(saved.text, '算了，先看着');
    expect(saved.mood, MoodPattern.restless);
    expect(saved.tags, ['FOMO']);
    expect(saved.acted, isNull);
    expect(saved.time, '10:30');
    expect(find.text('算了，先看着'), findsOneWidget);
    expect(find.text('想追一下'), findsOneWidget);
    await _drainSnackBar(tester);

    // 第一条：自定义标签「手快」回填；已答「没有」再点一下取消 → 回到未答（没答也算忍住了）
    await tester.tap(find.byKey(const ValueKey('note-tile-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('detail-tag-手快')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('detail-acted-no')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('detail-save')));
    await tester.pumpAndSettle();
    expect(controller.notes.first.acted, isNull);
    expect(controller.notes.first.displayKind, NoteKind.urge);
    expect(controller.heldCount, 1);
    await _drainSnackBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('这一笔：删除前要确认；取消不删，确认后连同「真的下单了吗？」的回答一起删掉',
      (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.intraday,
      notes: const [
        TodayNote(
          time: '09:47',
          kind: NoteKind.urge,
          text: '想追一下',
          acted: true,
        ),
        TodayNote(time: '10:52', kind: NoteKind.hold, text: '把软件关了'),
        TodayNote(time: '13:31', kind: NoteKind.thought, text: '是不是该抄底？'),
      ],
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller);
    expect(controller.notes, hasLength(3));
    expect(controller.heldCount, 1);

    await tester.tap(find.byKey(const ValueKey('note-tile-0')));
    await tester.pumpAndSettle();
    expect(find.text('这一笔'), findsOneWidget);

    // 删除 → 先弹确认，说明回答一起删；取消回到详情，不删
    await tester.tap(find.byKey(const ValueKey('detail-delete')));
    await tester.pumpAndSettle();
    expect(find.text('删除这一笔？'), findsOneWidget);
    expect(find.textContaining('一起删掉'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('detail-delete-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('删除这一笔？'), findsNothing);
    expect(find.text('这一笔'), findsOneWidget);
    expect(controller.notes, hasLength(3));

    // 再点删除并确认：记录从时间线消失，条数 / 计数同步，提示
    await tester.tap(find.byKey(const ValueKey('detail-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('detail-delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('这一笔'), findsNothing);
    expect(controller.notes, hasLength(2));
    expect(controller.notes.any((n) => n.acted == true), isFalse);
    expect(controller.heldCount, 1);
    expect(find.text('想追一下'), findsNothing);
    expect(find.text('把软件关了'), findsOneWidget);
    expect(find.text('今天 · 2 条'), findsOneWidget);
    expect(find.text('盘中记了 2 条 · 收盘后再花 5 分钟复盘'), findsOneWidget);
    expect(find.text('删掉了这一笔'), findsOneWidget);
    await _drainSnackBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('这一笔：小屏 360×780 与键盘弹起（遮住 320）都不溢出',
      (WidgetTester tester) async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.intraday,
    );
    addTearDown(controller.dispose);
    await _pumpPhone(tester, controller, size: const Size(360, 780));

    await tester.tap(find.byKey(const ValueKey('note-tile-0')));
    await tester.pumpAndSettle();
    expect(find.text('这一笔'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 先补答，再弹起键盘
    await tester.tap(find.byKey(const ValueKey('detail-acted-no')));
    await tester.pump(const Duration(milliseconds: 200));
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // 键盘还在也能滚到「保存修改」并提交
    await tester.ensureVisible(find.byKey(const ValueKey('detail-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('detail-save')));
    await tester.pumpAndSettle();
    expect(controller.notes.first.acted, isFalse);
    expect(find.text('已更新这一笔'), findsOneWidget);
    await _drainSnackBar(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('全部记录：按日期倒序分组，统计「真的下单了吗？」，回答筛选 + 搜索', (tester) async {
    final today = DateTime(2026, 12, 22);
    final yesterday = DateTime(2026, 12, 21);
    await _pumpAllRecords(
      tester,
      today: today,
      days: [
        DayNotes(
          date: today,
          notes: const [
            TodayNote(
              time: '09:47',
              kind: NoteKind.urge,
              text: '想追一下，但没动',
              tags: ['追高'],
            ),
            TodayNote(time: '10:52', kind: NoteKind.hold, text: '把软件关了'),
            TodayNote(
              time: '13:31',
              kind: NoteKind.thought,
              text: '跌成这样，是不是该抄底？',
            ),
          ],
        ),
        DayNotes(
          date: yesterday,
          notes: const [
            TodayNote(
              time: '09:36',
              kind: NoteKind.urge,
              text: '高开想追',
              acted: false,
              tags: ['FOMO'],
            ),
            TodayNote(
              time: '10:48',
              kind: NoteKind.urge,
              text: '还是追了一笔',
              acted: true,
              tags: ['追高'],
            ),
            TodayNote(time: '14:02', kind: NoteKind.did, text: '按计划减了一成'),
          ],
        ),
      ],
    );

    // 标题 + 总数 + 按日期倒序（今天在上，昨天在下）
    expect(find.text('全部记录'), findsOneWidget);
    expect(find.text('共 6 条 · 按日期倒序'), findsOneWidget);
    final todayGroup = find.byKey(const ValueKey('all-day-2026-12-22'));
    final yesterdayGroup = find.byKey(const ValueKey('all-day-2026-12-21'));
    expect(todayGroup, findsOneWidget);
    expect(yesterdayGroup, findsOneWidget);
    expect(
      tester.getTopLeft(todayGroup).dy,
      lessThan(tester.getTopLeft(yesterdayGroup).dy),
    );
    expect(
      find.descendant(of: todayGroup, matching: find.text('今天')),
      findsOneWidget,
    );

    // 每条手痒记录都带「真的下单了吗？」的回答行；徽章按回答显示
    expect(find.text('真的下单了吗？ · 还没答，点开补答'), findsOneWidget);
    expect(find.text('真的下单了吗？ · 没有，忍住了'), findsOneWidget);
    expect(find.text('真的下单了吗？ · 下单了'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('all-note-2026-12-22-0')),
        matching: find.text('手痒'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('all-note-2026-12-21-0')),
        matching: find.text('忍住'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('all-note-2026-12-21-1')),
        matching: find.text('做了'),
      ),
      findsOneWidget,
    );

    // 统计卡：手痒 3 次 → 没下单 1 / 下单了 1 / 还没答 1，动手 33%
    expect(find.text('手痒之后，真的下单了吗？'), findsOneWidget);
    expect(find.text('动手 1 / 3 次 · 33%'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('all-stat-no')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('all-stat-yes')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('all-stat-unanswered')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    // 筛选「下单了」：只剩答了下单了的那条，今天整天不显示
    await tester.tap(find.byKey(const ValueKey('all-filter-yes')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('还是追了一笔'), findsOneWidget);
    expect(find.text('想追一下，但没动'), findsNothing);
    expect(find.text('把软件关了'), findsNothing);
    expect(find.byKey(const ValueKey('all-day-2026-12-22')), findsNothing);
    expect(find.text('筛出 1 条 / 共 6 条'), findsOneWidget);

    // 筛选「没下单」：只剩答了没有、忍住了的那条
    await tester.tap(find.byKey(const ValueKey('all-filter-no')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('高开想追'), findsOneWidget);
    expect(find.text('还是追了一笔'), findsNothing);

    // 筛选「还没答」：只剩今天没补答的那条手痒
    await tester.tap(find.byKey(const ValueKey('all-filter-unanswered')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('想追一下，但没动'), findsOneWidget);
    expect(find.text('高开想追'), findsNothing);
    expect(find.byKey(const ValueKey('all-day-2026-12-21')), findsNothing);

    // 回到全部后搜文字 / 标签；搜不到时给清除入口
    await tester.tap(find.byKey(const ValueKey('all-filter-all')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byKey(const ValueKey('all-search')), '抄底');
    await tester.pumpAndSettle();
    expect(find.text('跌成这样，是不是该抄底？'), findsOneWidget);
    expect(find.text('想追一下，但没动'), findsNothing);
    expect(find.byKey(const ValueKey('all-day-2026-12-21')), findsNothing);
    expect(find.text('筛出 1 条 / 共 6 条'), findsOneWidget);

    // 清掉搜索 → 恢复 6 条
    await tester.tap(find.byKey(const ValueKey('all-search-clear')));
    await tester.pumpAndSettle();
    expect(find.text('共 6 条 · 按日期倒序'), findsOneWidget);
    expect(find.byKey(const ValueKey('all-day-2026-12-21')), findsOneWidget);

    // 按标签也能搜
    await tester.enterText(find.byKey(const ValueKey('all-search')), 'FOMO');
    await tester.pumpAndSettle();
    expect(find.text('高开想追'), findsOneWidget);
    expect(find.text('想追一下，但没动'), findsNothing);

    // 搜不到 + 筛选同时生效 → 空状态 + 清除搜索和筛选
    await tester.tap(find.byKey(const ValueKey('all-filter-yes')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('all-empty')), findsOneWidget);
    expect(find.text('没有符合条件的记录'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('all-clear-filters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('all-clear-filters')));
    await tester.pumpAndSettle();
    expect(find.text('共 6 条 · 按日期倒序'), findsOneWidget);
    expect(find.text('把软件关了'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('all-search')))
          .controller!
          .text,
      isEmpty,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('全部记录：点手痒记录补答 / 改答「真的下单了吗？」→ 列表徽章统计筛选联动；删除带确认',
      (tester) async {
    final today = DateTime(2026, 12, 22);
    var updateCalls = 0;
    DateTime? updatedDay;
    TodayNote? updatedBefore;
    TodayNote? updatedAfter;
    var deleteCalls = 0;
    DateTime? deletedDay;
    TodayNote? deletedNote;

    await _pumpAllRecords(
      tester,
      today: today,
      days: [
        DayNotes(
          date: today,
          notes: const [
            TodayNote(
              time: '09:47',
              kind: NoteKind.urge,
              text: '想追一下，但没动',
              tags: ['追高'],
            ),
            TodayNote(time: '10:52', kind: NoteKind.hold, text: '把软件关了'),
            TodayNote(
              time: '13:31',
              kind: NoteKind.thought,
              text: '跌成这样，是不是该抄底？',
            ),
          ],
        ),
        DayNotes(
          date: DateTime(2026, 12, 21),
          notes: const [
            TodayNote(
              time: '09:36',
              kind: NoteKind.urge,
              text: '高开想追',
              acted: false,
            ),
            TodayNote(
              time: '10:48',
              kind: NoteKind.urge,
              text: '还是追了一笔',
              acted: true,
            ),
          ],
        ),
      ],
      onUpdate: (day, before, after) async {
        updateCalls++;
        updatedDay = day;
        updatedBefore = before;
        updatedAfter = after;
      },
      onDelete: (day, note) async {
        deleteCalls++;
        deletedDay = day;
        deletedNote = note;
      },
    );
    expect(find.text('动手 1 / 3 次 · 33%'), findsOneWidget);

    // 点今天没答的那条手痒 → 详情里出现「真的下单了吗？」→ 选「下单了」保存
    await tester.tap(find.byKey(const ValueKey('all-note-2026-12-22-0')));
    await tester.pumpAndSettle();
    expect(find.text('这一笔'), findsOneWidget);
    expect(find.text('真的下单了吗？'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('detail-acted-yes')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('detail-save')));
    await tester.pumpAndSettle();
    expect(find.text('这一笔'), findsNothing);

    // 回调带的是这一天、这一条，前后只差回答
    expect(updateCalls, 1);
    expect(dateKey(updatedDay!), '2026-12-22');
    expect(updatedBefore!.acted, isNull);
    expect(updatedAfter!.acted, isTrue);
    expect(updatedAfter!.text, '想追一下，但没动');
    expect(find.text('已更新这一笔'), findsOneWidget);
    await _drainSnackBar(tester);

    // 列表徽章 → 做了；回答行 → 下单了；统计同步
    final todayRow = find.byKey(const ValueKey('all-note-2026-12-22-0'));
    expect(
      find.descendant(of: todayRow, matching: find.text('做了')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: todayRow, matching: find.text('真的下单了吗？ · 下单了')),
      findsOneWidget,
    );
    expect(find.text('真的下单了吗？ · 还没答，点开补答'), findsNothing);
    expect(find.text('动手 2 / 3 次 · 67%'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('all-stat-yes')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('all-stat-unanswered')),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );

    // 筛选「下单了」里现在有它了；再点开删除 → 确认框 → 确认
    await tester.tap(find.byKey(const ValueKey('all-filter-yes')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('想追一下，但没动'), findsOneWidget);
    expect(find.text('还是追了一笔'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('all-note-2026-12-22-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('detail-delete')));
    await tester.pumpAndSettle();
    expect(find.text('删除这一笔？'), findsOneWidget);
    expect(find.textContaining('一起删掉'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('detail-delete-cancel')));
    await tester.pumpAndSettle();
    expect(deleteCalls, 0);
    await tester.tap(find.byKey(const ValueKey('detail-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('detail-delete-confirm')));
    await tester.pumpAndSettle();

    // 删除回调带上这一天和已答「下单了」的这一条；列表 / 统计 / 筛选结果同步
    expect(deleteCalls, 1);
    expect(dateKey(deletedDay!), '2026-12-22');
    expect(deletedNote!.acted, isTrue);
    expect(deletedNote!.text, '想追一下，但没动');
    expect(find.text('删掉了这一笔'), findsOneWidget);
    await _drainSnackBar(tester);
    expect(find.text('想追一下，但没动'), findsNothing);
    expect(find.text('还是追了一笔'), findsOneWidget);
    expect(find.byKey(const ValueKey('all-day-2026-12-22')), findsNothing);
    expect(find.text('筛出 1 条 / 共 4 条'), findsOneWidget);
    expect(find.text('动手 1 / 2 次 · 50%'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('all-stat-unanswered')),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );

    // 回到全部：今天还剩 2 条（忍住 + 念头），总数 4
    await tester.tap(find.byKey(const ValueKey('all-filter-all')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('共 4 条 · 按日期倒序'), findsOneWidget);
    expect(find.byKey(const ValueKey('all-day-2026-12-22')), findsOneWidget);
    expect(find.text('把软件关了'), findsOneWidget);
    expect(find.text('跌成这样，是不是该抄底？'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('全部记录：小屏 360×780 与键盘弹起不溢出；空记录有空状态', (tester) async {
    await _pumpAllRecords(
      tester,
      today: DateTime(2026, 12, 22),
      size: const Size(360, 780),
      days: [
        DayNotes(
          date: DateTime(2026, 12, 22),
          notes: const [
            TodayNote(time: '09:47', kind: NoteKind.urge, text: '想追一下'),
            TodayNote(time: '10:52', kind: NoteKind.hold, text: '把软件关了'),
            TodayNote(time: '13:31', kind: NoteKind.thought, text: '是不是该抄底？'),
          ],
        ),
        DayNotes(
          date: DateTime(2026, 12, 21),
          notes: const [
            TodayNote(time: '09:36', kind: NoteKind.urge, text: '高开想追', acted: true),
          ],
          review: const ReviewSummary(
            mood: MoodPattern.restless,
            word: '追',
            quote: '高开追了一笔，追完就后悔。',
            records: 1,
            held: 0,
            discipline: '破',
            didRight: '动手前先记了一笔',
            brokenRule: '急拉不追',
            disciplineChoice: Discipline.broken,
            isFull: true,
            score: 5,
          ),
        ),
      ],
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('all-review-2026-12-21')), findsOneWidget);

    // 搜索框弹起键盘（遮住 320）→ 不溢出，列表仍可滚
    await tester.tap(find.byKey(const ValueKey('all-search')));
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byKey(const ValueKey('all-records-list')),
      const Offset(0, -260),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // 空记录：没有统计卡，只有空状态引导
    tester.view.resetViewInsets();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperTheme(),
        home: AllRecordsPage(
          key: const ValueKey('all-empty-page'),
          days: const [],
          today: DateTime(2026, 12, 22),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('还没有记录'), findsOneWidget);
    expect(find.text('回今日页，手痒了就记一笔'), findsOneWidget);
    expect(find.byKey(const ValueKey('all-summary')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('全部记录：时间线混排复盘条目 —— 完整 / 简版、搜得到、筛选时隐藏、点开看复盘详情',
      (tester) async {
    final today = DateTime(2026, 12, 22);
    await _pumpAllRecords(
      tester,
      today: today,
      days: [
        DayNotes(
          date: today,
          notes: const [
            TodayNote(time: '09:47', kind: NoteKind.urge, text: '想追一下，但没动'),
            TodayNote(time: '10:52', kind: NoteKind.hold, text: '把软件关了'),
          ],
        ),
        DayNotes(
          date: DateTime(2026, 12, 21),
          notes: const [
            TodayNote(
              time: '09:36',
              kind: NoteKind.urge,
              text: '高开想追',
              acted: false,
            ),
            TodayNote(
              time: '10:48',
              kind: NoteKind.urge,
              text: '还是追了一笔',
              acted: true,
            ),
          ],
          review: const ReviewSummary(
            mood: MoodPattern.restless,
            word: '追',
            quote: '高开追了一笔，追完就后悔。',
            records: 2,
            held: 1,
            discipline: '破',
            didRight: '动手前先记了一笔',
            didWrong: '没等回落就追高',
            brokenRule: '急拉不追',
            tomorrow: '急拉的票，先等 10 分钟再决定',
            disciplineChoice: Discipline.broken,
            isFull: true,
            score: 5,
            note: '追的那一下很爽，收盘只剩懊恼。',
          ),
        ),
        DayNotes(
          date: DateTime(2026, 12, 20),
          notes: const [],
          review: const ReviewSummary(
            mood: MoodPattern.still,
            word: '等',
            quote: '没动，也是一种动作。',
            records: 0,
            held: 0,
            discipline: '守',
            disciplineChoice: Discipline.kept,
            isFull: false,
          ),
        ),
      ],
    );

    // 总数 = 盘中 4 条 + 复盘 2 条；今天还没复盘，没有复盘条目
    expect(find.text('共 6 条 · 按日期倒序'), findsOneWidget);
    expect(find.byKey(const ValueKey('all-review-2026-12-22')), findsNothing);
    final reviewYesterday =
        find.byKey(const ValueKey('all-review-2026-12-21'));
    expect(reviewYesterday, findsOneWidget);
    expect(find.byKey(const ValueKey('all-review-2026-12-20')), findsOneWidget);

    // 昨天：复盘条目排在当天盘中记录之后，完整复盘 + 一个词 / 一句话 / 关键结果
    expect(
      tester.getTopLeft(reviewYesterday).dy,
      greaterThan(
        tester
            .getTopLeft(
              find.byKey(const ValueKey('all-note-2026-12-21-1')),
            )
            .dy,
      ),
    );
    expect(
      find.descendant(of: reviewYesterday, matching: find.text('完整复盘')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: reviewYesterday, matching: find.text('追')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: reviewYesterday,
        matching: find.text('高开追了一笔，追完就后悔。'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: reviewYesterday,
        matching: find.textContaining('情绪 · 躁动'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: reviewYesterday,
        matching: find.textContaining('纪律 · 破了'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: reviewYesterday,
        matching: find.textContaining('2 笔 · 忍住了 1 次'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: reviewYesterday,
        matching: find.textContaining('自评 5/10'),
      ),
      findsOneWidget,
    );

    // 前天只有复盘、没有盘中记录：这一天也在，显示简版复盘
    final dayBefore = find.byKey(const ValueKey('all-day-2026-12-20'));
    expect(dayBefore, findsOneWidget);
    expect(
      find.descendant(of: dayBefore, matching: find.text('简版复盘')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dayBefore, matching: find.text('等')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dayBefore, matching: find.text('1 条')),
      findsOneWidget,
    );

    // 搜复盘里的字（破了哪一条）→ 只留昨天的复盘条目
    await tester.enterText(find.byKey(const ValueKey('all-search')), '急拉不追');
    await tester.pumpAndSettle();
    expect(reviewYesterday, findsOneWidget);
    expect(find.text('高开想追'), findsNothing);
    expect(find.byKey(const ValueKey('all-review-2026-12-20')), findsNothing);
    expect(find.text('筛出 1 条 / 共 6 条'), findsOneWidget);

    // 清空搜索 → 回到 6 条
    await tester.tap(find.byKey(const ValueKey('all-search-clear')));
    await tester.pumpAndSettle();
    expect(find.text('共 6 条 · 按日期倒序'), findsOneWidget);

    // 筛选「下单了」时复盘条目不显示（筛选只看手痒记录）
    await tester.tap(find.byKey(const ValueKey('all-filter-yes')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(reviewYesterday, findsNothing);
    expect(find.byKey(const ValueKey('all-review-2026-12-20')), findsNothing);
    expect(find.text('筛出 1 条 / 共 6 条'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('all-filter-all')));
    await tester.pump(const Duration(milliseconds: 200));

    // 点昨天的复盘 → 「那天的复盘」只读详情（完整）
    await tester.ensureVisible(reviewYesterday);
    await tester.pumpAndSettle();
    await tester.tap(reviewYesterday);
    await tester.pumpAndSettle();
    final sheet = find.byKey(const ValueKey('review-detail-sheet'));
    expect(sheet, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text('那天的复盘')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('12 月 21 日 · 周一')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('躁动 · 完整复盘')),
      findsOneWidget,
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('review-detail-word'))).data,
      '追',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('review-detail-quote'))).data,
      '高开追了一笔，追完就后悔。',
    );
    expect(
      find.descendant(of: sheet, matching: find.text('动手前先记了一笔')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('没等回落就追高')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: sheet,
        matching: find.text('没守住，破了规矩\n破了这一条：急拉不追'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('急拉的票，先等 10 分钟再决定')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('追的那一下很爽，收盘只剩懊恼。')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('5/10')),
      findsOneWidget,
    );
    expect(find.descendant(of: sheet, matching: find.text('破')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('review-detail-close')));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);

    // 点前天的复盘 → 简版复盘详情
    final simpleReview = find.byKey(const ValueKey('all-review-2026-12-20'));
    await tester.ensureVisible(simpleReview);
    await tester.pumpAndSettle();
    await tester.tap(simpleReview);
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text('平静 · 简版复盘')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('今天按计划走了吗')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('按计划执行')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('没动，也是一种动作。')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('review-detail-close')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('cardNoForDay：以今天编号为基准按日期往前推，不早于 0001，非数字原样返回', () {
    final today = DateTime(2026, 12, 22);
    expect(cardNoForDay(today, today, '0012'), '0012');
    expect(cardNoForDay(DateTime(2026, 12, 21), today, '0012'), '0011');
    expect(cardNoForDay(DateTime(2026, 12, 20), today, '0012'), '0010');
    // 跨月 / 跨年按真实天数倒推
    expect(cardNoForDay(DateTime(2025, 12, 31), DateTime(2026, 1, 2), '0012'), '0010');
    // 倒推超过今天编号时停在 0001，不会出现 0000 / 负数
    expect(cardNoForDay(DateTime(2020, 1, 1), today, '0012'), '0001');
    // 编号不是数字时原样带回
    expect(cardNoForDay(DateTime(2026, 12, 21), today, 'A-1'), 'A-1');
  });

  testWidgets('全部记录 · 卡片墙：只贴已复盘的日子，按日期倒序，带编号与体感，可切回时间线',
      (tester) async {
    final today = DateTime(2026, 12, 22);
    await _pumpAllRecords(
      tester,
      today: today,
      days: [
        DayNotes(
          date: today,
          notes: const [
            TodayNote(time: '09:47', kind: NoteKind.urge, text: '想追一下，但没动'),
          ],
        ),
        DayNotes(
          date: DateTime(2026, 12, 21),
          notes: const [
            TodayNote(
              time: '10:48',
              kind: NoteKind.urge,
              text: '还是追了一笔',
              acted: true,
            ),
          ],
          feel: FeelPattern.dip,
          review: const ReviewSummary(
            mood: MoodPattern.restless,
            word: '追',
            quote: '高开追了一笔，追完就后悔。',
            records: 1,
            held: 0,
            discipline: '破',
            didRight: '动手前先记了一笔',
            brokenRule: '急拉不追',
            disciplineChoice: Discipline.broken,
            isFull: true,
            score: 5,
          ),
        ),
        DayNotes(
          date: DateTime(2026, 12, 20),
          notes: const [],
          feel: FeelPattern.flat,
          review: const ReviewSummary(
            mood: MoodPattern.still,
            word: '等',
            quote: '没动，也是一种动作。',
            records: 0,
            held: 0,
            discipline: '守',
            disciplineChoice: Discipline.kept,
            isFull: false,
          ),
        ),
        DayNotes(
          date: DateTime(2026, 12, 19),
          notes: const [
            TodayNote(time: '10:00', kind: NoteKind.thought, text: '没复盘的一天'),
          ],
        ),
      ],
    );

    // 默认是时间线：搜索、统计卡都在；顶部有「时间线 / 卡片墙」切换
    expect(find.byKey(const ValueKey('all-search')), findsOneWidget);
    expect(find.byKey(const ValueKey('all-view-timeline')), findsOneWidget);
    expect(find.byKey(const ValueKey('all-view-wall')), findsOneWidget);
    expect(find.byKey(const ValueKey('card-wall-grid')), findsNothing);

    // 切到卡片墙：时间线的搜索 / 统计收起，只贴已复盘的两天（今天、12-19 没复盘不上墙）
    await tester.tap(find.byKey(const ValueKey('all-view-wall')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('card-wall-grid')), findsOneWidget);
    expect(find.byKey(const ValueKey('all-search')), findsNothing);
    expect(find.byKey(const ValueKey('all-summary')), findsNothing);
    expect(find.text('共 2 张 · 完整 1 · 简版 1'), findsOneWidget);
    final card21 = find.byKey(const ValueKey('wall-card-2026-12-21'));
    final card20 = find.byKey(const ValueKey('wall-card-2026-12-20'));
    expect(card21, findsOneWidget);
    expect(card20, findsOneWidget);
    expect(find.byKey(const ValueKey('wall-card-2026-12-22')), findsNothing);
    expect(find.byKey(const ValueKey('wall-card-2026-12-19')), findsNothing);

    // 按日期倒序：新的在左、旧的在右（同一行）
    expect(
      tester.getTopLeft(card21).dx,
      lessThan(tester.getTopLeft(card20).dx),
    );
    expect(tester.getTopLeft(card21).dy, tester.getTopLeft(card20).dy);

    // 卡面就是盘后卡：日期、体感、一个词、一句话、编号（今天 0012 → 昨天 0011 / 前天 0010）
    expect(find.descendant(of: card21, matching: find.text('追')), findsOneWidget);
    expect(find.descendant(of: card21, matching: find.text('12.21')), findsOneWidget);
    expect(
      find.descendant(of: card21, matching: find.text('周一 · 小跌')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card21, matching: find.text('No.0011')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card21,
        matching: find.text('高开追了一笔，追完就后悔。'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card21, matching: find.text('躁动 · 完整复盘')),
      findsOneWidget,
    );
    expect(find.descendant(of: card20, matching: find.text('No.0010')), findsOneWidget);
    expect(
      find.descendant(of: card20, matching: find.text('周日 · 横盘')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card20, matching: find.text('等')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card20, matching: find.text('平静 · 简版复盘')),
      findsOneWidget,
    );

    // 切回时间线：搜索、统计、按日分组都回来
    await tester.tap(find.byKey(const ValueKey('all-view-timeline')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('card-wall-grid')), findsNothing);
    expect(find.byKey(const ValueKey('all-search')), findsOneWidget);
    expect(find.byKey(const ValueKey('all-day-2026-12-22')), findsOneWidget);
    expect(find.text('共 5 条 · 按日期倒序'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('卡片墙：点一张卡看大图 —— 看这天的复盘 / 分享 · 存相册 / 返回卡片墙', (tester) async {
    final today = DateTime(2026, 12, 22);
    await _pumpAllRecords(
      tester,
      today: today,
      days: [
        DayNotes(
          date: DateTime(2026, 12, 21),
          notes: const [],
          feel: FeelPattern.dip,
          review: const ReviewSummary(
            mood: MoodPattern.restless,
            word: '追',
            quote: '高开追了一笔，追完就后悔。',
            records: 1,
            held: 0,
            discipline: '破',
            didRight: '动手前先记了一笔',
            didWrong: '没等回落就追高',
            brokenRule: '急拉不追',
            disciplineChoice: Discipline.broken,
            isFull: true,
            score: 5,
            note: '追的那一下很爽，收盘只剩懊恼。',
          ),
        ),
        DayNotes(
          date: DateTime(2026, 12, 20),
          notes: const [],
          review: const ReviewSummary(
            mood: MoodPattern.still,
            word: '等',
            quote: '没动，也是一种动作。',
            records: 0,
            held: 0,
            discipline: '守',
            disciplineChoice: Discipline.kept,
            isFull: false,
          ),
        ),
      ],
    );

    await tester.tap(find.byKey(const ValueKey('all-view-wall')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('wall-card-2026-12-21')));
    await tester.pumpAndSettle();

    // 大图：和封存时同一张卡 + 日期 / 完整·简版 / 编号
    final viewer = find.byKey(const ValueKey('card-viewer-page'));
    expect(viewer, findsOneWidget);
    expect(find.text('12 月 21 日 · 周一'), findsOneWidget);
    expect(find.text('躁动 · 完整复盘 · No.0011'), findsOneWidget);
    expect(find.descendant(of: viewer, matching: find.text('追')), findsOneWidget);
    expect(find.descendant(of: viewer, matching: find.text('No.0011')), findsOneWidget);
    expect(
      find.descendant(of: viewer, matching: find.text('高开追了一笔，追完就后悔。')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('viewer-review')), findsOneWidget);
    expect(find.byKey(const ValueKey('viewer-share')), findsOneWidget);

    // 「看这天的复盘」→ 同一份只读复盘详情弹层
    await tester.tap(find.byKey(const ValueKey('viewer-review')));
    await tester.pumpAndSettle();
    final sheet = find.byKey(const ValueKey('review-detail-sheet'));
    expect(sheet, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text('那天的复盘')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('动手前先记了一笔')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('没守住，破了规矩\n破了这一条：急拉不追')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('review-detail-close')));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(viewer, findsOneWidget);

    // 「分享 · 存相册」→ 分享页（同一张卡：存到相册 / 分享给朋友）
    await tester.tap(find.byKey(const ValueKey('viewer-share')));
    await tester.pumpAndSettle();
    expect(find.text('分享盘后卡'), findsOneWidget);
    expect(find.byKey(const ValueKey('card-share-save')), findsOneWidget);
    expect(find.byKey(const ValueKey('card-share-system')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('card-share-close')));
    await tester.pumpAndSettle();
    expect(find.text('分享盘后卡'), findsNothing);
    expect(viewer, findsOneWidget);

    // 返回 → 回到卡片墙
    await tester.tap(find.byKey(const ValueKey('viewer-back')));
    await tester.pumpAndSettle();
    expect(viewer, findsNothing);
    expect(find.byKey(const ValueKey('card-wall-grid')), findsOneWidget);

    // 简版那张：编号 0010，看复盘是简版
    await tester.tap(find.byKey(const ValueKey('wall-card-2026-12-20')));
    await tester.pumpAndSettle();
    expect(find.text('12 月 20 日 · 周日'), findsOneWidget);
    expect(find.text('平静 · 简版复盘 · No.0010'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('viewer-review')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('review-detail-sheet')),
        matching: find.text('平静 · 简版复盘'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('review-detail-close')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('viewer-back')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('卡片墙：空墙有空状态；封面按路径读回贴上卡；小屏 360×780 不溢出可滚',
      (tester) async {
    // 一条复盘都没有：空墙引导
    await _pumpAllRecords(
      tester,
      today: DateTime(2026, 12, 22),
      size: const Size(360, 780),
      initialView: RecordsView.wall,
      days: [
        DayNotes(
          date: DateTime(2026, 12, 22),
          notes: const [
            TodayNote(time: '09:47', kind: NoteKind.urge, text: '想追一下'),
          ],
        ),
      ],
    );
    expect(find.byKey(const ValueKey('card-wall-empty')), findsOneWidget);
    expect(find.text('还没有盘后卡'), findsOneWidget);
    expect(find.text('在今日页完成复盘并封存，卡片就会一张张贴到这里'), findsOneWidget);
    expect(find.text('共 0 张'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 5 张卡（1 张完整 + 4 张简版），其中 12-21 带封面：按相对路径读回字节贴成拍立得
    final requested = <String>[];
    await _pumpAllRecords(
      tester,
      today: DateTime(2026, 12, 22),
      pageKey: const ValueKey('wall-with-covers'),
      size: const Size(360, 780),
      initialView: RecordsView.wall,
      loadCover: (path) async {
        requested.add(path);
        return _demoCover;
      },
      days: [
        for (var i = 1; i <= 5; i++)
          DayNotes(
            date: DateTime(2026, 12, 22 - i),
            notes: const [],
            feel: FeelPattern.flat,
            review: ReviewSummary(
              mood: i.isEven ? MoodPattern.still : MoodPattern.restless,
              word: '等',
              quote: '守住一天。',
              records: 0,
              held: 0,
              discipline: '守',
              disciplineChoice: Discipline.kept,
              isFull: i == 1,
              coverPath: i == 1 ? 'covers/cover_wall.jpg' : null,
            ),
          ),
      ],
    );

    expect(find.text('共 5 张 · 完整 1 · 简版 4'), findsOneWidget);
    expect(requested, ['covers/cover_wall.jpg']);
    final withCover = find.byKey(const ValueKey('wall-card-2026-12-21'));
    expect(
      find.descendant(of: withCover, matching: find.byType(CoverImageView)),
      findsOneWidget,
    );
    final withoutCover = find.byKey(const ValueKey('wall-card-2026-12-20'));
    expect(
      find.descendant(of: withoutCover, matching: find.byType(CoverImageView)),
      findsNothing,
    );

    // 小屏 360×780：两列不溢出，可滚动看到后面的卡
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byKey(const ValueKey('card-wall-grid')),
      const Offset(0, -320),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wall-card-2026-12-17')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 小屏上点开大图也不溢出（整张卡 314 宽可滚）
    await tester.tap(find.byKey(const ValueKey('wall-card-2026-12-17')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('card-viewer-page')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpAllRecords(
  WidgetTester tester, {
  required DateTime today,
  required List<DayNotes> days,
  Key? pageKey,
  Size size = const Size(390, 1200),
  String todayCardNo = '0012',
  RecordsView initialView = RecordsView.timeline,
  Future<Uint8List?> Function(String path)? loadCover,
  Future<void> Function(DateTime date, TodayNote before, TodayNote after)?
      onUpdate,
  Future<void> Function(DateTime date, TodayNote note)? onDelete,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperTheme(),
      home: AllRecordsPage(
        key: pageKey,
        days: days,
        today: today,
        todayCardNo: todayCardNo,
        initialView: initialView,
        loadCover: loadCover,
        onUpdate: onUpdate,
        onDelete: onDelete,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
