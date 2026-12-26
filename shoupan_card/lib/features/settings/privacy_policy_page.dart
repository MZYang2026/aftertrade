import 'package:flutter/material.dart';

import '../../theme/tokens.dart';
import '../../l10n/app_locale.dart';

/// 打开 App 内静态隐私政策页（PRD §14.4）：与 App Store 隐私声明一致。
Future<void> showPrivacyPolicyPage(BuildContext context) {
  return Navigator.of(
    context,
  ).push<void>(MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()));
}

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  List<({String title, String body})> _blocks() => [
    (
      title: l10n('一句话'),
      body:
          l10n('盘后不收集、不上传、不分析你的任何数据。没有账号，没有网络请求，没有第三方统计或广告 SDK。v1 全部功能免费。'),
    ),
    (
      title: l10n('数据存在哪里'),
      body:
          l10n('所有记录、复盘、盘后设置与决策日志都保存在本机 App 文档目录的 SQLite 数据库里，只在这台设备上运行。系统 iCloud 备份会按 iOS 默认机制一并托管；你也可以在「我 › 设置」里手动导出 JSON 备份、导入或清空全部数据。'),
    ),
    (
      title: l10n('会用到哪些系统权限'),
      body:
          l10n('· 照片：只有在你主动选一张截图当封面、或点「存到相册」时才会访问；存图只写不读相册。\n· 麦克风 / 语音识别：只有按住话筒键说话时启用，且强制设备端离线识别，音频不保存、不上传。\n· 通知：只有在你打开收盘提醒 / 睡前回顾时安排本机每日提醒，可随时关闭。'),
    ),
    (
      title: l10n('分享与评分'),
      body:
          l10n('点「分享给朋友」时，由 iOS 系统分享面板接管你主动选择的图片；App 不会自动发送任何内容。完成一次完整复盘后可能弹一次系统评分请求，该请求由系统提供，App 不读取你的评分或账号信息。'),
    ),
    (
      title: l10n('关于行情与投资建议'),
      body:
          l10n('盘后不接入行情、不计算盈亏、不提供投资建议，也不推荐任何标的。它只是一件帮你记下交易情绪与纪律的个人日记。'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      key: const ValueKey('privacy-policy-page'),
      backgroundColor: Paper.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 22, 6),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: l10n('返回'),
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.chevron_left_rounded,
                          size: 26,
                          color: Paper.ink,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(l10n('隐私政策'), style: AppText.serif(17, letterSpacing: 2)),
                  const Spacer(),
                  const SizedBox(width: 42),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                key: const ValueKey('privacy-policy-list'),
                padding: EdgeInsets.fromLTRB(24, 18, 24, bottom + 28),
                children: [
                  Text(
                    l10n('数据只留在这台设备上。'),
                    style: AppText.serif(25, height: 1.4, letterSpacing: .8),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n('更新于 2026 年 12 月 · 适用于 v1.0'),
                    style: TextStyle(fontSize: 11.5, color: Paper.ink3),
                  ),
                  const SizedBox(height: 24),
                  for (final block in _blocks()) ...[
                    Text(
                      block.title,
                      style: AppText.serif(15.5, letterSpacing: .6),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      block.body,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.75,
                        color: Paper.sub,
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
