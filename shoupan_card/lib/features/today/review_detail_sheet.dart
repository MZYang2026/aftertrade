import 'package:flutter/material.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import '../../utils/dates.dart';
import 'record_sheet_widgets.dart';
import 'today_models.dart';
import '../../l10n/app_locale.dart';

/// 打开「那天的复盘」详情弹层（只读）。
///
/// 从「全部记录」页时间线里的复盘条目点进来：完整 / 简版复盘的全部答案
/// （情绪、一个词、一句话、第 2–5 问）都在这里看；盘中记录的修改 / 删除仍走
/// 「这一笔」详情弹层。
Future<void> showReviewDetailSheet(
  BuildContext context, {
  required DateTime date,
  required ReviewSummary review,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99241F1A),
    builder: (_) => ReviewDetailSheet(date: date, review: review),
  );
}

class ReviewDetailSheet extends StatelessWidget {
  const ReviewDetailSheet({
    super.key,
    required this.date,
    required this.review,
  });

  final DateTime date;
  final ReviewSummary review;

  @override
  Widget build(BuildContext context) {
    final mood = review.mood;
    final discipline = review.disciplineChoice;
    final blocks = review.isLossDay
        ? <({String label, String text})>[
            if (review.lossInPlan != null)
              (
                label: l10n('这笔亏在计划内还是计划外'),
                text: review.lossInPlan!
                    ? l10n('在计划内')
                    : l10n('在计划外'),
              ),
            if (review.lossRule.isNotEmpty)
              (label: l10n('我违背了哪一条'), text: review.lossRule),
            if (review.lossTomorrow.isNotEmpty)
              (label: l10n('明天还要做吗'), text: review.lossTomorrow),
            if (review.note.isNotEmpty)
              (label: l10n('贴的一段话'), text: review.note),
          ]
        : <({String label, String text})>[
            if (review.didRight.isNotEmpty)
              (label: l10n('做对了什么'), text: review.didRight),
            if (review.didWrong.isNotEmpty)
              (label: l10n('做错了什么'), text: review.didWrong),
            if (discipline != null || review.brokenRule.isNotEmpty)
              (
                label: l10n('今天按计划走了吗'),
                text: [
                  if (discipline != null) discipline.caption,
                  if (review.brokenRule.isNotEmpty)
                    l10n('破了这一条：{rule}', {'rule': review.brokenRule}),
                ].join('\n'),
              ),
            if (review.tomorrow.isNotEmpty)
              (label: l10n('明天如果再来一次，我会……'), text: review.tomorrow),
            if (review.note.isNotEmpty)
              (label: l10n('贴的一段话'), text: review.note),
          ];

    return RecordSheetShell(
      key: const ValueKey('review-detail-sheet'),
      title: l10n('那天的复盘'),
      subtitle: Text(
        '${fullDateLabel(date)}${review.isLossDay ? l10n(' · 亏钱日') : ''}',
        style: AppText.mono(11, color: Paper.ink3),
      ),
      closeKey: const ValueKey('review-detail-close'),
      onClose: () => Navigator.of(context).pop(),
      scrollKey: const ValueKey('review-detail-scroll'),
      children: [
        // 情绪底色 + 一个词 + 一句话
        Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          decoration: BoxDecoration(
            color: mood.color.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: mood.color.withValues(alpha: .22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  PatternMedallion(asset: mood.asset, size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Flexible(
                              child: Text(
                                review.word,
                                key: const ValueKey('review-detail-word'),
                                style: AppText.serif(
                                  22,
                                  height: 1.2,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${mood.label} · ${review.isFull ? '完整复盘' : '简版复盘'}',
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: .4,
                                color: mood.color,
                              ),
                            ),
                          ],
                        ),
                        if (review.quote.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            review.quote,
                            key: const ValueKey('review-detail-quote'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.5,
                              color: Paper.ink,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(height: 1, color: Paper.hairline),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCell(
                      value: '${review.records}',
                      label: l10n('盘中记录'),
                    ),
                  ),
                  Expanded(
                    child: _StatCell(
                      value: '${review.held}',
                      label: l10n('忍住了'),
                    ),
                  ),
                  Expanded(
                    child: _StatCell(
                      value: review.discipline,
                      label: l10n('纪律'),
                    ),
                  ),
                  if (review.score != null)
                    Expanded(
                      child: _StatCell(
                        value: '${review.score}/10',
                        label: l10n('自评'),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        for (final block in blocks) ...[
          RecordSectionLabel(block.label),
          const SizedBox(height: 8),
          _AnswerCard(text: block.text),
        ],
        if (blocks.isEmpty) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              color: Paper.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Paper.hairline),
            ),
            child: Text(
              l10n('这是一次简版复盘 · 只记下了当时的心情。'),
              key: ValueKey('review-detail-simple'),
              style: TextStyle(fontSize: 12.5, height: 1.5, color: Paper.muted),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          l10n('复盘内容只读 · 盘中记录可在时间线上点开修改'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10.5,
            letterSpacing: .3,
            color: Paper.ink3,
          ),
        ),
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppText.serif(18, height: 1.15)),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            letterSpacing: .5,
            color: Paper.muted,
          ),
        ),
      ],
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Paper.hairline),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13.5, height: 1.55, color: Paper.ink),
      ),
    );
  }
}
