import 'package:flutter/services.dart';

/// 系统评分请求（PRD §14.5）：完成一次完整复盘并生成盘后卡后弹一次。
///
/// iOS 侧用 `SKStoreReviewController.requestReview(in:)`，由系统决定能不能弹、一年弹几次；
/// 这里只负责在合适的时机发一次请求，异常静默忽略，绝不打断封存流程。
abstract class ReviewPrompter {
  const ReviewPrompter();

  Future<void> requestReview();
}

class MethodChannelReviewPrompter implements ReviewPrompter {
  const MethodChannelReviewPrompter();

  static const String channelName = 'com.shoupan.review';

  @override
  Future<void> requestReview() {
    return const MethodChannel(channelName).invokeMethod<void>('request');
  }
}

/// 测试 / 走查用：记录调用次数，不弹系统面板。
class FakeReviewPrompter implements ReviewPrompter {
  FakeReviewPrompter();

  int calls = 0;

  @override
  Future<void> requestReview() async {
    calls++;
  }
}
