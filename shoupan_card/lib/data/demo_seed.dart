import '../features/today/today_controller.dart';
import '../features/today/today_models.dart';
import '../theme/pattern_assets.dart';
import 'journal_repository.dart';

/// 首次启动写入的一份演示数据：今天（盘中）+ 过去 6 天（都已封存复盘）
///
/// 过去 6 天各带一份记录与复盘（情绪 5 档都出现），给「全部记录」时间线
/// 与复盘卡片墙做演示；之后一律从本地库读回，不再补写。
class DemoSeed {
  const DemoSeed({required this.today, required this.history});

  /// 今天：盘中，3 条记录，还没复盘
  final DaySnapshot today;

  /// 往日：从昨天往前 6 天（按日期倒序），每天一份已复盘快照
  final List<({DateTime date, DaySnapshot day})> history;
}

DemoSeed buildDemoSeed(DateTime today) {
  DateTime daysAgo(int n) => DateTime(today.year, today.month, today.day - n);

  return DemoSeed(
    today: DaySnapshot(
      phase: TodayPhase.intraday,
      feel: FeelPattern.crash,
      notes: TodayController.demoNotes,
    ),
    history: [
      // 昨天：完整复盘 · 躁动「追」，手痒两次（一次忍住、一次下单），破纪律
      (
        date: daysAgo(1),
        day: const DaySnapshot(
          phase: TodayPhase.reviewed,
          feel: FeelPattern.dip,
          notes: [
            TodayNote(
              time: '09:36',
              kind: NoteKind.urge,
              text: '高开想追，手都放键盘上了',
              tags: ['追高', 'FOMO'],
              ticker: '601318',
              acted: false,
            ),
            TodayNote(
              time: '10:48',
              kind: NoteKind.urge,
              text: '还是没忍住，追了一笔',
              tags: ['追高'],
              ticker: '601318',
              acted: true,
            ),
            TodayNote(
              time: '14:02',
              kind: NoteKind.hold,
              text: '想割，最后把软件关了',
              tags: ['按计划'],
            ),
          ],
          review: ReviewSummary(
            mood: MoodPattern.restless,
            word: '追',
            quote: '明天先等十分钟，再决定追不追。',
            records: 3,
            held: 2,
            discipline: '破',
            didRight: '动手前先记了一笔，知道自己为什么追',
            didWrong: '没等回落就追高，手比计划快',
            brokenRule: '急拉不追',
            tomorrow: '明天先等十分钟，再决定追不追',
            disciplineChoice: Discipline.broken,
            isFull: true,
            score: 5,
            note: '追的那一下很爽，收盘只剩懊恼。下次先记一笔，再决定。',
          ),
        ),
      ),
      // 前天：简版复盘 · 平静「等」，守住了
      (
        date: daysAgo(2),
        day: const DaySnapshot(
          phase: TodayPhase.reviewed,
          feel: FeelPattern.flat,
          notes: [
            TodayNote(
              time: '10:12',
              kind: NoteKind.thought,
              text: '跌成这样，是不是该抄底？',
              tags: ['抄底'],
              ticker: '000858',
            ),
            TodayNote(
              time: '13:45',
              kind: NoteKind.urge,
              text: '手痒，想加点',
              tags: ['抄底'],
            ),
            TodayNote(
              time: '14:20',
              kind: NoteKind.did,
              text: '按计划减了一成',
              tags: ['按计划'],
              ticker: '000858',
            ),
          ],
          review: ReviewSummary(
            mood: MoodPattern.still,
            word: '等',
            quote: '按计划走了。',
            records: 3,
            held: 1,
            discipline: '守',
            disciplineChoice: Discipline.kept,
            isFull: false,
          ),
        ),
      ),
      // 3 天前：完整复盘 · 轻松「稳」，小涨没追高
      (
        date: daysAgo(3),
        day: const DaySnapshot(
          phase: TodayPhase.reviewed,
          feel: FeelPattern.mildUp,
          notes: [
            TodayNote(
              time: '10:15',
              kind: NoteKind.urge,
              text: '高开想追，想了想没动',
              tags: ['追高'],
              acted: false,
            ),
            TodayNote(
              time: '14:10',
              kind: NoteKind.hold,
              text: '按计划拿着，没加也没减',
              tags: ['按计划'],
            ),
          ],
          review: ReviewSummary(
            mood: MoodPattern.ease,
            word: '稳',
            quote: '涨了也没加，按计划拿着。',
            records: 2,
            held: 2,
            discipline: '守',
            didRight: '没被高开冲昏头',
            tomorrow: '高开不追，等回落再看',
            disciplineChoice: Discipline.kept,
            isFull: true,
            score: 7,
          ),
        ),
      ),
      // 4 天前：完整复盘 · 上头「冲」，早盘急拉追高，破纪律
      (
        date: daysAgo(4),
        day: const DaySnapshot(
          phase: TodayPhase.reviewed,
          feel: FeelPattern.surge,
          notes: [
            TodayNote(
              time: '09:38',
              kind: NoteKind.urge,
              text: '早盘急拉，没忍住追了一笔',
              tags: ['追高', 'FOMO'],
              acted: true,
            ),
            TodayNote(
              time: '13:52',
              kind: NoteKind.did,
              text: '追进去的那笔，下午就回落了',
              tags: ['追高'],
            ),
          ],
          review: ReviewSummary(
            mood: MoodPattern.firedUp,
            word: '冲',
            quote: '早盘追高，下午就后悔。',
            records: 2,
            held: 0,
            discipline: '破',
            didRight: '动手前记了一笔，知道自己在追',
            didWrong: '急拉追高，追在情绪里',
            brokenRule: '急拉不追',
            tomorrow: '早盘急拉先看半小时',
            disciplineChoice: Discipline.broken,
            isFull: true,
            score: 3,
          ),
        ),
      ),
      // 5 天前：简版复盘 · 冷静「静」，大跌没割也没乱抄
      (
        date: daysAgo(5),
        day: const DaySnapshot(
          phase: TodayPhase.reviewed,
          feel: FeelPattern.crash,
          notes: [
            TodayNote(
              time: '09:41',
              kind: NoteKind.hold,
              text: '低开想割，最后把软件关了',
              tags: ['按计划'],
            ),
            TodayNote(
              time: '13:20',
              kind: NoteKind.urge,
              text: '手痒想抄底，没动',
              tags: ['抄底'],
              acted: false,
            ),
          ],
          review: ReviewSummary(
            mood: MoodPattern.calm,
            word: '静',
            quote: '大跌没慌，也没乱动。',
            records: 2,
            held: 2,
            discipline: '守',
            disciplineChoice: Discipline.kept,
            isFull: false,
          ),
        ),
      ),
      // 6 天前：简版复盘 · 轻松「看」，横盘一天没动手
      (
        date: daysAgo(6),
        day: const DaySnapshot(
          phase: TodayPhase.reviewed,
          feel: FeelPattern.flat,
          notes: [
            TodayNote(
              time: '10:30',
              kind: NoteKind.thought,
              text: '横盘一天，没什么好做的',
            ),
          ],
          review: ReviewSummary(
            mood: MoodPattern.ease,
            word: '看',
            quote: '横盘日，看了一天没动手。',
            records: 1,
            held: 0,
            discipline: '守',
            disciplineChoice: Discipline.kept,
            isFull: false,
          ),
        ),
      ),
    ],
  );
}
