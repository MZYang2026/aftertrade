import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../l10n/app_locale.dart';

/// 语音转文字：按住说话，松手把识别到的文字交给调用方。
///
/// 只用设备端识别，不上传音频、不联网。iOS 走原生 `SFSpeechRecognizer`
/// （MethodChannel `com.shoupan.speech`）；测试 / 走查注入 [FakeSpeechTranscriber]。
///
/// 生命周期：`start()` → （用户说话）→ `stop()` 返回识别文字；
/// 中途取消走 `cancel()`，不返回文字。
abstract class SpeechTranscriber {
  /// 不支持端侧识别 / 没给权限时抛 [SpeechException]，调用方据此提示。
  Future<void> start();

  /// 松手：结束录音，返回识别到的文字（可能为空 / null）。
  Future<String?> stop();

  /// 取消（弹层被关掉、页面离开等）。
  Future<void> cancel();
}

/// 端侧识别不可用 / 被拒绝 / 出错。message 直接展示给用户。
class SpeechException implements Exception {
  const SpeechException(this.message);

  final String message;

  @override
  String toString() => 'SpeechException: $message';
}

/// iOS 原生端侧识别（AppDelegate.swift 里注册同名 channel）。
class MethodChannelSpeechTranscriber implements SpeechTranscriber {
  static const MethodChannel _channel = MethodChannel('com.shoupan.speech');

  @override
  Future<void> start() async {
    try {
      await _channel.invokeMethod<void>('start', {
        'locale': activeLocale.languageCode == 'en' ? 'en-US' : 'zh-CN',
      });
    } on PlatformException catch (error) {
      throw SpeechException(_messageOf(error));
    } on MissingPluginException {
      throw SpeechException(l10n('这台设备暂不支持语音转文字'));
    }
  }

  @override
  Future<String?> stop() async {
    try {
      final text = await _channel.invokeMethod<String>('stop');
      final clean = text?.trim() ?? '';
      return clean.isEmpty ? null : clean;
    } on PlatformException catch (error) {
      throw SpeechException(_messageOf(error));
    } on MissingPluginException {
      throw SpeechException(l10n('这台设备暂不支持语音转文字'));
    }
  }

  @override
  Future<void> cancel() async {
    try {
      await _channel.invokeMethod<void>('cancel');
    } on PlatformException catch (error) {
      debugPrint('盘后：取消语音识别失败（${_messageOf(error)}）');
    } on MissingPluginException {
      // 没插件时本来就没在录音，忽略
    }
  }

  static String _messageOf(PlatformException error) {
    final message = error.message?.toString().trim() ?? '';
    return message.isEmpty ? l10n('语音识别失败了，再试一次') : message;
  }
}

/// 测试 / 走查用：按住时记状态，松手返回预设文字。
class FakeSpeechTranscriber implements SpeechTranscriber {
  FakeSpeechTranscriber({this.result, this.error});

  /// 松手时返回的文字；null 表示没听清
  final String? result;

  /// start() 时抛出的异常（模拟权限不足 / 设备不支持）
  final Object? error;

  bool get listening => _listening;
  bool _listening = false;

  int get startCount => _startCount;
  int _startCount = 0;

  int get stopCount => _stopCount;
  int _stopCount = 0;

  int get cancelCount => _cancelCount;
  int _cancelCount = 0;

  @override
  Future<void> start() async {
    _startCount++;
    if (error != null) throw error!;
    _listening = true;
  }

  @override
  Future<String?> stop() async {
    _stopCount++;
    _listening = false;
    return result;
  }

  @override
  Future<void> cancel() async {
    _cancelCount++;
    _listening = false;
  }
}
