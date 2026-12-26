import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import '../../widgets/closing_card.dart';
import '../today/today_models.dart';
import 'card_share_actions.dart';
import 'share_action_button.dart';
import '../../l10n/app_locale.dart';

/// 打开「分享盘后卡」页：整张卡预览 + 存到相册 / 分享给朋友
Future<void> showCardSharePage(
  BuildContext context, {
  required DateTime date,
  required ReviewSummary review,
  required String cardNo,
  FeelPattern? feel,
  Uint8List? coverBytes,
  CardShareActions actions = const CardShareActions(),
}) {
  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => CardSharePage(
        date: date,
        review: review,
        cardNo: cardNo,
        feel: feel,
        coverBytes: coverBytes,
        actions: actions,
      ),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fade = animation.drive(CurveTween(curve: Curves.easeOutCubic));
        final slide = animation.drive(
          Tween(
            begin: const Offset(0, .04),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)),
        );
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(position: slide, child: child),
        );
      },
    ),
  );
}

/// 分享盘后卡：屏幕上的预览就是导出的图（RepaintBoundary 包住整张海报）
///
/// 导出海报 = 纸色底（22px 留白）+ 314 宽的盘后卡，3 倍图 1074×1806 PNG；
/// 透明圆角不会变成黑底，直接存相册 / 发出去都是一张完整竖版图。
class CardSharePage extends StatefulWidget {
  const CardSharePage({
    super.key,
    required this.date,
    required this.review,
    required this.cardNo,
    this.feel,
    this.coverBytes,
    this.actions = const CardShareActions(),
  });

  final DateTime date;
  final ReviewSummary review;
  final String cardNo;
  final FeelPattern? feel;
  final Uint8List? coverBytes;
  final CardShareActions actions;

  @override
  State<CardSharePage> createState() => _CardSharePageState();
}

class _CardSharePageState extends State<CardSharePage> {
  final GlobalKey _boundaryKey = GlobalKey();
  final GlobalKey _shareButtonKey = GlobalKey();

  bool _busy = false;
  String? _status;
  bool _statusIsError = false;

  String get _fileName {
    final d = widget.date;
    String two(int v) => v.toString().padLeft(2, '0');
    return 'shoupan-card-${d.year}${two(d.month)}${two(d.day)}';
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
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final png = await widget.actions.capture(_boundaryKey);
      await widget.actions.saveToGallery(png, name: _fileName);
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
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final png = await widget.actions.capture(_boundaryKey);
      await widget.actions.share(png, name: _fileName, origin: origin);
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
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: Paper.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n('分享盘后卡'),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        color: Paper.ink,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: l10n('关闭分享页'),
                    child: GestureDetector(
                      key: const ValueKey('card-share-close'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.of(context).maybePop();
                      },
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFEDE6D8),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 17,
                          color: Paper.ink2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(22, 6, 22, 0),
              child: Text(
                l10n('存进相册，或者直接发给朋友 · 导出的就是下面这张卡'),
                style: TextStyle(fontSize: 11.5, color: Paper.muted),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 8),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: RepaintBoundary(
                      key: _boundaryKey,
                      child: _Poster(
                        date: widget.date,
                        review: widget.review,
                        cardNo: widget.cardNo,
                        feel: widget.feel,
                        coverBytes: widget.coverBytes,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(22, 4, 22, 14 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 20,
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Text(
                          _status ?? l10n('导出 3 倍图 · 1074 × 1806 PNG'),
                          key: ValueKey(_status ?? 'hint'),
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
                          buttonKey: const ValueKey('card-share-save'),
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
                          buttonKey: const ValueKey('card-share-system'),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 导出的海报：纸色留白 + 314 宽的盘后卡（与今日页「已复盘」的卡同一套版式）
class _Poster extends StatelessWidget {
  const _Poster({
    required this.date,
    required this.review,
    required this.cardNo,
    required this.feel,
    required this.coverBytes,
  });

  final DateTime date;
  final ReviewSummary review;
  final String cardNo;
  final FeelPattern? feel;
  final Uint8List? coverBytes;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Paper.paper,
      padding: const EdgeInsets.all(22),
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
    );
  }
}
