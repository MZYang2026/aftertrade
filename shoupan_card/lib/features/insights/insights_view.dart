import 'package:flutter/material.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import 'journal_stats.dart';
import '../../l10n/app_locale.dart';

/// 「洞察」页：全部本地计算，无网络、无落库。
/// 情绪 × 星期 / 情绪 × 时段 / 高频词 / 纪律率 / 手痒后动手比例 /
/// 最长连续记录 / 体感 × 行为 / 跨资产对比。数据不足时给出温和提示，不鼓励凑数。
class InsightsView extends StatelessWidget {
  const InsightsView({
    super.key,
    required this.stats,
    required this.today,
    this.controller,
  });

  final JournalStats stats;
  final DateTime today;

  /// 可选滚动控制（走查截图定位到跨资产卡等）；不传按默认顶部起滚
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final hasData = stats.activeDays.isNotEmpty;
    final urge = stats.urgeStats;
    final discipline = stats.disciplineStats;
    final peakHour = stats.urgeByHour.firstOrNull;
    final wildestWeekday = _wildestWeekday(stats.moodByWeekday);

    return ListView(
      key: const ValueKey('insights-view'),
      controller: controller,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(22, 8, 22, bottom + 36),
      children: [
        Text(
          l10n('你记下的东西，会慢慢说出你的习惯。'),
          style: TextStyle(
            fontSize: 12.5,
            height: 1.5,
            letterSpacing: .3,
            color: Paper.ink2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n('全部在这台手机上算 · 不上传 · 样本越少越别当真'),
          style: TextStyle(fontSize: 10.5, color: Paper.ink3),
        ),
        const SizedBox(height: 16),
        if (!hasData)
          _empty()
        else ...[
          _streakCard(),
          const SizedBox(height: 12),
          _urgeCard(urge),
          const SizedBox(height: 12),
          _disciplineCard(discipline),
          const SizedBox(height: 12),
          _assetCard(),
          const SizedBox(height: 12),
          _weekdayCard(wildestWeekday),
          const SizedBox(height: 12),
          _hourCard(peakHour),
          const SizedBox(height: 12),
          _tagsCard(),
          const SizedBox(height: 12),
          _feelCard(),
          const SizedBox(height: 18),
          Text(
            l10n('洞察只是镜子，不是判决 · 记得越多，镜子越清楚'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5,
              letterSpacing: .3,
              color: Paper.ink3,
            ),
          ),
        ],
      ],
    );
  }

  Widget _empty() {
    return Padding(
      padding: const EdgeInsets.only(top: 50),
      child: Column(
        key: const ValueKey('insights-empty'),
        children: [
          Text(
            l10n('还没有足够的数据'),
            style: AppText.serif(19, color: Paper.ink2, letterSpacing: 1),
          ),
          const SizedBox(height: 8),
          Text(
            l10n('先记几天、复盘几次，洞察会自己长出来'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Paper.ink3),
          ),
        ],
      ),
    );
  }

  Widget _streakCard() {
    return _Card(
      key: const ValueKey('insight-streak'),
      title: l10n('连续记录'),
      caption: l10n('按有记录的日子算，今天没记就从昨天起'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '${stats.streak}',
            style: AppText.serif(44, height: 1, color: Paper.ink),
          ),
          const SizedBox(width: 6),
          Text(
            l10n('天'),
            style: TextStyle(fontSize: 14, color: Paper.ink2),
          ),
        ],
      ),
    );
  }

  Widget _urgeCard(
    ({int total, int yes, int no, int unanswered, double actRate}) urge,
  ) {
    return _Card(
      key: const ValueKey('insight-urge'),
      title: l10n('手痒之后，真的下单了吗？'),
      caption: urge.total == 0
          ? l10n('还没有手痒记录')
          : l10n('共 {total} 次手痒 · {act}% 真的动手', {'total': urge.total, 'act': (urge.actRate * 100).round()}),
      child: urge.total == 0
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n('手痒了就记一笔，这里会告诉你答案'),
                style: TextStyle(fontSize: 12, color: Paper.ink3),
              ),
            )
          : Column(
              children: [
                _BarRow(
                  key: const ValueKey('insight-urge-no'),
                  label: l10n('没下单'),
                  count: urge.no,
                  total: urge.total,
                  color: const Color(0xFF7FAE9E),
                ),
                _BarRow(
                  key: const ValueKey('insight-urge-yes'),
                  label: l10n('下单了'),
                  count: urge.yes,
                  total: urge.total,
                  color: const Color(0xFFD6994B),
                ),
                _BarRow(
                  key: const ValueKey('insight-urge-unanswered'),
                  label: l10n('还没答'),
                  count: urge.unanswered,
                  total: urge.total,
                  color: const Color(0xFFDCD3C2),
                ),
              ],
            ),
    );
  }

  Widget _disciplineCard(
    ({int kept, int half, int broken, int total, double keptRate}) d,
  ) {
    return _Card(
      key: const ValueKey('insight-discipline'),
      title: l10n('纪律率'),
      caption: d.total == 0
          ? l10n('复盘时选过「按计划走了吗」后才统计')
          : l10n('{total} 次选择 · {kept}% 守住了', {'total': d.total, 'kept': (d.keptRate * 100).round()}),
      child: d.total == 0
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n('还没有纪律记录'),
                style: TextStyle(fontSize: 12, color: Paper.ink3),
              ),
            )
          : Column(
              children: [
                _BarRow(
                  label: l10n('守住了'),
                  count: d.kept,
                  total: d.total,
                  color: const Color(0xFF4F8766),
                ),
                _BarRow(
                  label: l10n('一半'),
                  count: d.half,
                  total: d.total,
                  color: const Color(0xFFB5A992),
                ),
                _BarRow(
                  label: l10n('破了'),
                  count: d.broken,
                  total: d.total,
                  color: const Color(0xFFC0553F),
                ),
              ],
            ),
    );
  }

  Widget _weekdayCard(
    ({int weekday, int urge, int reviews, double avgIntensity})? wildest,
  ) {
    final rows = stats.moodByWeekday;
    final maxUrge = rows.fold<int>(0, (m, r) => r.urge > m ? r.urge : m);
    final caption = wildest == null || wildest.urge == 0
        ? l10n('记录里还没有手痒发生在交易时段')
        : l10n('周{weekday}手痒最多 · {urge} 次', {'weekday': _weekdayChar(wildest.weekday), 'urge': wildest.urge});
    return _Card(
      key: const ValueKey('insight-weekday'),
      title: l10n('你周几最莽？'),
      caption: caption,
      child: maxUrge == 0
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n('还没有手痒 · 记录几次就有答案'),
                style: TextStyle(fontSize: 12, color: Paper.ink3),
              ),
            )
          : Column(
              children: [
                for (final r in rows)
                  _BarRow(
                    label: l10n('周{weekday}', {'weekday': _weekdayChar(r.weekday)}),
                    count: r.urge,
                    total: maxUrge,
                    color: r.weekday == wildest?.weekday
                        ? MoodPattern.restless.color
                        : Paper.outlineStrong,
                    displayValue: r.urge == 0 ? '' : '${r.urge}',
                  ),
              ],
            ),
    );
  }

  Widget _hourCard(({int hour, int urge})? peak) {
    final rows = stats.urgeByHour.take(3).toList();
    final caption = peak == null
        ? l10n('手痒记录里还没有带时间的')
        : l10n('{hour} 点最常手痒 · {urge} 次', {'hour': peak.hour, 'urge': peak.urge});
    return _Card(
      key: const ValueKey('insight-hour'),
      title: l10n('你最常在几点手痒？'),
      caption: caption,
      child: rows.isEmpty
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n('还没有带时间的手痒记录'),
                style: TextStyle(fontSize: 12, color: Paper.ink3),
              ),
            )
          : Column(
              children: [
                for (final r in rows)
                  _BarRow(
                    label: l10n('{hour} 点', {'hour': r.hour}),
                    count: r.urge,
                    total: rows.first.urge,
                    color: MoodPattern.restless.color,
                  ),
              ],
            ),
    );
  }

  Widget _tagsCard() {
    final tags = stats.topTags(3);
    return _Card(
      key: const ValueKey('insight-tags'),
      title: l10n('最高频的念头'),
      caption: l10n('记录里贴得最多的标签'),
      child: tags.isEmpty
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n('还没贴过标签'),
                style: TextStyle(fontSize: 12, color: Paper.ink3),
              ),
            )
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in tags)
                  Container(
                    key: ValueKey('insight-tag-${t.tag}'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Paper.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Paper.outline),
                    ),
                    child: Text(
                      '${t.tag} · ${t.count}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Paper.sub,
                        height: 1.2,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _feelCard() {
    final rows = stats.feelBehavior;
    return _Card(
      key: const ValueKey('insight-feel'),
      title: l10n('行情难熬的时候'),
      caption: l10n('不同体感下，每天手痒几次、破戒率多少'),
      child: rows.isEmpty
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n('还没选过今日体感'),
                style: TextStyle(fontSize: 12, color: Paper.ink3),
              ),
            )
          : Column(
              children: [
                for (final r in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: r.feel.color,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 34,
                          child: Text(
                            r.feel.label,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Paper.sub,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            l10n('手痒 {avg} 次/天', {'avg': (r.urge / r.days).toStringAsFixed(1)}),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Paper.ink2,
                            ),
                          ),
                        ),
                        Text(
                          r.urge == 0
                              ? l10n('破戒 —')
                              : l10n('破戒 {pct}%', {'pct': (r.broken * 100 / r.urge).round()}),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Paper.ink2,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  /// 跨资产洞察：按决策日志里的资产类别分组，对比手痒率 / 动手率 / 情绪均值。
  /// 记录只有 `ticker` 是自由文字；只有命中某条决策的代码或名称才归到那一类。
  Widget _assetCard() {
    final rows = stats.assetInsights;
    final lead = _assetLead(rows);
    return _Card(
      key: const ValueKey('insight-asset'),
      title: l10n('换个资产看自己'),
      caption: rows.isEmpty
          ? l10n('在决策日志里记几笔、给关联记录填上同一个标的，这里会按资产类别对比')
          : l10n('按决策日志的资产类别分组 · 记录里的标的命中决策代码或名称才归类'),
      child: rows.isEmpty
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n('还没法按资产对比：先在决策日志记一条带资产类别的决策，再在记录里填上同一个标的'),
                key: ValueKey('insight-asset-empty'),
                style: TextStyle(fontSize: 12, height: 1.5, color: Paper.ink3),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (lead != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      lead,
                      key: const ValueKey('insight-asset-lead'),
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: Paper.ink2,
                      ),
                    ),
                  ),
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 9),
                      child: Divider(height: 1, color: Paper.line),
                    ),
                  _AssetRow(
                    key: ValueKey('insight-asset-${rows[i].assetClass.name}'),
                    row: rows[i],
                  ),
                ],
              ],
            ),
    );
  }

  /// 跨资产卡顶部的一句结论：最手痒的类别 + 情绪最稳的类别（数据不够就少说）。
  /// 「最手痒」要求关联记录至少 3 条，样本太少的类别不参与结论，免得 1/1 就称王。
  static String? _assetLead(List<AssetInsight> rows) {
    AssetInsight? mostUrge;
    for (final r in rows) {
      if (r.urges == 0 || r.linkedNotes < 3) continue;
      if (mostUrge == null ||
          r.urgeRate > mostUrge.urgeRate ||
          (r.urgeRate == mostUrge.urgeRate && r.urges > mostUrge.urges)) {
        mostUrge = r;
      }
    }
    AssetInsight? calmest;
    for (final r in rows) {
      if (r.moodCount == 0) continue;
      if (calmest == null ||
          r.avgMood < calmest.avgMood ||
          (r.avgMood == calmest.avgMood && r.moodCount > calmest.moodCount)) {
        calmest = r;
      }
    }
    final parts = <String>[
      if (mostUrge != null)
        l10n('{asset} 最手痒：{linked} 条关联记录里 {urges} 条是手痒（{rate}%）', {
          'asset': mostUrge.assetClass.label,
          'linked': mostUrge.linkedNotes,
          'urges': mostUrge.urges,
          'rate': (mostUrge.urgeRate * 100).round(),
        }),
      if (calmest != null)
        l10n('{asset} 情绪最稳（均值 {avg} / 5）', {'asset': calmest.assetClass.label, 'avg': calmest.avgMood.toStringAsFixed(1)}),
    ];
    return parts.isEmpty ? null : parts.join('\n');
  }

  static String _weekdayChar(int weekday) => [
    l10n('一'),
    l10n('二'),
    l10n('三'),
    l10n('四'),
    l10n('五'),
    l10n('六'),
    l10n('日'),
  ][weekday - 1];

  static ({int weekday, int urge, int reviews, double avgIntensity})?
  _wildestWeekday(
    List<({int weekday, int urge, int reviews, double avgIntensity})> rows,
  ) {
    ({int weekday, int urge, int reviews, double avgIntensity})? best;
    for (final r in rows) {
      if (best == null || r.urge > best.urge) best = r;
    }
    return best;
  }
}

/// 跨资产卡里的一类：色标 + 类别名 + 决策数 + 手痒率条 + 关联 / 手痒 / 动手 / 情绪
class _AssetRow extends StatelessWidget {
  const _AssetRow({super.key, required this.row});

  final AssetInsight row;

  @override
  Widget build(BuildContext context) {
    final color = row.assetClass.color;
    final actText = row.answered == 0 ? '—' : '${(row.actRate * 100).round()}%';
    final moodText = row.moodCount == 0
        ? '—'
        : '${row.avgMood.toStringAsFixed(1)} / 5';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                row.assetClass.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .3,
                  color: Paper.ink,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              row.decisions == 0
                  ? l10n('未登记决策')
                  : l10n('决策 {decisions} 笔 · 持有 {open} · 了结 {closed}', {'decisions': row.decisions, 'open': row.open, 'closed': row.closed}),
              style: const TextStyle(fontSize: 10.5, color: Paper.ink3),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (row.hasLinkedNotes) ...[
          _BarRow(
            label: l10n('手痒率'),
            count: row.urges,
            total: row.linkedNotes,
            color: color,
            displayValue: '${(row.urgeRate * 100).round()}%',
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 12,
            runSpacing: 2,
            children: [
              Text(
                l10n('关联 {n} 条', {'n': row.linkedNotes}),
                style: const TextStyle(fontSize: 11, color: Paper.ink2),
              ),
              Text(
                l10n('手痒 {n} 次', {'n': row.urges}),
                style: const TextStyle(fontSize: 11, color: Paper.ink2),
              ),
              Text(
                l10n('动手 {text}', {'text': actText}),
                style: const TextStyle(fontSize: 11, color: Paper.ink2),
              ),
              Text(
                l10n('情绪均值 {text}', {'text': moodText}),
                style: const TextStyle(fontSize: 11, color: Paper.ink2),
              ),
            ],
          ),
        ] else
          Padding(
            padding: EdgeInsets.only(top: 2),
            child: Text(
              l10n('还没有关联到这类标的的记录 · 记录里填上同一个代码或名称就会归到这里'),
              style: TextStyle(fontSize: 11, height: 1.45, color: Paper.ink3),
            ),
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    super.key,
    required this.title,
    required this.caption,
    required this.child,
  });

  final String title;
  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Paper.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              letterSpacing: .5,
              color: Paper.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            caption,
            style: const TextStyle(
              fontSize: 11,
              height: 1.4,
              color: Paper.ink3,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    super.key,
    required this.label,
    required this.count,
    required this.total,
    required this.color,
    this.displayValue,
  });

  final String label;
  final int count;
  final int total;
  final Color color;
  final String? displayValue;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : (count / total).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 46,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: Paper.ink2),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: SizedBox(
                height: 8,
                child: Stack(
                  children: [
                    Container(color: const Color(0xFFEDE6D8)),
                    FractionallySizedBox(
                      widthFactor: ratio,
                      child: Container(color: color),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 30,
            child: Text(
              displayValue ?? '$count',
              textAlign: TextAlign.right,
              style: AppText.mono(11, color: Paper.ink2),
            ),
          ),
        ],
      ),
    );
  }
}
