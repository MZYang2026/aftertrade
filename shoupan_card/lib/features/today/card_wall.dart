import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import '../../utils/dates.dart';
import '../../widgets/closing_card.dart';
import '../share/card_share_page.dart';
import 'review_detail_sheet.dart';
import 'today_models.dart';
import '../../l10n/app_locale.dart';

/// 复盘卡片墙：把已封存的每一天贴成一张小盘后卡（两列），按日期倒序。
///
/// 挂在「全部记录」页的「卡片墙」视图里；只有已复盘（`DayNotes.review != null`）
/// 的日子才会上墙。点任意一张 → 打开当天盘后卡大图（[showCardViewerPage]），
/// 可再看这天的复盘，或直接存相册 / 分享。
class CardWallView extends StatefulWidget {
  const CardWallView({
    super.key,
    required this.days,
    required this.today,
    this.todayCardNo = '0012',
    this.loadCover,
  });

  /// 全部天（按日期倒序）；没有复盘的日子不会贴到墙上
  final List<DayNotes> days;
  final DateTime today;

  /// 今天盘后卡的编号（历史卡按日期往前推：0011、0010……）
  final String todayCardNo;

  /// 按封面相对路径读字节（不传则不读，卡片退回大情绪图案）
  final Future<Uint8List?> Function(String path)? loadCover;

  @override
  State<CardWallView> createState() => _CardWallViewState();
}

class _CardWallViewState extends State<CardWallView> {
  /// 已读回的封面字节，按相对路径缓存（切换视图再回来不重复读盘）
  final Map<String, Uint8List?> _covers = {};
  final Set<String> _loading = {};

  List<DayNotes> get _reviewed => [
    for (final day in widget.days)
      if (day.review != null) day,
  ];

  @override
  void initState() {
    super.initState();
    _preloadCovers();
  }

  @override
  void didUpdateWidget(covariant CardWallView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _preloadCovers();
  }

  /// 把墙上各张卡的封面从本机仓库读回来（读不到 / 失败就保持无封面样式）
  void _preloadCovers() {
    final load = widget.loadCover;
    if (load == null) return;
    for (final day in _reviewed) {
      final path = day.review!.coverPath;
      if (path == null ||
          _covers.containsKey(path) ||
          _loading.contains(path)) {
        continue;
      }
      _loading.add(path);
      load(path).then<void>((bytes) {
        _loading.remove(path);
        if (!mounted) return;
        setState(() => _covers[path] = bytes);
      }, onError: (Object _) => _loading.remove(path));
    }
  }

  Future<void> _openViewer(
    DayNotes day,
    ReviewSummary review,
    String cardNo,
    Uint8List? cover,
  ) {
    HapticFeedback.selectionClick();
    return showCardViewerPage(
      context,
      date: day.date,
      review: review,
      cardNo: cardNo,
      feel: day.feel,
      coverBytes: cover,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reviewed = _reviewed;
    final bottom = MediaQuery.paddingOf(context).bottom;

    if (reviewed.isEmpty) {
      return ListView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(22, 0, 22, bottom + 36),
        children: const [_WallEmpty()],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 14.0;
        // 两列：左右各留 22，卡片按 314×558 等比缩放
        final cardWidth = (constraints.maxWidth - 44 - gap) / 2;
        final cardHeight = cardWidth * ClosingCard.aspectRatio;
        // 卡片下方说明行跟随系统字号放大，网格高度按放大后的行高留足（默认 18）
        final captionHeight =
            (MediaQuery.textScalerOf(context).scale(10.5) * 1.3).clamp(
              18.0,
              76.0,
            );
        return GridView.builder(
          key: const ValueKey('card-wall-grid'),
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(22, 6, 22, bottom + 36),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: gap,
            mainAxisSpacing: 20,
            // 卡片 + 8 间距 +（随字号伸缩的）说明行
            mainAxisExtent: cardHeight + 8 + captionHeight,
          ),
          itemCount: reviewed.length,
          itemBuilder: (context, index) {
            final day = reviewed[index];
            final review = day.review!;
            final cardNo = cardNoForDay(
              day.date,
              widget.today,
              widget.todayCardNo,
            );
            final path = review.coverPath;
            final cover = path == null ? null : _covers[path];
            return _WallCard(
              key: ValueKey('wall-card-${dateKey(day.date)}'),
              day: day,
              cardNo: cardNo,
              coverBytes: cover,
              cardWidth: cardWidth,
              onTap: () => _openViewer(day, review, cardNo, cover),
            );
          },
        );
      },
    );
  }
}

/// 卡片墙上一张卡：小盘后卡 + 情绪 / 完整·简版说明
class _WallCard extends StatelessWidget {
  const _WallCard({
    super.key,
    required this.day,
    required this.cardNo,
    required this.coverBytes,
    required this.cardWidth,
    required this.onTap,
  });

  final DayNotes day;
  final String cardNo;
  final Uint8List? coverBytes;
  final double cardWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final review = day.review!;
    final mood = review.mood;
    return Semantics(
      button: true,
      label: l10n('看 {date} 的盘后卡', {'date': monthDayLabel(day.date)}),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(cardWidth / 314 * 22),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x29201610),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: ClosingCard(
                width: cardWidth,
                date: day.date,
                mood: mood,
                feel: day.feel,
                word: review.word,
                quote: review.quote,
                records: review.records,
                held: review.held,
                discipline: review.discipline,
                score: review.score,
                note: review.note,
                coverBytes: coverBytes,
                coverCrop: review.coverCrop,
                cardNo: cardNo,
                shadow: false,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: mood.color,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '${mood.label} · ${review.isFull ? '完整复盘' : '简版复盘'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      height: 1.2,
                      letterSpacing: .3,
                      color: Paper.muted,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 14,
                  color: Paper.ink3,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 还没有任何复盘时卡片墙的空状态
class _WallEmpty extends StatelessWidget {
  const _WallEmpty();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 52),
      child: Column(
        key: const ValueKey('card-wall-empty'),
        children: [
          Text(
            l10n('还没有盘后卡'),
            style: AppText.serif(20, color: Paper.ink2, letterSpacing: 1),
          ),
          const SizedBox(height: 8),
          Text(
            l10n('在今日页完成复盘并封存，卡片就会一张张贴到这里'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              letterSpacing: .3,
              color: Paper.ink3,
            ),
          ),
        ],
      ),
    );
  }
}

/// 打开某一天的盘后卡大图：整张卡 + 「看这天的复盘」「分享 · 存相册」
Future<void> showCardViewerPage(
  BuildContext context, {
  required DateTime date,
  required ReviewSummary review,
  required String cardNo,
  FeelPattern? feel,
  Uint8List? coverBytes,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => CardViewerPage(
        date: date,
        review: review,
        cardNo: cardNo,
        feel: feel,
        coverBytes: coverBytes,
      ),
    ),
  );
}

/// 卡片墙上点开的一天：和封存时同一套版式的整张盘后卡
class CardViewerPage extends StatelessWidget {
  const CardViewerPage({
    super.key,
    required this.date,
    required this.review,
    required this.cardNo,
    this.feel,
    this.coverBytes,
  });

  final DateTime date;
  final ReviewSummary review;
  final String cardNo;
  final FeelPattern? feel;
  final Uint8List? coverBytes;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      key: const ValueKey('card-viewer-page'),
      backgroundColor: Paper.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 22, 6),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: l10n('返回卡片墙'),
                    child: GestureDetector(
                      key: const ValueKey('viewer-back'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.of(context).maybePop();
                      },
                      child: SizedBox(
                        width: 42,
                        height: 42,
                        child: Center(
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFEFE8DA),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 15,
                              color: Paper.ink2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullDateLabel(date),
                          style: AppText.serif(
                            21,
                            letterSpacing: 1.2,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${review.mood.label} · ${review.isFull ? '完整复盘' : '简版复盘'} · No.$cardNo',
                          style: const TextStyle(
                            fontSize: 11,
                            letterSpacing: .5,
                            color: Paper.ink3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ClosingCard(
                      width: 314,
                      date: date,
                      mood: review.mood,
                      feel: feel,
                      word: review.word,
                      quote: review.quote,
                      records: review.records,
                      held: review.held,
                      discipline: review.discipline,
                      score: review.score,
                      note: review.note,
                      coverBytes: coverBytes,
                      coverCrop: review.coverCrop,
                      cardNo: cardNo,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(22, 4, 22, 14 + bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _ViewerButton(
                          buttonKey: const ValueKey('viewer-review'),
                          label: l10n('看这天的复盘'),
                          icon: Icons.article_outlined,
                          filled: false,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            showReviewDetailSheet(
                              context,
                              date: date,
                              review: review,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ViewerButton(
                          buttonKey: const ValueKey('viewer-share'),
                          label: l10n('分享 · 存相册'),
                          icon: Icons.ios_share_rounded,
                          filled: true,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            showCardSharePage(
                              context,
                              date: date,
                              review: review,
                              cardNo: cardNo,
                              feel: feel,
                              coverBytes: coverBytes,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n('复盘内容只读 · 想改复盘回今日页「修改」'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10.5,
                      letterSpacing: .3,
                      color: Paper.ink3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewerButton extends StatelessWidget {
  const _ViewerButton({
    required this.buttonKey,
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  final Key buttonKey;
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Paper.paper : Paper.ink;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        key: buttonKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? Paper.dark : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
            border: filled
                ? null
                : Border.all(color: Paper.outlineStrong, width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
