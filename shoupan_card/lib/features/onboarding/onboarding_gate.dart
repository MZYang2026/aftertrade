import '../../data/journal_repository.dart';
import '../../theme/pattern_assets.dart';

/// 首启引导的状态闸门（只落 `app_meta`，不新增数据库表）。
///
/// 第 4 屏选中的情绪先暂存在 `meta.pending_mood`，等当天第一次开复盘向导时
/// 预选到「今天，什么感觉？」——不会提前把当天判成「已复盘」。
abstract class OnboardingGate {
  const OnboardingGate();

  Future<bool> shouldShow();

  Future<void> markDone({MoodPattern? mood});

  /// 取出并清掉引导里预选的情绪（只在首次新复盘时取一次）。
  Future<MoodPattern?> consumePendingMood();
}

class MetaOnboardingGate implements OnboardingGate {
  MetaOnboardingGate(this.repository);

  final JournalRepository repository;

  static const doneKey = 'meta.onboarding_done';
  static const pendingMoodKey = 'meta.pending_mood';

  @override
  Future<bool> shouldShow() async {
    final raw = await repository.readMeta(doneKey);
    return raw != '1';
  }

  @override
  Future<void> markDone({MoodPattern? mood}) async {
    await repository.writeMeta(doneKey, '1');
    await repository.writeMeta(
      pendingMoodKey,
      mood == null ? '' : '${mood.index}',
    );
  }

  @override
  Future<MoodPattern?> consumePendingMood() async {
    final raw = await repository.readMeta(pendingMoodKey);
    if (raw != null && raw.isNotEmpty) {
      await repository.writeMeta(pendingMoodKey, '');
      final index = int.tryParse(raw);
      if (index != null && index >= 0 && index < MoodPattern.values.length) {
        return MoodPattern.values[index];
      }
    }
    return null;
  }
}

/// 测试 / 走查用：内存态闸门。
class FakeOnboardingGate implements OnboardingGate {
  FakeOnboardingGate({this.show = true, this.pendingMood});

  bool show;
  MoodPattern? pendingMood;
  bool markedDone = false;
  int consumeCount = 0;

  @override
  Future<bool> shouldShow() async => show;

  @override
  Future<void> markDone({MoodPattern? mood}) async {
    markedDone = true;
    show = false;
    pendingMood = mood;
  }

  @override
  Future<MoodPattern?> consumePendingMood() async {
    consumeCount++;
    final mood = pendingMood;
    pendingMood = null;
    return mood;
  }
}
