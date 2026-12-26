import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/app_database.dart';
import 'data/demo_seed.dart';
import 'data/journal_repository.dart';
import 'features/onboarding/onboarding_gate.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/review/cover_picker.dart';
import 'features/review/cover_store.dart';
import 'features/review/review_models.dart';
import 'features/review/review_prompter.dart';
import 'features/review/review_wizard_page.dart';
import 'features/share/card_share_actions.dart';
import 'features/share/card_share_page.dart';
import 'features/settings/decision_log_page.dart';
import 'features/settings/decision_models.dart';
import 'features/settings/reminder_scheduler.dart';
import 'features/settings/settings_page.dart';
import 'features/today/today_controller.dart';
import 'features/today/today_models.dart';
import 'features/today/all_records_page.dart';
import 'features/today/note_detail_sheet.dart';
import 'features/today/quick_record_sheet.dart';
import 'features/today/speech_transcriber.dart';
import 'features/today/tag_manager_page.dart';
import 'features/today/today_page.dart';
import 'theme/tokens.dart';
import 'l10n/app_locale.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 本地库：App 文档目录下的 shoupan_card.sqlite（Drift）
  final database = AppDatabase.open();
  final journal = JournalRepository(database);
  final today = DateTime.now();

  // 首次启动（空库）写入一份演示数据（今天盘中 + 过去 6 天已复盘），
  // 之后一律从库里读回；封面路径与取景参数都落在 day_log，
  // 冷启动由封面仓库按路径读回字节。
  final seed = buildDemoSeed(today);
  final snapshot = await journal.loadOrSeedDay(
    today,
    seed: seed.today,
    history: seed.history,
  );
  final controller = TodayController.fromDay(
    date: today,
    day: snapshot,
    journal: journal,
  );

  runApp(
    ShoupanCardApp(
      controller: controller,
      journal: journal,
      onboardingGate: MetaOnboardingGate(journal),
      reviewPrompter: const MethodChannelReviewPrompter(),
      reminderScheduler: const MethodChannelReminderScheduler(),
    ),
  );
}

/// 盘后 · 交易情绪日记
///
/// 当前已有「今日」三态页（盘中 / 收盘后 / 已复盘）+ 复盘向导
/// （4 问 + 第 5 问选填 + 封面取景 + 盖章封存）+ 盘后卡分享 / 存相册。
class ShoupanCardApp extends StatefulWidget {
  const ShoupanCardApp({
    super.key,
    this.controller,
    this.journal,
    this.pickCover,
    this.coverStore,
    this.shareActions,
    this.speechTranscriber,
    this.onboardingGate,
    this.reviewPrompter,
    this.reminderScheduler,
    this.localeNotifier,
    this.initialLanguage,
  });

  /// 测试时可注入；不传则使用演示数据
  final TodayController? controller;

  /// 本地库入口（标签管理页用；不传时「我」Tab 保留占位提示）
  final JournalRepository? journal;

  /// 选封面截图的方式（测试 / 走查可注入假实现）；不传走系统相册
  final CoverPicker? pickCover;

  /// 封面文件仓库（默认 App 文档目录）；测试可注入临时目录
  final CoverStore? coverStore;

  /// 分享页的导出 / 存相册 / 系统分享（默认走 RepaintBoundary + gal + share_plus）
  final CardShareActions? shareActions;

  /// 按住说话的端侧转文字（默认走 iOS 原生 channel；测试 / 走查可注入假实现）
  final SpeechTranscriber? speechTranscriber;

  /// 首启引导闸门（main 里传 [MetaOnboardingGate]；测试 / 走查不传则不弹引导）
  final OnboardingGate? onboardingGate;

  /// 系统评分请求（完成一次完整复盘并生成卡片后）
  final ReviewPrompter? reviewPrompter;

  /// 本机每日提醒调度
  final ReminderScheduler? reminderScheduler;

  /// 界面语言通知器（测试可注入；默认内部创建并从 app_meta 读回）
  final ValueNotifier<Locale>? localeNotifier;

  /// 初始界面语言（走查 / 测试可直接指定，不读库）
  final AppLanguage? initialLanguage;

  @override
  State<ShoupanCardApp> createState() => _ShoupanCardAppState();
}

class _ShoupanCardAppState extends State<ShoupanCardApp> {
  late final TodayController _controller =
      widget.controller ?? TodayController();
  late final CoverStore _coverStore = widget.coverStore ?? CoverStore();
  late final ValueNotifier<Locale> _locale = widget.localeNotifier ??
      ValueNotifier<Locale>(
        resolveAppLocale(
          widget.initialLanguage ?? AppLanguage.zh,
          WidgetsBinding.instance.platformDispatcher.locale,
        ),
      );

  @override
  void initState() {
    super.initState();
    _locale.addListener(_syncLocale);
    setActiveLocale(_locale.value);
    if (widget.initialLanguage == null) {
      widget.journal?.loadSettings().then((settings) {
        if (!mounted) return;
        _locale.value = resolveAppLocale(
          settings.appLanguage,
          WidgetsBinding.instance.platformDispatcher.locale,
        );
      }).catchError((Object _) {});
    }
  }

  void _syncLocale() => setActiveLocale(_locale.value);

  @override
  void dispose() {
    _locale.removeListener(_syncLocale);
    if (widget.localeNotifier == null) _locale.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _changeLanguage(AppLanguage pref) {
    _locale.value = resolveAppLocale(
      pref,
      WidgetsBinding.instance.platformDispatcher.locale,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: _locale,
      builder: (_, locale, _) => LocaleScope(
        notifier: _locale,
        child: MaterialApp(
          title: l10n('盘后'),
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: const [Locale('zh'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: buildPaperTheme(),
          home: _TodayDemoHost(
            controller: _controller,
            journal: widget.journal,
            pickCover: widget.pickCover,
            coverStore: _coverStore,
            shareActions: widget.shareActions ?? const CardShareActions(),
            speechTranscriber: widget.speechTranscriber,
            onboardingGate: widget.onboardingGate,
            reviewPrompter: widget.reviewPrompter,
            reminderScheduler: widget.reminderScheduler,
            onLanguageChanged: _changeLanguage,
          ),
        ),
      ),
    );
  }
}

class _TodayDemoHost extends StatefulWidget {
  const _TodayDemoHost({
    required this.controller,
    required this.coverStore,
    required this.shareActions,
    this.journal,
    this.pickCover,
    this.speechTranscriber,
    this.onboardingGate,
    this.reviewPrompter,
    this.reminderScheduler,
    this.onLanguageChanged,
  });

  final TodayController controller;
  final CoverStore coverStore;
  final CardShareActions shareActions;
  final JournalRepository? journal;
  final CoverPicker? pickCover;
  final SpeechTranscriber? speechTranscriber;
  final OnboardingGate? onboardingGate;
  final ReviewPrompter? reviewPrompter;
  final ReminderScheduler? reminderScheduler;
  final ValueChanged<AppLanguage>? onLanguageChanged;

  @override
  State<_TodayDemoHost> createState() => _TodayDemoHostState();
}

class _TodayDemoHostState extends State<_TodayDemoHost> {
  TodayController get controller => widget.controller;
  CoverStore get coverStore => widget.coverStore;
  CardShareActions get shareActions => widget.shareActions;
  JournalRepository? get journal => widget.journal;
  CoverPicker? get pickCover => widget.pickCover;
  late final SpeechTranscriber _speech =
      widget.speechTranscriber ?? MethodChannelSpeechTranscriber();

  /// 本机设置（提醒 / 隐私锁 / 配色 / 跳过呼吸…），从 app_meta 读回。
  AppSettings _settings = const AppSettings();

  @override
  void initState() {
    super.initState();
    // 冷启动 / 模拟从数据库恢复：已复盘且有封面路径但还没字节时，从本机仓库读回
    if (controller.phase == TodayPhase.reviewed &&
        controller.review.coverPath != null &&
        controller.coverBytes == null) {
      controller.restoreCover(coverStore).catchError((Object _) {});
    }
    final repo = journal ?? controller.journal;
    if (repo != null) {
      repo
          .loadSettings()
          .then((loaded) {
            if (mounted) setState(() => _settings = loaded);
          })
          .catchError((Object _) {});
    }
    _maybeOnboarding();
  }

  /// 只在首次启动显示引导；第 4 屏选中的情绪暂存到闸门，等第一次新复盘时预选。
  Future<void> _maybeOnboarding() async {
    final gate = widget.onboardingGate;
    if (gate == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final repo = journal ?? controller.journal;
      var settings = _settings;
      if (repo != null) {
        settings = await repo.loadSettings().catchError(
          (Object _) => _settings,
        );
      }
      final show = await gate.shouldShow();
      if (!mounted) return;
      if (show) {
        final mood = await showOnboarding(
          context,
          reduceMotion: settings.reduceMotion,
        );
        if (!mounted) return;
        await gate.markDone(mood: mood);
        if (mood != null && mounted) {
          _toast(context, l10n('收盘后复盘时会带着「{mood}」', {'mood': mood.label}));
        }
      }
      // 默认提醒只同步一次，且等引导结束 2 秒后再请求通知授权，不打断首启激活
      final scheduler = widget.reminderScheduler;
      if (scheduler != null &&
          repo != null &&
          await repo.readMeta('meta.reminder_synced') != '1') {
        Future<void>.delayed(const Duration(seconds: 2), () async {
          if (!mounted) return;
          await scheduler.sync(settings);
          await repo
              .writeMeta('meta.reminder_synced', '1')
              .catchError((Object _) {});
        });
      }
    });
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textAlign: TextAlign.center),
          duration: const Duration(milliseconds: 1500),
          width: 300,
        ),
      );
  }

  Future<void> _openPhaseSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _PhaseSheet(controller: controller),
    );
  }

  /// 打开复盘向导：封存后把草稿转成 ReviewSummary 回写今日页。
  ///
  /// 封面在这里落盘：草稿里是新选的字节就写入 App 文档目录（换图 / 移除时删旧文件），
  /// 总结里只带相对路径 [ReviewSummary.coverPath]；「修改」时先从仓库读回字节再进向导。
  Future<void> _openReview(BuildContext context, {bool editing = false}) async {
    ReviewDraft? initial = editing ? controller.review.toDraft() : null;
    if (!editing && initial == null && widget.onboardingGate != null) {
      final mood = await widget.onboardingGate!.consumePendingMood();
      if (mood != null) initial = ReviewDraft(mood: mood);
      if (!context.mounted) return;
    }
    if (initial != null) {
      final path = initial.coverPath;
      if (path != null) {
        final bytes = await coverStore.read(path);
        if (!context.mounted) return;
        initial = initial.copyWith(
          coverBytes: bytes,
          coverPath: bytes == null ? null : path,
        );
      }
    }

    final draft = await showReviewWizard(
      context,
      date: controller.date,
      feel: controller.feel,
      initialDraft: initial,
      pickCover: pickCover,
    );
    if (draft == null || !context.mounted) return;

    final previousPath = controller.review.coverPath;
    final bytes = draft.coverBytes;
    String? coverPath;
    if (bytes != null && bytes.isNotEmpty) {
      // 新选的图（草稿里没有路径）才写文件；只改取景 / 只改文字沿用原文件
      coverPath = draft.coverPath ?? await coverStore.save(bytes);
      if (previousPath != null && previousPath != coverPath) {
        await coverStore.delete(previousPath);
      }
    } else if (previousPath != null) {
      await coverStore.delete(previousPath);
    }
    if (!context.mounted) return;

    final summary = draft.toSummary(
      records: controller.notes.length,
      held: controller.heldCount,
      coverPath: coverPath,
    );
    controller.completeReview(summary, coverBytes: bytes);
    _toast(
      context,
      editing
          ? l10n('已更新今天的盘后卡')
          : summary.isFull
          ? l10n('封存了 · 今日盘后卡已生成')
          : l10n('封存了 · 简版复盘也算数'),
    );

    // 完成一次完整复盘并生成卡片后，最多弹一次系统评分请求；失败静默忽略
    final prompter = widget.reviewPrompter;
    final repo = journal ?? controller.journal;
    if (summary.isFull &&
        !editing &&
        prompter != null &&
        repo != null &&
        await repo.readMeta('meta.review_prompted') != '1') {
      await repo
          .writeMeta('meta.review_prompted', '1')
          .catchError((Object _) {});
      prompter.requestReview().catchError((Object _) {});
    }
  }

  Future<void> _openShare(BuildContext context) {
    return showCardSharePage(
      context,
      date: controller.date,
      review: controller.review,
      cardNo: controller.cardNo,
      feel: controller.feel,
      coverBytes: controller.coverBytes,
      actions: shareActions,
    );
  }

  /// 打开「记一笔」快速记录面板：记下后追加到盘中时间线并落库。
  ///
  /// [kind] 为 null 时（悬浮 ＋）默认「手痒」；「随手记一句」传 thought。
  /// 手痒会先走「冷静 3 秒 + 真的下单了吗？」，回答随记录一起落库，提示按回答区分。
  Future<void> _openQuickRecord(BuildContext context, {NoteKind? kind}) async {
    final recentTickers = await controller.loadRecentTickers();
    if (!context.mounted) return;
    final note = await showQuickRecordSheet(
      context,
      initialKind: kind ?? NoteKind.urge,
      skipBreath: _settings.skipBreath,
      transcriber: _speech,
      recentTickers: recentTickers,
    );
    if (note == null || !context.mounted) return;
    controller.addNote(note);
    final String message;
    if (note.kind == NoteKind.urge && note.acted == false) {
      message = l10n('记下了 · 这次忍住了');
    } else if (note.kind == NoteKind.urge && note.acted == true) {
      message = l10n('记下了 · 下单了，记下这一笔');
    } else {
      message = l10n('记下了 · 今天第 {n} 笔', {'n': controller.notes.length});
    }
    _toast(context, message);
  }

  /// 打开「标签管理」页：集中看内置 / 自定义标签及用量，新增 / 改名 / 删除。
  /// 标签索引落 `tag` 表，删 / 改名会同步摘掉或替换所有记录上的标签。
  /// 有改动后重读今天的记录，让今日页时间线上的标签也跟着变。
  Future<bool> _openTagManager(BuildContext context) async {
    final repo = journal ?? controller.journal;
    if (repo == null) return false;
    final changed = await showTagManagerPage(context, repository: repo);
    if (changed && context.mounted) await controller.reloadNotes();
    return changed;
  }

  /// 打开「决策日志」页：只记为什么买 / 打算怎么卖 / 状态 / 了结补一句，不做盈亏。
  Future<void> _openDecisionLog(BuildContext context) async {
    final repo = journal ?? controller.journal;
    if (repo == null) {
      _toast(context, l10n('决策日志需要本地库'));
      return;
    }
    await showDecisionLogPage(context, repository: repo);
  }

  /// 打开「我 / 设置」页：统计概览 + 入口 + 提醒 / 隐私 / 配色 / 数据 / 关于。
  /// 设置改动后回传给宿主，刷新「跳过呼吸」等即时生效项。
  Future<void> _openSettings(BuildContext context) async {
    final repo = journal ?? controller.journal;
    if (repo == null) {
      _toast(context, l10n('设置需要本地库'));
      return;
    }
    final days = await controller.loadAllDays();
    if (!context.mounted) return;
    await showSettingsPage(
      context,
      repository: repo,
      days: days,
      today: controller.date,
      settings: _settings,
      onOpenTags: () => _openTagManager(context),
      onOpenDecisions: () => _openDecisionLog(context),
      onOpenRecords: () => _openAllRecords(context),
      reminderScheduler: widget.reminderScheduler,
      onLanguageChanged: widget.onLanguageChanged,
    );
    // 设置页可能在 pop 前把改动写进库；这里再读一次确保拿到最新值
    final latest = await repo.loadSettings();
    if (context.mounted) setState(() => _settings = latest);
  }

  /// 打开「全部记录」页：按日期倒序列出每天记录，含「真的下单了吗？」回答与补答；
  /// 顶部可切到「卡片墙」翻看所有已封存的盘后卡（封面从本机仓库读回）。
  ///
  /// 在页里改 / 删今天的一笔会同步今日页与盘后卡；往日记录直接落库。
  /// 返回后重新读一次库里最新的记录，下次打开也是新的。
  Future<void> _openAllRecords(BuildContext context) async {
    final days = await controller.loadAllDays();
    final repo = journal ?? controller.journal;
    final decisions = repo == null
        ? const <DecisionEntry>[]
        : await repo.loadDecisions();
    if (!context.mounted) return;
    await showAllRecordsPage(
      context,
      days: days,
      today: controller.date,
      todayCardNo: controller.cardNo,
      decisions: decisions,
      loadCover: coverStore.read,
      onUpdate: controller.updateNoteOn,
      onDelete: controller.removeNoteOn,
      onManageTags: journal != null || controller.journal != null
          ? () => _openTagManager(context)
          : null,
      onReloadDays: controller.loadAllDays,
      onRecentTickers: controller.loadRecentTickers,
    );
  }

  /// 点时间线里的一条记录 → 打开「这一笔」详情：事后修改 / 补答「真的下单了吗？」/ 删除。
  ///
  /// 删除时手痒后的回答存在同一行记录上，随记录一起删掉；条数与「忍住了」同步变。
  Future<void> _openNoteDetail(BuildContext context, int index) async {
    if (index < 0 || index >= controller.notes.length) return;
    HapticFeedback.selectionClick();
    final recentTickers = await controller.loadRecentTickers();
    if (!context.mounted) return;
    final result = await showNoteDetailSheet(
      context,
      note: controller.notes[index],
      recentTickers: recentTickers,
    );
    if (result == null || !context.mounted) return;
    switch (result) {
      case NoteDetailSaved(:final note):
        controller.updateNote(index, note);
        _toast(context, l10n('已更新这一笔'));
      case NoteDetailDeleted():
        controller.removeNote(index);
        _toast(context, l10n('删掉了这一笔'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return TodayPage(
      controller: controller,
      onLongPressDate: () {
        HapticFeedback.selectionClick();
        _openPhaseSheet(context);
      },
      onQuickRecord: () {
        HapticFeedback.selectionClick();
        _openQuickRecord(context);
      },
      onAddNote: (kind) {
        HapticFeedback.selectionClick();
        _openQuickRecord(context, kind: kind ?? NoteKind.thought);
      },
      onStartReview: () => _openReview(context),
      onEditReview: () => _openReview(context, editing: true),
      onTapNote: (index) => _openNoteDetail(context, index),
      onSeeAll: () => _openAllRecords(context),
      onShareCard: () => _openShare(context),
      onOpenDecisions: journal != null || controller.journal != null
          ? () => _openDecisionLog(context)
          : null,
      onTabTap: (index) {
        // 「沉淀」= 回看：时间线 + 日历 + 洞察 + 卡片墙都在全部记录页里
        if (index == 1) {
          _openAllRecords(context);
        } else if (index == 2) {
          // 「我」Tab：统计概览 + 决策日志 / 标签管理 / 设置 / 备份
          _openSettings(context);
        }
      },
    );
  }
}

/// 演示用底部弹层：切换今日三态
class _PhaseSheet extends StatelessWidget {
  const _PhaseSheet({required this.controller});

  final TodayController controller;

  List<(TodayPhase, String, String)> _items() => [
    (
      TodayPhase.intraday,
      l10n('盘中'),
      l10n('09:30–15:00 · 体感条 + 手痒大按钮 + 今日记录流'),
    ),
    (
      TodayPhase.afterClose,
      l10n('收盘后 · 未复盘'),
      l10n('复盘 CTA + 今日记录流，不写也行'),
    ),
    (TodayPhase.reviewed, l10n('已复盘'), l10n('今日盘后卡 + 修改 / 分享')),
  ];

  @override
  Widget build(BuildContext context) {
    final current = controller.phase;
    return Container(
      padding: EdgeInsets.fromLTRB(
        22,
        10,
        22,
        MediaQuery.paddingOf(context).bottom + 22,
      ),
      decoration: const BoxDecoration(
        color: Paper.sheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 40,
            offset: Offset(0, -12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD8CFC0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n('切换今日状态'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: Paper.ink,
                  ),
                ),
              ),
              Text(
                l10n('演示 · 长按日期也能打开'),
                style: TextStyle(fontSize: 11, color: Paper.ink3),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n('演示入口 · 用于切换今日状态，日常使用会自动随时间切换。'),
            style: TextStyle(fontSize: 11.5, color: Paper.muted),
          ),
          const SizedBox(height: 14),
          for (final (phase, title, caption) in _items())
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PhaseOption(
                title: title,
                caption: caption,
                selected: current == phase,
                onTap: () {
                  Navigator.of(context).pop();
                  HapticFeedback.selectionClick();
                  controller.setPhase(phase);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _PhaseOption extends StatelessWidget {
  const _PhaseOption({
    required this.title,
    required this.caption,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF1EADB) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Paper.ink : Paper.outline,
            width: selected ? 1.2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? Paper.ink : Colors.transparent,
                border: Border.all(color: Paper.ink, width: 1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: Paper.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    caption,
                    style: const TextStyle(fontSize: 11, color: Paper.muted),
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
