import 'package:flutter/services.dart';

import '../../l10n/app_locale.dart';
import 'decision_models.dart';

/// 本机每日提醒调度（PRD §5.6）。
///
/// iOS 侧用 `UNUserNotificationCenter` 的本地日历触发器，不联网、不接推送服务；
/// 授权弹窗只在用户主动修改提醒设置或完成第一次复盘后出现，不打断首启引导。
abstract class ReminderScheduler {
  const ReminderScheduler();

  /// 同步当前设置；返回系统是否允许通知（用户拒绝时返回 false，不影响设置保存）。
  Future<bool> sync(AppSettings settings);
}

class MethodChannelReminderScheduler implements ReminderScheduler {
  const MethodChannelReminderScheduler();

  static const String channelName = 'com.shoupan.notifications';
  static const String nightTime = '21:30';

  @override
  Future<bool> sync(AppSettings settings) async {
        final granted = await const MethodChannel(channelName)
            .invokeMethod<bool>('sync', {
              'closeEnabled': settings.closeReminder,
              'closeTime': settings.closeReminderTime,
              'nightEnabled': settings.nightReminder,
              'nightTime': nightTime,
              'closeTitle': l10n('收盘了'),
              'closeBody': l10n('花五分钟，把今天合上吧。'),
              'nightTitle': l10n('睡前回顾'),
              'nightBody': l10n('今天记下来了吗？一句话也算。'),
            });
    return granted ?? true;
  }
}

/// 测试 / 走查用：记录最后一次同步的设置，不弹系统授权。
class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.granted = true});

  final bool granted;
  int calls = 0;
  AppSettings? last;

  @override
  Future<bool> sync(AppSettings settings) async {
    calls++;
    last = settings;
    return granted;
  }
}
