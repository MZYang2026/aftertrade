import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/tokens.dart';
import '../../utils/dates.dart';
import '../../widgets/closing_card.dart';
import 'today_controller.dart';
import 'today_models.dart';
import 'today_widgets.dart';
import '../../l10n/app_locale.dart';

/// 今日页（三态）
///
/// - 盘中 [TodayPhase.intraday]：体感条 + 「手痒了？」大按钮 + 今日记录流
/// - 收盘后 [TodayPhase.afterClose]：复盘 CTA + 今日记录流
/// - 已复盘 [TodayPhase.reviewed]：今日盘后卡 + 修改 / 分享
class TodayPage extends StatelessWidget {
  const TodayPage({
    super.key,
    required this.controller,
    this.onQuickRecord,
    this.onAddNote,
    this.onSeeAll,
    this.onShareCard,
    this.onTabTap,
    this.onLongPressDate,
    this.onStartReview,
    this.onEditReview,
    this.onTapNote,
    this.onOpenDecisions,
  });

  final TodayController controller;

  /// 右下角 ＋
  final VoidCallback? onQuickRecord;

  /// 「手痒了？」→ urge；「忍住了」→ hold；「随手记一句」→ null
  final ValueChanged<NoteKind?>? onAddNote;

  /// 时间线右上「全部 ›」
  final VoidCallback? onSeeAll;

  /// 盘后卡「分享」
  final VoidCallback? onShareCard;

  /// 底部 Tab（1 = 沉淀，2 = 我）
  final ValueChanged<int>? onTabTap;

  /// 长按顶部日期（演示用：切换三态）
  final VoidCallback? onLongPressDate;

  /// 收盘后「把今天想明白」→ 打开复盘向导
  final VoidCallback? onStartReview;

  /// 已复盘「修改」→ 带已有答案重新打开复盘向导
  final VoidCallback? onEditReview;

  /// 点时间线里的一条记录（下标）→ 打开「这一笔」详情
  final ValueChanged<int>? onTapNote;

  /// 「轻持仓一览」→ 打开决策日志页（不注入则不显示入口）
  final VoidCallback? onOpenDecisions;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Paper.paper,
          extendBody: true,
          body: Stack(
            children: [
              Positioned.fill(
                child: SafeArea(
                  bottom: false,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 340),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    layoutBuilder: (currentChild, previousChildren) => Stack(
                      fit: StackFit.expand,
                      children: [...previousChildren, ?currentChild],
                    ),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, .018),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey(controller.phase),
                      child: _buildBody(context, bottomInset),
                    ),
                  ),
                ),
              ),
              // 已复盘态（封存后）不再显示悬浮记录键，让盘后卡成为唯一主角
              if (controller.phase != TodayPhase.reviewed)
                Positioned(
                  right: 20,
                  bottom: bottomInset + 66,
                  child: TodayFab(
                    onTap: onQuickRecord ?? () {},
                  ),
                ),
            ],
          ),
          bottomNavigationBar: TodayTabBar(
            index: 0,
            onTap: (index) {
              if (index != 0) onTabTap?.call(index);
            },
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, double bottomInset) {
    final phase = controller.phase;
    final List<Widget> children;

    switch (phase) {
      case TodayPhase.intraday:
        children = _intradayChildren();
      case TodayPhase.afterClose:
        children = _afterCloseChildren();
      case TodayPhase.reviewed:
        children = _reviewedChildren(context);
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(22, 6, 22, bottomInset + 102),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DayHeader(
            date: controller.date,
            streakDays: controller.streakDays,
            onLongPressDate: onLongPressDate,
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _hero(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(
        text,
        style: AppText.serif(33, height: 1.22, letterSpacing: .5),
      ),
    );
  }

  Widget _sub(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12.5, color: Paper.muted),
      ),
    );
  }

  Widget _feelBar() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: FeelBar(
        selected: controller.feel,
        onChanged: controller.toggleFeel,
      ),
    );
  }

  Widget _timeline() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: TimelineSection(
        notes: controller.notes,
        onSeeAll: onSeeAll,
        onTapNote: onTapNote,
      ),
    );
  }

  // ---------------------------------------------------------------- 盘中

  List<Widget> _intradayChildren() {
    final count = controller.notes.length;
    return [
      _hero(l10n('今天，\n忍住了吗？')),
      _sub(l10n('盘中记了 {count} 条 · 收盘后再花 5 分钟复盘', {'count': count})),
      _feelBar(),
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: DarkActionCard(
          title: l10n('手痒了？'),
          subtitle: l10n('先记下来，再决定'),
          trailing: const ActionRing(child: RingDot()),
          onTap: () {
            HapticFeedback.mediumImpact();
            (onAddNote ?? (_) {})(NoteKind.urge);
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            Expanded(
              child: GhostButton(
                label: l10n('忍住了'),
                dotColor: Paper.green,
                onTap: () {
                  HapticFeedback.selectionClick();
                  (onAddNote ?? (_) {})(NoteKind.hold);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GhostButton(
                label: l10n('随手记一句'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  (onAddNote ?? (_) {})(null);
                },
              ),
            ),
          ],
        ),
      ),
      if (onOpenDecisions != null) _decisionPeek(),
      _timeline(),
    ];
  }

  /// 轻持仓一览：只显示入口，不显示盈亏（PRD §5.5）。
  Widget _decisionPeek() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: GestureDetector(
        key: const ValueKey('today-decision-peek'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onOpenDecisions?.call();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: Paper.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Paper.outline),
          ),
          child: Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 18,
                color: Paper.ink2,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n('轻持仓 · 决策日志'),
                      style: TextStyle(fontSize: 13, color: Paper.ink),
                    ),
                    SizedBox(height: 2),
                    Text(
                      l10n('为什么买，打算怎么卖'),
                      style: TextStyle(fontSize: 10.5, color: Paper.ink3),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: Paper.ink3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- 收盘后

  List<Widget> _afterCloseChildren() {
    final count = controller.notes.length;
    return [
      _hero(l10n('收盘了。\n今天也辛苦了。')),
      _sub(l10n('盘中记了 {count} 条 · 5 分钟复盘，不写也行', {'count': count})),
      _feelBar(),
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: DarkActionCard(
          eyebrow: l10n('复盘 · 5 分钟'),
          title: l10n('把今天想明白'),
          titleSize: 28,
          subtitle: l10n('4 个问题 · 答不上来就跳过'),
          trailing: const ActionRing(child: RingArrow()),
          onTap: () {
            HapticFeedback.mediumImpact();
            (onStartReview ?? () {})();
          },
        ),
      ),
      if (onOpenDecisions != null) _decisionPeek(),
      _timeline(),
    ];
  }

  // ---------------------------------------------------------------- 已复盘

  List<Widget> _reviewedChildren(BuildContext context) {
    final review = controller.review;
    return [
      _hero(l10n('今天，\n封存了。')),
      _sub(
        l10n('{date} 的盘后卡已生成 · {kind} · {hint}', {'date': shortDate(controller.date), 'kind': review.isFull ? l10n('完整复盘') : l10n('简版复盘 · 也算数'), 'hint': l10n('想改随时改')}),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Center(
          child: ClosingCard(
            width: 240,
            date: controller.date,
            mood: review.mood,
            feel: controller.feel,
            word: review.word,
            quote: review.quote,
            records: review.records,
            held: review.held,
            discipline: review.discipline,
            score: review.score,
            note: review.note,
            coverBytes: controller.coverBytes,
            coverCrop: review.coverCrop,
            cardNo: controller.cardNo,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Row(
          children: [
            Expanded(
              child: PillButton(
                label: l10n('修改'),
                filled: false,
                onTap: () {
                  HapticFeedback.selectionClick();
                  (onEditReview ?? () {})();
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PillButton(
                label: l10n('分享'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  onShareCard?.call();
                },
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: EdgeInsets.only(top: 10),
        child: Text(
          l10n('分享卡底部默认带一行小字，可在设置里关'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: Paper.ink3),
        ),
      ),
    ];
  }
}
