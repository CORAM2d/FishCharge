import Foundation
import UserNotifications

final class Notifier: NSObject, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()
    private var limitSent = false
    private var lowSent = false
    private var halfSent = false
    private var strings = Strings.en
    var onEnableLowPower: (() -> Void)?
    var onCopy: ((String) -> Void)?     // копия текста для Telegram
    var onOpenQuestion: (() -> Void)?
    var onOpenUpdate: (() -> Void)?

    func start(denied: @escaping () -> Void) {
        center.delegate = self
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            if !granted { DispatchQueue.main.async { denied() } }
        }
    }

    /// Язык уведомлений и их кнопок.
    func setStrings(_ s: Strings) {
        strings = s
        let yes = UNNotificationAction(identifier: "lpm_yes", title: s.halfYes)
        let no = UNNotificationAction(identifier: "lpm_no", title: s.no)
        center.setNotificationCategories([
            UNNotificationCategory(identifier: "half", actions: [yes, no], intentIdentifiers: [])
        ])
    }

    func check(_ b: BatteryState, config: Config, notifyLimit: Bool, notifyLow: Bool, low: Int, adapterHold: Bool, nativeHold: Bool, askAtHalf: Bool) {
        // В режиме адаптера на лимите macOS может считать кабель отключённым.
        let plugged = b.pluggedIn || adapterHold
        let limit = config.fullActive ? 100 : config.limit
        // Каждое уведомление приходит один раз за цикл. macOS может остановиться в паре процентов от лимита.
        if plugged && b.percent >= limit - (nativeHold ? 2 : 0) {
            if !limitSent && notifyLimit {
                send("limit", strings.limitReached, strings.limitReachedBody(b.percent, limit))
            }
            limitSent = true
        } else if !plugged || b.percent <= limit - config.resumeGap {
            limitSent = false
        }

        // Вопрос задаётся один раз за разряд, когда заряд доходит до 50%.
        if !b.onAC && !adapterHold && b.percent <= 50 && b.percent > 40 {
            if !halfSent && askAtHalf && !ProcessInfo.processInfo.isLowPowerModeEnabled {
                send("half", strings.charge(b.percent), strings.halfBody, category: "half", copy: strings.askTitle)
            }
            halfSent = true
        } else if b.charging || b.percent > 52 {
            halfSent = false
        }

        if !b.onAC && b.percent <= low {
            if !lowSent && notifyLow {
                send("low", strings.lowTitle(b.percent), strings.lowBody)
            }
            lowSent = true
        } else if b.charging || b.percent > low + 2 {
            lowSent = false
        }
    }

    /// reason объясняет, почему версия не установилась сама. Без него нужен пароль.
    func updateReady(_ version: String, reason: String? = nil) {
        send("update", strings.updateReady(version), reason ?? strings.updateReadyBody, category: "update", copy: reason ?? "")
    }

    func updateDone(_ version: String) {
        send("updated", strings.updateDone(version), "")
    }

    private func send(_ id: String, _ title: String, _ body: String, category: String = "", copy: String? = nil) {
        // В копии нет призывов нажать на уведомление: в Telegram это не сработает.
        onCopy?([title, copy ?? body].filter { !$0.isEmpty }.joined(separator: "\n"))
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = category
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: nil))
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler done: @escaping () -> Void) {
        let action = response.actionIdentifier
        let category = response.notification.request.content.categoryIdentifier
        DispatchQueue.main.async {
            if action == "lpm_yes" { self.onEnableLowPower?() }
            else if category == "half" && action == UNNotificationDefaultActionIdentifier { self.onOpenQuestion?() }
            else if category == "update" && action == UNNotificationDefaultActionIdentifier { self.onOpenUpdate?() }
            done()
        }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler done: @escaping (UNNotificationPresentationOptions) -> Void) {
        done([.banner, .sound])
    }
}
