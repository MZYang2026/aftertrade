import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// 每日一行：今日状态（三态 / 体感）+ 第 1–5 问封存后的复盘总结。
///
/// 列名与 PRD §6 的 `day_log` 对齐（表名 `day_log`）；相对路径只存
/// [coverPhoto]（App 文档目录下 `covers/cover_xxx.jpg`），取景存三列
/// [coverZoom] / [coverCx] / [coverCy]（默认 1 / 0.5 / 0.5）。
/// 盘中记录条数、忍住次数不落库，由 `note` 表按日期实时统计。
@DataClassName('DayLog')
class DayLogs extends Table {
  @override
  String get tableName => 'day_log';

  IntColumn get id => integer().autoIncrement()();

  /// yyyy-MM-dd，一天只有一行
  TextColumn get date => text().unique()();

  /// 今日三态：0 盘中 / 1 收盘后 / 2 已复盘
  IntColumn get phase => integer().withDefault(const Constant(0))();

  /// 今日体感：0 大跌 … 4 大涨；为空 = 没选
  IntColumn get feel => integer().nullable()();

  /// 当天情绪：0 冷静 … 4 上头；为空 = 还没复盘
  IntColumn get mood => integer().nullable()();

  /// 给今天的一个词（已按情绪兜底后的最终词）
  TextColumn get word => text().withDefault(const Constant(''))();

  TextColumn get didRight => text().withDefault(const Constant(''))();

  TextColumn get didWrong => text().withDefault(const Constant(''))();

  /// 纪律：0 守住了 / 1 一半 / 2 破了；为空 = 跳过
  IntColumn get discipline => integer().nullable()();

  /// 第 3 问（破了时）：破了哪一条
  TextColumn get brokenRule => text().withDefault(const Constant(''))();

  /// 第 4 问：明天如果再来一次，我会……
  TextColumn get tomorrow => text().withDefault(const Constant(''))();

  /// 第 5 问：贴一段话（最多 80 字；PRD 的 `extra_text`）
  TextColumn get extraText => text().withDefault(const Constant(''))();

  /// 第 5 问：给今天打个分（1–10）；为空 = 没打分
  IntColumn get score => integer().nullable()();

  /// 第 5 问：盘后卡封面截图的相对路径（`covers/cover_xxx.jpg`）；为空 = 没封面
  TextColumn get coverPhoto => text().nullable()();

  /// 封面取景：放大倍数（1–5，默认 1）
  RealColumn get coverZoom => real().withDefault(const Constant(1))();

  /// 封面取景：中心 x（0–1，默认 0.5）
  RealColumn get coverCx => real().withDefault(const Constant(.5))();

  /// 封面取景：中心 y（0–1，默认 0.5）
  RealColumn get coverCy => real().withDefault(const Constant(.5))();

  /// 完整复盘（第 1 问之外还答了内容）
  BoolColumn get isFull => boolean().withDefault(const Constant(false))();

  /// 「今天亏了吗」：1 是 / 0 否 / 空 = 没答或不适用。
  /// 只是复盘模板路由用的主观开关（仅体感为小跌/大跌时询问），
  /// 不记金额 / 收益率 / 连亏，也不进任何统计与分享卡（schema v4 新增）。
  IntColumn get lostToday => integer().nullable()();

  /// 亏钱日第 1 问：这笔亏在计划内还是计划外（1 计划内 / 0 计划外）
  IntColumn get lossInPlan => integer().nullable()();

  /// 亏钱日第 2 问：违背了哪一条
  TextColumn get lossRule => text().withDefault(const Constant(''))();

  /// 亏钱日第 3 问：明天还要做吗
  TextColumn get lossTomorrow => text().withDefault(const Constant(''))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();
}

/// 盘中记录（一对多，按 date 归属到某一天）
@DataClassName('Note')
class Notes extends Table {
  @override
  String get tableName => 'note';

  IntColumn get id => integer().autoIncrement()();

  /// yyyy-MM-dd
  TextColumn get date => text()();

  /// HH:mm
  TextColumn get time => text()();

  /// urge 手痒 / thought 念头 / did 做了 / hold 忍住
  TextColumn get kind => text()();

  /// 手痒之后的追问「真的下单了吗？」：1 下单了 / 0 没有（忍住了）/ 空 = 没答。
  /// 与 [kind] 分开存：`kind = urge` 保留「冲动」，`acted` 记「行动」（schema v2 新增）
  BoolColumn get acted => boolean().nullable()();

  /// 记录当时的情绪（0–4）；为空 = 没选
  IntColumn get mood => integer().nullable()();

  /// 记录正文（SQL 列名仍为 `text`；Dart 端叫 content 避开 Drift 的 `Table.text`）
  TextColumn get content => text().named('text')();

  /// 语音文件相对路径（后续接录音）
  TextColumn get audioPath => text().nullable()();

  /// 标签（JSON 数组；当前存标签名，接 `tag` 表后换成标签 id）
  TextColumn get tagIds => text().withDefault(const Constant('[]'))();

  /// 关联标的（如 600519 / BTC），可空
  TextColumn get ticker => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
}

/// 决策日志：只记为什么买、打算怎么卖，不显示盈亏
@DataClassName('Position')
class Positions extends Table {
  @override
  String get tableName => 'position';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get code => text()();

  TextColumn get name => text()();

  TextColumn get thesis => text().withDefault(const Constant(''))();

  TextColumn get planSell => text().withDefault(const Constant(''))();

  /// 资产类别（股票 / 基金·ETF / 债券·固收 / 黄金·大宗 / 外汇 / 加密资产 / 衍生品 / 其他）
  /// 与独立色标见 PRD §15.6；schema v3 新增
  TextColumn get assetClass => text().withDefault(const Constant('股票'))();

  /// 市场（中国内地 / 中国香港 / 美国 / 其他海外 / 全球），schema v3 新增
  TextColumn get market => text().withDefault(const Constant('中国内地'))();

  /// open 持有中 / closed 已了结
  TextColumn get status => text().withDefault(const Constant('open'))();

  RealColumn get qty => real().nullable()();

  RealColumn get cost => real().nullable()();

  DateTimeColumn get openedAt => dateTime()();

  DateTimeColumn get closedAt => dateTime().nullable()();

  TextColumn get closeNote => text().nullable()();
}

/// 关注池
@DataClassName('Watch')
class Watches extends Table {
  @override
  String get tableName => 'watch';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get code => text()();

  TextColumn get name => text()();

  TextColumn get thesis => text().withDefault(const Constant(''))();
}

/// 标签（内置 + 自定义）
@DataClassName('Tag')
class Tags extends Table {
  @override
  String get tableName => 'tag';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  /// emotion 情绪 / action 动作 / custom 自定义
  TextColumn get cat => text().withDefault(const Constant('custom'))();

  TextColumn get color => text().nullable()();

  BoolColumn get builtin => boolean().withDefault(const Constant(false))();
}

/// 提醒、锁、付费态、迁移版本等杂项
@DataClassName('AppMetaData')
class AppMeta extends Table {
  @override
  String get tableName => 'app_meta';

  TextColumn get key => text()();

  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [DayLogs, Notes, Positions, Watches, Tags, AppMeta])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// 生产入口：App 文档目录下的 `shoupan_card.sqlite`
  factory AppDatabase.open() =>
      AppDatabase(driftDatabase(name: 'shoupan_card'));

  /// v1：六张表一次建齐；v2：`note` 表补 `acted`（手痒后「真的下单了吗？」回答）；
  /// v3：`position` 表补 `assetClass` / `market`（决策日志资产类别与市场标签）；
  /// v4：`day_log` 表补 `lostToday` / `lossInPlan` / `lossRule` / `lossTomorrow`（亏钱日模板）
  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(notes, notes.acted);
      if (from < 3) {
        // 容错：真实老库六表齐全；测试里的裸库可能没建 position，跳过即可
        try {
          await m.addColumn(positions, positions.assetClass);
          await m.addColumn(positions, positions.market);
        } on Object {
          // 表不存在或无此列，忽略
        }
      }
      if (from < 4) {
        // 容错：裸库可能没建 day_log，跳过即可
        try {
          await m.addColumn(dayLogs, dayLogs.lostToday);
          await m.addColumn(dayLogs, dayLogs.lossInPlan);
          await m.addColumn(dayLogs, dayLogs.lossRule);
          await m.addColumn(dayLogs, dayLogs.lossTomorrow);
        } on Object {
          // 表不存在或无此列，忽略
        }
      }
    },
  );
}
