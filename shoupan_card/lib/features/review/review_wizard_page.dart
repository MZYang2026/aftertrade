import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import '../today/today_models.dart';
import 'cover_crop.dart';
import 'cover_crop_sheet.dart';
import 'cover_picker.dart';
import 'review_models.dart';
import 'review_widgets.dart';
import '../../l10n/app_locale.dart';

/// 打开复盘向导（4 问 + 1 个可选补充页，横向滑动，逐屏进入）。
///
/// 封存完成后返回 [ReviewDraft]；中途退出（× / 第 1 问跳过）返回 null。
/// [pickCover] 默认走系统相册（[pickCoverFromGallery]），测试 / 走查可注入。
Future<ReviewDraft?> showReviewWizard(
  BuildContext context, {
  required DateTime date,
  FeelPattern? feel,
  ReviewDraft? initialDraft,
  CoverPicker? pickCover,
  int initialPage = 0,
}) {
  return Navigator.of(context).push<ReviewDraft>(
    PageRouteBuilder<ReviewDraft>(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondaryAnimation) => ReviewWizardPage(
        date: date,
        feel: feel,
        initialDraft: initialDraft,
        pickCover: pickCover,
        initialPage: initialPage,
      ),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fade = animation.drive(CurveTween(curve: Curves.easeOutCubic));
        final slide = animation.drive(
          Tween(
            begin: const Offset(0, .05),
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

/// 复盘向导：4 问 + 第 5 问（选填补充）+ 盖章封存
///
/// 1. 今天，什么感觉？—— 情绪 5 档（唯一必选）+ 给今天一个词（选填）
///    · 仅当今日体感为「小跌 / 大跌」时，额外问一句「今天亏了吗？」（主观开关）
/// 2. 做对了什么？做错了什么？—— 两行短句（选填）
/// 3. 按计划走了吗？—— 守住了 / 一半 / 破了；破了可补「破了哪一条」
/// 4. 明天如果再来一次，我会…… —— 一句话（选填）
/// 5. 最后再留点什么？—— 打个分 / 贴一段话 / 放张截图当封面（都选填）
///
/// 「今天亏了吗」选「亏了」时，第 2–4 问换成亏钱日 3 问（计划内还是计划外 /
/// 违背了哪一条 / 明天还要做吗），只收事实、不灌鸡汤；第 5 问与封存流程不变。
/// 「今天亏了吗」不记金额、不算盈亏统计、不进分享卡，只作模板路由。
///
/// 任何一屏都能「跳过这一问」或左滑进入下一屏；只答第 1 问也算复盘（简版）。
class ReviewWizardPage extends StatefulWidget {
  const ReviewWizardPage({
    super.key,
    required this.date,
    this.feel,
    this.initialDraft,
    this.initialPage = 0,
    this.pickCover,
  });

  final DateTime date;

  /// 今日体感（只读回显；为空则不显示回显胶囊）
  final FeelPattern? feel;

  /// 「修改」时带入已封存的答案；为空则是全新复盘
  final ReviewDraft? initialDraft;

  /// 走查 / 测试用：直接落在某一问
  final int initialPage;

  /// 选封面截图的方式；默认走系统相册
  final CoverPicker? pickCover;

  static const questionCount = 5;

  @override
  State<ReviewWizardPage> createState() => _ReviewWizardPageState();
}

class _ReviewWizardPageState extends State<ReviewWizardPage> {
  static const _count = ReviewWizardPage.questionCount;

  late ReviewDraft _draft = widget.initialDraft ?? const ReviewDraft();
  late int _page;
  late final PageController _pager;

  late final TextEditingController _didRightCtrl = TextEditingController(
    text: _draft.didRight,
  );
  late final TextEditingController _didWrongCtrl = TextEditingController(
    text: _draft.didWrong,
  );
  late final TextEditingController _brokenRuleCtrl = TextEditingController(
    text: _draft.brokenRule,
  );
  late final TextEditingController _tomorrowCtrl = TextEditingController(
    text: _draft.tomorrow,
  );
  late final TextEditingController _noteCtrl = TextEditingController(
    text: _draft.note,
  );
  late final TextEditingController _lossRuleCtrl = TextEditingController(
    text: _draft.lossRule,
  );
  late final TextEditingController _lossTomorrowCtrl = TextEditingController(
    text: _draft.lossTomorrow,
  );

  bool _sealing = false;
  bool _pickingCover = false;
  String? _coverError;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage.clamp(0, _count - 1);
    _pager = PageController(initialPage: _page);
  }

  @override
  void dispose() {
    _pager.dispose();
    _didRightCtrl.dispose();
    _didWrongCtrl.dispose();
    _brokenRuleCtrl.dispose();
    _tomorrowCtrl.dispose();
    _noteCtrl.dispose();
    _lossRuleCtrl.dispose();
    _lossTomorrowCtrl.dispose();
    super.dispose();
  }

  /// 只有体感为「小跌 / 大跌」才问「今天亏了吗」，避免大涨或空仓日被误问；
  /// 「修改」时若此前已答过，也继续露出以便改回「没亏」
  bool get _showLossQuestion =>
      widget.feel == FeelPattern.dip ||
      widget.feel == FeelPattern.crash ||
      _draft.lostToday != null;

  void _update(ReviewDraft next) {
    setState(() => _draft = next);
  }

  void _onPageChanged(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_page != index) setState(() => _page = index);
  }

  void _goTo(int index) {
    if (index < 0 || index >= _count || index == _page) return;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.lightImpact();
    setState(() => _page = index);
    _pager.animateToPage(
      index,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  /// 第 1 问没选情绪时不可前进；最后一问没选情绪时按钮是「去选个感觉」可点；
  /// 中间几问随时可前进 / 跳过
  bool get _ctaEnabled {
    if (_draft.mood == null) return _page == _count - 1;
    return true;
  }

  String get _ctaLabel {
    if (_page < _count - 1) return l10n('下一步');
    return _draft.mood == null
        ? l10n('还差第 1 问 · 去选个感觉')
        : l10n('封存今天');
  }

  String get _skipLabel {
    if (_page < _count - 1) return l10n('跳过这一问');
    return _draft.mood == null
        ? l10n('回第 1 问选个感觉')
        : l10n('跳过，直接封存');
  }

  void _primaryAction() {
    if (_page < _count - 1) {
      _goTo(_page + 1);
      return;
    }
    if (_draft.mood == null) {
      _goTo(0);
      return;
    }
    _seal();
  }

  void _skipAction() {
    if (_page == 0) {
      // 第 1 问是唯一必选：跳过它意味着今天不复盘，直接退出
      HapticFeedback.selectionClick();
      Navigator.of(context).maybePop();
      return;
    }
    if (_page < _count - 1) {
      _goTo(_page + 1);
      return;
    }
    if (_draft.mood == null) {
      _goTo(0);
      return;
    }
    _seal();
  }

  void _seal() {
    if (_draft.mood == null || _sealing) return;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.mediumImpact();
    setState(() => _sealing = true);
  }

  void _finishSeal() {
    if (!mounted) return;
    Navigator.of(context).pop(_draft);
  }

  Future<void> _pickCover() async {
    if (_pickingCover) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _pickingCover = true;
      _coverError = null;
    });
    try {
      final bytes = await (widget.pickCover ?? pickCoverFromGallery)();
      if (!mounted) return;
      setState(() {
        _pickingCover = false;
        if (bytes != null && bytes.isNotEmpty) {
          // 新图 = 新封面：清掉旧的落盘路径（封存时重新落盘），取景回到 3:4 居中
          _draft = _draft.copyWith(
            coverBytes: bytes,
            coverPath: null,
            coverCrop: CoverCrop.initial,
          );
        }
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _pickingCover = false;
        _coverError = l10n('没拿到图（{code}）· 可以再试一次，或跳过这一步', {'code': e.code});
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pickingCover = false;
        _coverError = l10n('这张图没读出来 · 换一张试试，或者跳过这一步');
      });
    }
  }

  Future<void> _adjustCrop() async {
    final bytes = _draft.coverBytes;
    if (bytes == null || bytes.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final crop = await showCoverCropSheet(
      context,
      bytes: bytes,
      initialCrop: _draft.coverCrop,
    );
    if (crop == null || !mounted) return;
    setState(() => _draft = _draft.copyWith(coverCrop: crop));
  }

  @override
  Widget build(BuildContext context) {
    final mood = _draft.mood;
    final accent = mood?.color ?? Paper.amber;

    return Scaffold(
      backgroundColor: Paper.paper,
      body: Stack(
        children: [
          // 选中情绪后，右上角透出当天主色的一团光晕
          Positioned(
            top: -150,
            right: -130,
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 480),
                curve: Curves.easeOut,
                width: 440,
                height: 440,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accent.withValues(alpha: mood == null ? .10 : .26),
                      accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
                  child: _topBar(context),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                  child: _progress(),
                ),
                if (_draft.isLossDay)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
                    child: Text(
                      l10n('亏钱日 · 只收事实，不灌鸡汤'),
                      key: const ValueKey('review-loss-mode-tag'),
                      style: const TextStyle(
                        fontSize: 10.5,
                        letterSpacing: .5,
                        color: Paper.muted,
                      ),
                    ),
                  ),
                Expanded(
                  child: PageView(
                    controller: _pager,
                    onPageChanged: _onPageChanged,
                    physics: const BouncingScrollPhysics(),
                    children: [_q1(), _q2(), _q3(), _q4(), _q5()],
                  ),
                ),
                _footer(),
              ],
            ),
          ),
          if (_sealing && mood != null)
            Positioned.fill(
              child: StampOverlay(
                date: widget.date,
                mood: mood,
                onCompleted: _finishSeal,
              ),
            ),
        ],
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n('复盘 · 第 {page} 问 / 共 {count} 问', {'page': _page + 1, 'count': _count}),
            style: const TextStyle(
              fontSize: 12,
              color: Paper.ink2,
              letterSpacing: 1,
            ),
          ),
        ),
        Semantics(
          button: true,
          label: l10n('退出复盘'),
          child: GestureDetector(
            key: const ValueKey('review-close'),
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              Navigator.of(context).maybePop();
            },
            child: Padding(
              padding: const EdgeInsets.only(left: 14, top: 6, bottom: 6),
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
        ),
      ],
    );
  }

  Widget _progress() {
    return Row(
      children: [
        for (var i = 0; i < _count; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOut,
                height: 3,
                decoration: BoxDecoration(
                  color: i <= _page ? Paper.ink : const Color(0x1A241F1A),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// 各问共用的页面骨架：宋体大问句 + 一行注释 + 各问内容（可滚动，键盘弹出不溢出）
  Widget _pageFrame({
    required String headline,
    required String sub,
    required List<Widget> children,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 26),
                Text(
                  headline,
                  style: AppText.serif(42, height: 1.22, letterSpacing: 1),
                ),
                const SizedBox(height: 10),
                Text(
                  sub,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Paper.muted,
                    height: 1.5,
                  ),
                ),
                ...children,
              ],
            ),
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------ 第 1 问

  Widget _q1() {
    final feel = widget.feel;
    return _pageFrame(
      headline: l10n('今天，\n什么感觉？'),
      sub: l10n('凭直觉，选最接近的那一档'),
      children: [
        const SizedBox(height: 28),
        MoodSelector(
          selected: _draft.mood,
          onSelected: (mood) => _update(_draft.copyWith(mood: mood)),
        ),
        if (feel != null)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: FeelEcho(feel: feel),
          ),
        if (_showLossQuestion) ...[
          const SizedBox(height: 20),
          LossToggle(
            selected: _draft.lostToday,
            onChanged: (v) => _update(_draft.copyWith(lostToday: v)),
          ),
        ],
        const SizedBox(height: 26),
        Text(
          l10n('给今天一个词'),
          style: TextStyle(fontSize: 11, color: Paper.ink3, letterSpacing: 1.5),
        ),
        const SizedBox(height: 10),
        WordPicker(
          word: _draft.word,
          onChanged: (word) => _update(_draft.copyWith(word: word)),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _draft.mood?.color ?? Paper.outlineStrong,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Align(
                  key: ValueKey(_draft.mood),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _draft.mood == null
                        ? l10n('选中的情绪，会变成今天盘后卡的底色')
                        : l10n('「{mood}」会成为今天盘后卡的底色', {'mood': _draft.mood!.label}),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Paper.ink3,
                      height: 1.4,
                      letterSpacing: .3,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ------------------------------------------------------------ 第 2 问

  Widget _q2() {
    if (_draft.isLossDay) {
      return _pageFrame(
        headline: l10n('这笔亏，\n在计划内\n还是计划外？'),
        sub: l10n('只分两种 · 不记金额，不写检讨'),
        children: [
          const SizedBox(height: 26),
          LossInPlanSelector(
            selected: _draft.lossInPlan,
            onChanged: (v) => _update(_draft.copyWith(lossInPlan: v)),
          ),
        ],
      );
    }
    return _pageFrame(
      headline: l10n('做对了什么？\n做错了什么？'),
      sub: l10n('各写一行，写不出也没关系'),
      children: [
        const SizedBox(height: 26),
        AnswerCard(
          label: l10n('做对了'),
          caption: l10n('哪一步守住了'),
          dotColor: Paper.green,
          hint: l10n('比如：没追高、按计划减了一半'),
          fieldKey: const ValueKey('review-did-right'),
          controller: _didRightCtrl,
          maxLength: 20,
          textInputAction: TextInputAction.next,
          onChanged: (v) => _update(_draft.copyWith(didRight: v)),
        ),
        const SizedBox(height: 12),
        AnswerCard(
          label: l10n('做错了'),
          caption: l10n('哪一步没忍住'),
          dotColor: const Color(0xFFC0553F),
          hint: l10n('比如：追高、割在地板、临时加仓'),
          fieldKey: const ValueKey('review-did-wrong'),
          controller: _didWrongCtrl,
          maxLength: 20,
          onChanged: (v) => _update(_draft.copyWith(didWrong: v)),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ 第 3 问

  Widget _q3() {
    if (_draft.isLossDay) {
      return _pageFrame(
        headline: l10n('我违背了\n哪一条？'),
        sub: l10n('只写事实 · 写不出也没关系'),
        children: [
          const SizedBox(height: 26),
          AnswerCard(
            label: l10n('违背了哪一条'),
            caption: l10n('自己定过的规矩'),
            dotColor: Paper.ink2,
            hint: l10n('比如：说好不补仓，又补了'),
            fieldKey: const ValueKey('review-loss-rule'),
            controller: _lossRuleCtrl,
            maxLength: 20,
            onChanged: (v) => _update(_draft.copyWith(lossRule: v)),
          ),
        ],
      );
    }
    return _pageFrame(
      headline: l10n('按计划\n走了吗？'),
      sub: l10n('选一个最接近的 · 也可以不选'),
      children: [
        const SizedBox(height: 26),
        DisciplineSelector(
          selected: _draft.discipline,
          onChanged: (d) {
            _update(_draft.copyWith(discipline: d));
            if (d != Discipline.broken) {
              FocusManager.instance.primaryFocus?.unfocus();
            }
          },
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _draft.discipline == Discipline.broken
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: AnswerCard(
                    label: l10n('破了哪一条'),
                    hint: l10n('比如：说好不补仓，又补了'),
                    fieldKey: const ValueKey('review-broken-rule'),
                    controller: _brokenRuleCtrl,
                    maxLength: 20,
                    onChanged: (v) => _update(_draft.copyWith(brokenRule: v)),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ 第 4 问

  Widget _q4() {
    if (_draft.isLossDay) {
      return _pageFrame(
        headline: l10n('明天\n还要做吗？'),
        sub: l10n('只写一句事实 · 不写也行'),
        children: [
          const SizedBox(height: 22),
          ReviewRecap(draft: _draft),
          const SizedBox(height: 12),
          _tomorrowField(
            fieldKey: const ValueKey('review-loss-tomorrow'),
            controller: _lossTomorrowCtrl,
            hint: l10n('比如：不做了，先停一天'),
            length: _draft.lossTomorrow.length,
            onChanged: (v) => _update(_draft.copyWith(lossTomorrow: v)),
          ),
        ],
      );
    }
    return _pageFrame(
      headline: l10n('明天如果\n再来一次，\n我会……'),
      sub: l10n('写一句给明天的自己，不写也行'),
      children: [
        const SizedBox(height: 22),
        ReviewRecap(draft: _draft),
        const SizedBox(height: 12),
        _tomorrowField(
          fieldKey: const ValueKey('review-tomorrow'),
          controller: _tomorrowCtrl,
          hint: l10n('比如：先等十分钟，再决定'),
          length: _draft.tomorrow.length,
          onChanged: (v) => _update(_draft.copyWith(tomorrow: v)),
        ),
      ],
    );
  }

  Widget _tomorrowField({
    required Key fieldKey,
    required TextEditingController controller,
    required String hint,
    required int length,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Paper.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: fieldKey,
            controller: controller,
            minLines: 3,
            maxLines: 4,
            maxLength: 24,
            style: const TextStyle(fontSize: 15, color: Paper.ink, height: 1.6),
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 14, color: Paper.ink3),
            ),
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  maxLength,
                }) => null,
            onChanged: onChanged,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$length / 24',
              style: AppText.mono(10.5, color: Paper.ink3),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ 第 5 问（选填）

  Widget _q5() {
    return _pageFrame(
      headline: l10n('最后，\n再留点什么？'),
      sub: l10n('打个分 · 贴段话 · 放张截图当封面 —— 都选填，不填也能封存'),
      children: [
        const SizedBox(height: 14),
        ReviewRecap(draft: _draft),
        const SizedBox(height: 10),
        ScorePicker(
          score: _draft.score,
          accent: _draft.mood?.color ?? Paper.ink,
          onChanged: (score) => _update(_draft.copyWith(score: score)),
        ),
        const SizedBox(height: 10),
        NoteCard(
          controller: _noteCtrl,
          onChanged: (note) => _update(_draft.copyWith(note: note)),
        ),
        const SizedBox(height: 10),
        CoverPickerTile(
          cover: _draft.coverBytes,
          crop: _draft.coverCrop,
          picking: _pickingCover,
          error: _coverError,
          onPick: _pickCover,
          onAdjustCrop: _adjustCrop,
          onRemove: () {
            HapticFeedback.selectionClick();
            setState(() {
              _coverError = null;
              _draft = _draft.copyWith(
                coverBytes: null,
                coverPath: null,
                coverCrop: CoverCrop.initial,
              );
            });
          },
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  // ------------------------------------------------------------ 底部动作

  Widget _footer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WizardCta(
            label: _ctaLabel,
            enabled: _ctaEnabled,
            onTap: _primaryAction,
          ),
          const SizedBox(height: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _skipAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                _skipLabel,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Paper.ink3,
                  letterSpacing: .3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
