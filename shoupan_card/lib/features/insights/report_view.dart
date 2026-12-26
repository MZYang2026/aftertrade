import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';

import '../../utils/dates.dart';
import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import '../share/card_share_actions.dart';
import '../share/share_action_button.dart';
import 'journal_stats.dart';
import '../../l10n/app_locale.dart';

/// 「周报 / 月报」页：本地生成的一期回顾卡。
/// 可切周 / 月、翻上一期（也能翻到下一期不超过今天），展示记录天数、守住 / 破戒、
/// 完整复盘、体感分布、情绪均值；整张卡（含纸色留白）用 RepaintBoundary 包住，
/// 底部的「存到相册 / 分享给朋友」导出 3 倍 PNG。
class ReportView extends StatefulWidget {
  const ReportView({
    super.key,
    required this.stats,
    required this.today,
    this.actions = const CardShareActions(),
  });

  final JournalStats stats;
  final DateTime today;

  /// 出图 / 存相册 / 系统分享（测试与走查可注入假实现）
  final CardShareActions actions;

  @override
  State<ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<ReportView> {
  final GlobalKey _boundaryKey = GlobalKey();
  final GlobalKey _shareButtonKey = GlobalKey();

  ReportPeriod _period = ReportPeriod.month;
  late DateTime _anchor = DateTime(
    widget.today.year,
    widget.today.month,
    widget.today.day,
  );

  bool _busy = false;
  String? _status;
  bool _statusIsError = false;

  void _pickPeriod(ReportPeriod period) {
    if (_period == period) return;
    HapticFeedback.selectionClick();
    setState(() {
      _period = period;
      _anchor = DateTime(
        widget.today.year,
        widget.today.month,
        widget.today.day,
      );
    });
  }

  bool get _isCurrent {
    final report = widget.stats.reportFor(_anchor, _period);
    return !report.end.isBefore(_todayStart());
  }

  DateTime _todayStart() =>
      DateTime(widget.today.year, widget.today.month, widget.today.day);

  void _shift(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      _anchor = _period == ReportPeriod.month
          ? DateTime(_anchor.year, _anchor.month + delta, 1)
          : _anchor.add(Duration(days: 7 * delta));
    });
  }

  // ------------------------------------------------------------ 出图分享

  /// 导出文件名：月报 `shoupan-report-month-202612`，周报按周一日期
  /// `shoupan-report-week-20261221`
  String _fileName(PeriodReport report) {
    final d = report.start;
    String two(int v) => v.toString().padLeft(2, '0');
    if (report.period == ReportPeriod.month) {
      return 'shoupan-report-month-${d.year}${two(d.month)}';
    }
    return 'shoupan-report-week-${d.year}${two(d.month)}${two(d.day)}';
  }

  Rect? _shareOrigin() {
    final box = _shareButtonKey.currentContext?.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      return box.localToGlobal(Offset.zero) & box.size;
    }
    return null;
  }

  Future<void> _saveToAlbum() async {
    if (_busy) return;
    HapticFeedback.selectionClick();
    final name = _fileName(widget.stats.reportFor(_anchor, _period));
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final png = await widget.actions.capture(_boundaryKey);
      await widget.actions.saveToGallery(png, name: name);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() {
        _busy = false;
        _statusIsError = false;
        _status = l10n('已存到相册');
      });
    } on GalException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusIsError = true;
        _status = galSaveErrorMessage(e.type);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusIsError = true;
        _status = l10n('没存进去，再试一次看看');
      });
    }
  }

  Future<void> _share() async {
    if (_busy) return;
    HapticFeedback.selectionClick();
    final origin = _shareOrigin();
    final name = _fileName(widget.stats.reportFor(_anchor, _period));
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final png = await widget.actions.capture(_boundaryKey);
      await widget.actions.share(png, name: name, origin: origin);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusIsError = false;
        _status = l10n('已打开系统分享');
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusIsError = true;
        _status = l10n('没打开分享，再试一次看看');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final report = widget.stats.reportFor(_anchor, _period);

    return ListView(
      key: const ValueKey('report-view'),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.only(bottom: bottom + 36),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
          child: Column(
            children: [
              _buildPeriodSwitch(),
              const SizedBox(height: 10),
              _buildNav(report),
            ],
          ),
        ),
        const SizedBox(height: 4),
        // 导出边界 = 纸色留白 + 整张回顾卡（屏幕看到的就是导出的图）
        KeyedSubtree(
          key: const ValueKey('report-card-boundary'),
          child: RepaintBoundary(
            key: _boundaryKey,
            child: Container(
              color: Paper.paper,
              padding: const EdgeInsets.all(22),
              child: _ReportCard(report: report),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 4),
              SizedBox(
                height: 20,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: Text(
                      _status ?? l10n('导出的就是上面这张卡 · 3 倍 PNG'),
                      key: ValueKey(_status ?? 'report-share-hint'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.2,
                        color: _status == null
                            ? Paper.ink3
                            : _statusIsError
                            ? const Color(0xFFC0553F)
                            : Paper.ink2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ShareActionButton(
                      buttonKey: const ValueKey('report-share-save'),
                      label: l10n('存到相册'),
                      icon: Icons.download_rounded,
                      filled: false,
                      busy: _busy,
                      onTap: _busy ? null : _saveToAlbum,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ShareActionButton(
                      buttonKey: const ValueKey('report-share-system'),
                      anchorKey: _shareButtonKey,
                      label: l10n('分享给朋友'),
                      icon: Icons.ios_share_rounded,
                      filled: true,
                      busy: _busy,
                      onTap: _busy ? null : _share,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n('全部在本机生成 · 记录越全，回顾越准'),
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
    );
  }

  Widget _buildPeriodSwitch() {
    return Container(
      height: 38,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFEBE3D4),
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          for (final period in ReportPeriod.values)
            Expanded(
              child: _Segment(
                key: ValueKey('report-period-${period.name}'),
                label: period == ReportPeriod.week
                    ? l10n('周报')
                    : l10n('月报'),
                selected: _period == period,
                onTap: () => _pickPeriod(period),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNav(PeriodReport report) {
    final label = _period == ReportPeriod.month
        ? yearMonthLabel(report.start)
        : l10n('{start} — {end}', {'start': monthDayLabel(report.start), 'end': monthDayLabel(report.end)});
    return Row(
      children: [
        Semantics(
          button: true,
          label: l10n('上一期'),
          child: GestureDetector(
            key: const ValueKey('report-prev'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _shift(-1),
            child: const SizedBox(
              width: 36,
              height: 36,
              child: Center(
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 22,
                  color: Paper.ink2,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Text(
            label,
            key: const ValueKey('report-period-label'),
            textAlign: TextAlign.center,
            style: AppText.serif(18, letterSpacing: 1),
          ),
        ),
        Semantics(
          button: true,
          label: l10n('下一期'),
          child: GestureDetector(
            key: const ValueKey('report-next'),
            behavior: HitTestBehavior.opaque,
            onTap: _isCurrent ? null : () => _shift(1),
            child: SizedBox(
              width: 36,
              height: 36,
              child: Center(
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: _isCurrent ? Paper.ink3 : Paper.ink2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 一期回顾卡：纸感底 + 宋体大数字，最像「能晒」的是「活下来」这组指标。
class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});

  final PeriodReport report;

  @override
  Widget build(BuildContext context) {
    final unit = report.period == ReportPeriod.week
        ? l10n('周')
        : l10n('月');
    return Container(
      key: const ValueKey('report-card'),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: Paper.cardFace,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Paper.outline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A241F1A),
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n('这一{unit}，活下来了', {'unit': unit}), style: AppText.serif(21, letterSpacing: 1.5)),
          const SizedBox(height: 3),
          Text(
            _rangeLabel(report),
            style: const TextStyle(fontSize: 11, color: Paper.ink3),
          ),
          const SizedBox(height: 18),
          // 主指标：记录天数
          _HeroStat(
            key: const ValueKey('report-record-days'),
            value: '${report.recordDays}',
            unit: l10n('天'),
            label: l10n('有记录的日子'),
          ),
          const SizedBox(height: 16),
          // 四个副指标
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  key: const ValueKey('report-held'),
                  value: '${report.held}',
                  label: l10n('忍住了'),
                  color: Paper.green,
                ),
              ),
              Expanded(
                child: _MiniStat(
                  key: const ValueKey('report-broken'),
                  value: '${report.broken}',
                  label: l10n('破戒了'),
                  color: const Color(0xFFC0553F),
                ),
              ),
              Expanded(
                child: _MiniStat(
                  key: const ValueKey('report-full'),
                  value: '${report.fullReviews}',
                  label: l10n('完整复盘'),
                  color: Paper.amber,
                ),
              ),
              Expanded(
                child: _MiniStat(
                  key: const ValueKey('report-kept'),
                  value: '${report.keptDays}',
                  label: l10n('守住了'),
                  color: Paper.ink2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(height: 1, color: Paper.line),
          const SizedBox(height: 14),
          _buildFeel(report),
          const SizedBox(height: 14),
          _buildFooter(report),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                l10n('盘后 · 交易情绪日记'),
                style: TextStyle(
                  fontSize: 9.5,
                  letterSpacing: 1.2,
                  color: Paper.ink3,
                ),
              ),
              const Spacer(),
              Text(
                l10n('不含盈亏 · 不构成建议'),
                style: TextStyle(
                  fontSize: 9.5,
                  letterSpacing: .4,
                  color: Paper.ink3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeel(PeriodReport report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n('这段日子的体感'),
          style: TextStyle(
            fontSize: 11.5,
            letterSpacing: .5,
            color: Paper.ink2,
          ),
        ),
        const SizedBox(height: 9),
        if (report.feelTotal == 0)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Text(
              l10n('还没选过体感'),
              style: TextStyle(fontSize: 11.5, color: Paper.ink3),
            ),
          )
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  for (final feel in FeelPattern.values)
                    if (report.feelCounts[feel] != null &&
                        report.feelCounts[feel]! > 0)
                      Expanded(
                        flex: report.feelCounts[feel]!,
                        child: Container(color: feel.color),
                      ),
                ],
              ),
            ),
          ),
        if (report.feelTotal > 0) ...[
          const SizedBox(height: 7),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              for (final feel in FeelPattern.values)
                if (report.feelCounts[feel] != null &&
                    report.feelCounts[feel]! > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: feel.color,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${feel.label} ${report.feelCounts[feel]}',
                        style: const TextStyle(fontSize: 10, color: Paper.ink3),
                      ),
                    ],
                  ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildFooter(PeriodReport report) {
    final moodText = report.avgIntensity == 0
        ? l10n('情绪均值 —')
        : l10n('情绪均值 {avg} / 5', {'avg': report.avgIntensity.toStringAsFixed(1)});
    final actText = report.urge == 0
        ? l10n('手痒后动手比例 —')
        : l10n('手痒后动手 {pct}%', {'pct': (report.actRate * 100).round()});
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          moodText,
          key: const ValueKey('report-avg-mood'),
          style: const TextStyle(fontSize: 11, color: Paper.sub),
        ),
        Text(
          actText,
          key: const ValueKey('report-act-rate'),
          style: const TextStyle(fontSize: 11, color: Paper.sub),
        ),
      ],
    );
  }

  static String _rangeLabel(PeriodReport report) {
    if (report.period == ReportPeriod.month) {
      return l10n('{start} — {day} 日', {'start': monthDayLabel(report.start), 'day': report.end.day});
    }
    return '${report.start.month}.${report.start.day} — ${report.end.month}.${report.end.day}';
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    super.key,
    required this.value,
    required this.unit,
    required this.label,
  });

  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(value, style: AppText.serif(56, height: 1, letterSpacing: -1)),
        const SizedBox(width: 6),
        Text(unit, style: const TextStyle(fontSize: 16, color: Paper.ink2)),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Paper.muted),
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    super.key,
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppText.serif(26, color: color, height: 1.05)),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(fontSize: 10.5, color: Paper.muted)),
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Paper.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.2,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: selected ? Paper.paper : Paper.sub,
            ),
          ),
        ),
      ),
    );
  }
}
