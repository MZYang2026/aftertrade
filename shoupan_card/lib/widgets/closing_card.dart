import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../features/review/cover_crop.dart';
import '../features/review/cover_image.dart';
import '../theme/pattern_assets.dart';
import '../theme/tokens.dart';
import '../utils/dates.dart';
import '../l10n/app_locale.dart';

/// 盘后卡（9:16 竖版，基准尺寸 314 × 558）
///
/// 内部按 314×558 的基准排版，再通过 [width] 等比缩放，
/// 所以今日页缩略图与完整预览 / 存图用的是同一套版式。
class ClosingCard extends StatelessWidget {
  const ClosingCard({
    super.key,
    required this.width,
    required this.date,
    required this.mood,
    required this.word,
    required this.quote,
    required this.records,
    required this.held,
    required this.discipline,
    required this.cardNo,
    this.feel,
    this.score,
    this.note = '',
    this.coverBytes,
    this.coverCrop = CoverCrop.initial,
    this.showSignature = true,
    this.signature,
    this.shadow = true,
  });

  final double width;
  final DateTime date;
  final MoodPattern mood;
  final String word;
  final String quote;
  final int records;
  final int held;
  final String discipline;
  final String cardNo;

  /// 当日体感；有则拼在「周三 · 大跌」里
  final FeelPattern? feel;

  /// 第 5 问（选填）：自评 1–10；为空时卡面不显示「自评」这一格
  final int? score;

  /// 第 5 问（选填）：贴的一段话；显示在大字与一句话下面（最多 3 行）
  final String note;

  /// 第 5 问（选填）：封面截图；有则把右上角的大情绪图案换成「贴纸照片」
  final Uint8List? coverBytes;

  /// 第 5 问（选填）：封面的取景（缩放 / 中心），默认 3:4 居中
  final CoverCrop coverCrop;

  /// 底部署名（默认带、可在设置里关）
  final bool showSignature;
  final String? signature;

  /// 是否自带投影（卡片墙的小卡关掉它，自己画一层更轻的）
  final bool shadow;

  static const double _baseWidth = 314;
  static const double _baseHeight = 558;

  /// 卡面高宽比（按 [width] 算高度用）
  static const double aspectRatio = _baseHeight / _baseWidth;

  @override
  Widget build(BuildContext context) {
    final scale = width / _baseWidth;
    // 卡面是固定版式的「印刷品」：内部文字一律不跟随系统字号缩放。
    // 否则系统字号调大时，日期 / 大字（追、等、稳、冲…）会被固定 140 版心与
    // 底部 558 基准高度裁切、溢出（真机反馈：卡片墙大字显示不全）。
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: width,
        height: _baseHeight * scale,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Paper.cardPaper,
          borderRadius: BorderRadius.circular(22 * scale),
          boxShadow: !shadow
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x73201610),
                    blurRadius: 36,
                    offset: Offset(0, 18),
                  ),
                ],
        ),
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: _baseWidth,
            height: _baseHeight,
            child: _CardFace(
              date: date,
              mood: mood,
              feel: feel,
              word: word,
              quote: quote,
              records: records,
              held: held,
              discipline: discipline,
              cardNo: cardNo,
              score: score,
              note: note,
              coverBytes: coverBytes,
              coverCrop: coverCrop,
              showSignature: showSignature,
              signature: signature ?? l10n('盘后 · 交易情绪日记'),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  /// 拉丁字母大字的可用宽度：封面照片（126 宽、右边距 8，且带一点旋转）左缘约在 180，
  /// 减去内容左缘 24，再留 14 的缝 —— 保证横排的英文词不会压到图上（与中文竖排「绝不叠字」一致）。
  static const double _latinWordMaxWidth = 142;

  const _CardFace({
    required this.date,
    required this.mood,
    required this.feel,
    required this.word,
    required this.quote,
    required this.records,
    required this.held,
    required this.discipline,
    required this.cardNo,
    required this.showSignature,
    required this.signature,
    required this.score,
    required this.note,
    required this.coverBytes,
    required this.coverCrop,
  });

  final DateTime date;
  final MoodPattern mood;
  final FeelPattern? feel;
  final String word;
  final String quote;
  final int records;
  final int held;
  final String discipline;
  final String cardNo;
  final bool showSignature;
  final String signature;
  final int? score;
  final String note;
  final Uint8List? coverBytes;
  final CoverCrop coverCrop;

  @override
  Widget build(BuildContext context) {
    final tag = feel == null
        ? weekdayLabel(date)
        : '${weekdayLabel(date)} · ${feel!.label}';

    // 大字排版：1 个字 140px 横排；2–4 个字竖排成题字列（避开右上角情绪图案，绝不叠字）
    final wordRunes = word.runes.toList();

    // 贴的一段话：把换行压成空格，最多 3 行，超出用省略号（完整内容留在复盘记录里）
    final noteFlat = note.replaceAll(RegExp(r'\s+'), ' ').trim();
    final cover = coverBytes;

    return Stack(
      children: [
        // 右上角：有封面截图就贴成一张「拍立得照片」（左下角带当天情绪小贴纸）；
        // 没有就是原来的大情绪图案圆（贴右、向右出血 1/3）
        if (cover != null)
          Positioned(
            right: 8,
            top: 48,
            child: _CoverPhoto(bytes: cover, crop: coverCrop, mood: mood),
          )
        else
          Positioned(
            right: -92,
            top: 64,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(color: Color(0x12241F1A), spreadRadius: 1),
                ],
              ),
              child: PatternMedallion(asset: mood.asset, size: 250),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n('盘后卡'),
                    style: AppText.mono(
                      10,
                      color: Paper.muted,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    'No.$cardNo',
                    style: AppText.mono(
                      10,
                      color: Paper.muted,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // 大日期单行不换行；屏宽不够或系统字号放大时等比缩小，不撑破版式
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  shortDate(date),
                  maxLines: 1,
                  softWrap: false,
                  style: AppText.serif(64, height: 1),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tag,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Paper.sub,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 26),
              // 固定 140 高度：词是 1–4 个字都保持同一版式节奏
              SizedBox(
                height: 140,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: wordRunes.length <= 1
                      ? Text(
                          word,
                          maxLines: 1,
                          softWrap: false,
                          style: AppText.serif(140, height: 1),
                        )
                      : isCjkWord(word)
                      // 中文 / 假名 / 谚文：竖排题字列（单字成行）
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            for (final rune in wordRunes)
                              Text(
                                String.fromCharCode(rune),
                                style: AppText.serif(
                                  140 / wordRunes.length * .96,
                                  height: .98,
                                ),
                              ),
                          ],
                        )
                      // 拉丁字母：横排一行，宽度收在封面照片左侧，绝不叠字
                      : SizedBox(
                          width: _latinWordMaxWidth,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              word,
                              maxLines: 1,
                              softWrap: false,
                              style: AppText.serif(120, height: 1),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                quote,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.serif(
                  19,
                  height: 1.5,
                  letterSpacing: .5,
                  shadows: const [
                    Shadow(color: Paper.cardPaper, blurRadius: 10),
                    Shadow(color: Paper.cardPaper, blurRadius: 3),
                  ],
                ),
              ),
              if (noteFlat.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.only(left: 9),
                  decoration: const BoxDecoration(
                    border: Border(
                      left: BorderSide(color: Color(0x33241F1A), width: 2),
                    ),
                  ),
                  child: Text(
                    noteFlat,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      height: 1.5,
                      letterSpacing: .2,
                      color: Paper.sub,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(height: 1, color: const Color(0x26241F1A)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Meta(value: '$records', label: l10n('盘中记录')),
                  ),
                  Expanded(
                    child: _Meta(value: '$held', label: l10n('忍住了')),
                  ),
                  Expanded(
                    child: _Meta(value: discipline, label: l10n('纪律')),
                  ),
                  if (score != null)
                    Expanded(
                      child: _Meta(value: '$score/10', label: l10n('自评')),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                showSignature ? signature : '',
                style: const TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.6,
                  color: Paper.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 盘后卡右上角的封面照片：一张微微倾斜的「拍立得」，左下角贴一枚情绪小圆贴纸。
///
/// 尺寸按 314×558 基准版心设计：126 宽，照片 112×150，从版心右侧贴住，
/// 与左侧题字列（≤140 宽）和下方一句话（从 y≈310 开始）都不重叠。
class _CoverPhoto extends StatelessWidget {
  const _CoverPhoto({
    required this.bytes,
    required this.crop,
    required this.mood,
  });

  final Uint8List bytes;
  final CoverCrop crop;
  final MoodPattern mood;

  static const double _photoW = 106;
  static const double _photoH = _photoW / kCoverAspect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 126,
      height: 180,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 4,
            top: 4,
            child: Transform.rotate(
              angle: .045,
              child: Container(
                width: 118,
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 16),
                decoration: BoxDecoration(
                  color: Paper.card,
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33201610),
                      blurRadius: 12,
                      offset: Offset(-2, 7),
                    ),
                  ],
                ),
                child: CoverImageView(
                  bytes: bytes,
                  crop: crop,
                  width: _photoW,
                  height: _photoH,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          // 当天情绪的小圆贴纸，压在照片左下角
          Positioned(
            left: 0,
            bottom: 2,
            child: Container(
              padding: const EdgeInsets.all(2.5),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Paper.card,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x26201610),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: PatternMedallion(asset: mood.asset, size: 28),
            ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 四格并排时每格只有 66 宽：数值太长（如 10/10）就等比缩小，不换行
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            softWrap: false,
            style: AppText.serif(20),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            color: Paper.muted,
            letterSpacing: .5,
          ),
        ),
      ],
    );
  }
}

/// 判断一个词是否该走竖排题字列。
///
/// 中文 / 假名 / 谚文按单字成行竖排（卡面的题字列设计）；
/// 拉丁字母横排一行，否则英文词会被逐字拆成 H / o / l / d 四行。
bool isCjkWord(String word) {
  for (final rune in word.runes) {
    if (rune >= 0x2E80 && rune <= 0x9FFF) return true; // CJK 统一表意文字
    if (rune >= 0x3040 && rune <= 0x30FF) return true; // 假名
    if (rune >= 0xAC00 && rune <= 0xD7AF) return true; // 谚文
  }
  return false;
}
