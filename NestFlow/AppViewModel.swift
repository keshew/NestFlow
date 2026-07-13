import SwiftUI
import UserNotifications
import Combine

final class AppViewModel: ObservableObject {

    // MARK: - Theme
    @AppStorage("nf_theme")          var themeRaw: String = "system"
    @AppStorage("nf_tempUnit")       var temperatureUnit: String = "Celsius"
    @AppStorage("nf_language")       var language: String = "English"
    @AppStorage("nf_backupEnabled")  var backupEnabled: Bool = false

    // MARK: - Notification prefs
    @AppStorage("nf_notif_daily")    var notifDailyEnabled: Bool = true
    @AppStorage("nf_notif_health")   var notifHealthEnabled: Bool = true
    @AppStorage("nf_notif_stock")    var notifStockEnabled: Bool = false
    @AppStorage("nf_notif_hour")     var notifHour: Int = 7

    // MARK: - Onboarding
    @AppStorage("nf_onboardingDone") var onboardingDone: Bool = false

    // MARK: - Active Tab
    @Published var activeTab: Int = 0

    var colorScheme: ColorScheme? {
        switch themeRaw {
        case "light":  return .light
        case "dark":   return .dark
        default:       return nil
        }
    }

    // MARK: - Notifications
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    func scheduleNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        if notifDailyEnabled {
            let content = UNMutableNotificationContent()
            content.title = "Morning Farm Check"
            content.body  = "Good morning! Time to log today's production."
            content.sound = .default
            var comps = DateComponents(); comps.hour = notifHour; comps.minute = 0
            let trigger  = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            let req      = UNNotificationRequest(identifier: "nf_daily", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
        }

        if notifHealthEnabled {
            let content = UNMutableNotificationContent()
            content.title = "Health Check Reminder"
            content.body  = "Don't forget to check on your flock today."
            content.sound = .default
            var comps = DateComponents(); comps.hour = 10; comps.minute = 0
            let trigger  = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            let req      = UNNotificationRequest(identifier: "nf_health", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
        }

        if notifStockEnabled {
            let content = UNMutableNotificationContent()
            content.title = "Stock Alert"
            content.body  = "Review your storage levels today."
            content.sound = .default
            var comps = DateComponents(); comps.hour = 18; comps.minute = 0
            let trigger  = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            let req      = UNNotificationRequest(identifier: "nf_stock", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
        }
    }
}
