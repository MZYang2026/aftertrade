import Flutter
import UIKit
import Speech
import AVFoundation
import StoreKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  /// 端侧语音转文字（按住说话）：只在本机识别，音频不上传、不联网。
  private let speechChannelName = "com.shoupan.speech"
  /// 系统评分请求（完成一次完整复盘并生成卡片后）
  private let reviewChannelName = "com.shoupan.review"
  /// 本地通知（收盘提醒 / 睡前回顾）：纯本机定时，无推送服务
  private let notificationChannelName = "com.shoupan.notifications"
  private var recognizer: SFSpeechRecognizer?
  private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
  private var recognitionTask: SFSpeechRecognitionTask?
  private let audioEngine = AVAudioEngine()
  private var transcript = ""
  private var active = false

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: speechChannelName,
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        guard let self = self else {
          result(nil)
          return
        }
        switch call.method {
        case "start":
          let args = call.arguments as? [String: Any]
          let localeId = args?["locale"] as? String ?? "zh-CN"
          self.start(locale: localeId) { message in
            if let message = message {
              result(FlutterError(code: "SPEECH_START", message: message, details: nil))
            } else {
              result(nil)
            }
          }
        case "stop":
          self.stop { text, message in
            if let message = message {
              result(FlutterError(code: "SPEECH_STOP", message: message, details: nil))
            } else {
              result(text)
            }
          }
        case "cancel":
          self.cancel()
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
      let reviewChannel = FlutterMethodChannel(
        name: reviewChannelName,
        binaryMessenger: controller.binaryMessenger
      )
      reviewChannel.setMethodCallHandler { call, result in
        switch call.method {
        case "request":
          if #available(iOS 14.0, *) {
            if let scene = UIApplication.shared.connectedScenes
              .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
              SKStoreReviewController.requestReview(in: scene)
            }
          } else {
            SKStoreReviewController.requestReview()
          }
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }

      let notificationChannel = FlutterMethodChannel(
        name: notificationChannelName,
        binaryMessenger: controller.binaryMessenger
      )
      notificationChannel.setMethodCallHandler { call, result in
        switch call.method {
        case "sync":
          self.syncReminders(call.arguments as? [String: Any]) { granted in
            result(granted)
          }
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // MARK: - 本地通知

  /// 按设置同步每日重复提醒；两个开关都关时清空所有待发通知。
  /// 只写本机 UNUserNotificationCenter，不联网、不申请推送凭证。
  private func syncReminders(
    _ args: [String: Any]?,
    completion: @escaping (Bool) -> Void
  ) {
    let center = UNUserNotificationCenter.current()
    let closeEnabled = args?["closeEnabled"] as? Bool ?? false
    let nightEnabled = args?["nightEnabled"] as? Bool ?? false
    let closeTime = args?["closeTime"] as? String ?? "15:00"
    let nightTime = args?["nightTime"] as? String ?? "21:30"
    let closeTitle = args?["closeTitle"] as? String ?? "收盘了"
    let closeBody = args?["closeBody"] as? String ?? "花五分钟，把今天合上吧。"
    let nightTitle = args?["nightTitle"] as? String ?? "睡前回顾"
    let nightBody = args?["nightBody"] as? String ?? "今天记下来了吗？一句话也算。"

    center.removePendingNotificationRequests(
      withIdentifiers: ["shoupan.close", "shoupan.night"]
    )
    guard closeEnabled || nightEnabled else {
      completion(true)
      return
    }

    center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
      guard granted else {
        completion(false)
        return
      }
      var requests: [UNNotificationRequest] = []
      if closeEnabled, let date = Self.dateComponents(closeTime) {
        requests.append(
          Self.makeRequest(
            id: "shoupan.close",
            title: closeTitle,
            body: closeBody,
            at: date
          )
        )
      }
      if nightEnabled, let date = Self.dateComponents(nightTime) {
        requests.append(
          Self.makeRequest(
            id: "shoupan.night",
            title: nightTitle,
            body: nightBody,
            at: date
          )
        )
      }
      for request in requests {
        center.add(request) { error in
          if let error = error {
            print("盘后：本地通知添加失败 \(error.localizedDescription)")
          }
        }
      }
      completion(true)
    }
  }

  private static func dateComponents(_ time: String) -> DateComponents? {
    let parts = time.split(separator: ":")
    guard parts.count == 2,
          let hour = Int(parts[0]),
          let minute = Int(parts[1]) else { return nil }
    var date = DateComponents()
    date.hour = hour
    date.minute = minute
    return date
  }

  private static func makeRequest(
    id: String,
    title: String,
    body: String,
    at date: DateComponents
  ) -> UNNotificationRequest {
    let content = UNMutableNotificationContent()
    content.title = title
    content.body = body
    content.sound = .default
    let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
    return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
  }

  // MARK: - 语音识别

  /// 先要语音识别授权，再要麦克风授权；都给了才开录音。
  /// [localeId] 随 App 界面语言切换（zh-CN / en-US），只做端侧识别。
  private func start(locale: String, _ completion: @escaping (String?) -> Void) {
    let isZh = !locale.hasPrefix("en")
    SFSpeechRecognizer.requestAuthorization { status in
      guard status == .authorized else {
        completion(isZh ? "需要「语音识别」权限才能按住说话" : "Speech Recognition permission is required to hold and speak")
        return
      }
      AVAudioSession.sharedInstance().requestRecordPermission { granted in
        guard granted else {
          completion(isZh ? "需要「麦克风」权限才能按住说话" : "Microphone permission is required to hold and speak")
          return
        }
        DispatchQueue.main.async {
          self.begin(locale: locale, completion)
        }
      }
    }
  }

  private func begin(locale: String, _ completion: @escaping (String?) -> Void) {
    cleanup()
    let isZh = !locale.hasPrefix("en")

    guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: locale)),
          recognizer.isAvailable else {
      completion(isZh ? "这台设备当前不支持中文语音识别" : "Speech recognition for this language is not available on this device")
      return
    }
    // 关键：只准端侧识别。模拟器 / 未下载离线包的设备会明确失败，不偷偷联网。
    guard recognizer.supportsOnDeviceRecognition else {
      completion(isZh
        ? "这台设备不支持端侧识别（需真机并下载中文离线包）"
        : "On-device recognition is not available (requires a physical device and the offline language pack)")
      return
    }
    // requiresOnDeviceRecognition 属于 SFSpeechRecognitionRequest，见下方 request
    self.recognizer = recognizer

    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.record, mode: .measurement, options: [.duckOthers])
      try session.setActive(true, options: .notifyOthersOnDeactivation)
    } catch {
      cleanup()
      completion((isZh ? "麦克风启动失败：" : "Failed to start microphone: ") + error.localizedDescription)
      return
    }

    let request = SFSpeechAudioBufferRecognitionRequest()
    request.requiresOnDeviceRecognition = true
    request.shouldReportPartialResults = true
    self.recognitionRequest = request

    transcript = ""
    active = true
    let inputNode = audioEngine.inputNode
    recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, _ in
      guard let self = self, self.active else { return }
      if let result = result {
        self.transcript = result.bestTranscription.formattedString
      }
    }

    let format = inputNode.outputFormat(forBus: 0)
    inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
      request.append(buffer)
    }
    audioEngine.prepare()
    do {
      try audioEngine.start()
      completion(nil)
    } catch {
      cleanup()
      completion((isZh ? "录音启动失败：" : "Failed to start recording: ") + error.localizedDescription)
    }
  }

  /// 松手：停录音，给识别引擎一点时间吐出最终文本。
  private func stop(_ completion: @escaping (String?, String?) -> Void) {
    guard recognitionRequest != nil else {
      completion(nil, nil)
      return
    }
    active = false
    if audioEngine.isRunning {
      audioEngine.stop()
      audioEngine.inputNode.removeTap(onBus: 0)
    }
    recognitionRequest?.endAudio()
    let finishedTask = recognitionTask
    recognitionTask = nil
    recognitionRequest = nil

    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
      guard let self = self else { return }
      finishedTask?.cancel()
      self.deactivateSession()
      let text = self.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
      self.recognizer = nil
      completion(text.isEmpty ? nil : text, nil)
    }
  }

  private func cancel() {
    cleanup()
    deactivateSession()
  }

  private func cleanup() {
    active = false
    if audioEngine.isRunning {
      audioEngine.stop()
      audioEngine.inputNode.removeTap(onBus: 0)
    }
    recognitionRequest?.endAudio()
    recognitionTask?.cancel()
    recognitionRequest = nil
    recognitionTask = nil
    recognizer = nil
  }

  private func deactivateSession() {
    do {
      try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    } catch {
      // 停会话失败不影响已识别的文字
    }
  }
}
