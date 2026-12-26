import '../l10n/app_locale.dart';

const _weekdaysZh = ['一', '二', '三', '四', '五', '六', '日'];
const _monthsEn = [
  '',
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// 周一 / Mon
String weekdayLabel(DateTime date) =>
    translate('周${_weekdaysZh[date.weekday - 1]}');

/// 12 月 16 日 · 周三 / Dec 16 · Wed
String fullDateLabel(DateTime date) => activeLocale.languageCode == 'en'
    ? '${_monthsEn[date.month]} ${date.day} · ${weekdayLabel(date)}'
    : '${date.month} 月 ${date.day} 日 · ${weekdayLabel(date)}';

/// 12 月 16 日 / Dec 16
String monthDayLabel(DateTime date) => activeLocale.languageCode == 'en'
    ? '${_monthsEn[date.month]} ${date.day}'
    : '${date.month} 月 ${date.day} 日';

/// 2026 年 12 月 / Dec 2026
String yearMonthLabel(DateTime date) => activeLocale.languageCode == 'en'
    ? '${_monthsEn[date.month]} ${date.year}'
    : '${date.year} 年 ${date.month} 月';

/// 12.16（盘后卡上的大日期）
String shortDate(DateTime date) => '${_two(date.month)}.${_two(date.day)}';

String _two(int value) => value.toString().padLeft(2, '0');

/// 数据库按天归档用的键：yyyy-MM-dd
String dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${_two(date.month)}-${_two(date.day)}';

/// 盘中记录的时间戳：HH:mm
String clockLabel(DateTime time) => '${_two(time.hour)}:${_two(time.minute)}';
