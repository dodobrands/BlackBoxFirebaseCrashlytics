import UIKit
import BlackBox
import BlackBoxFirebaseCrashlytics
import FirebaseCore

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()

        BlackBox.instance = BlackBox(
            loggers: BlackBox.defaultLoggers + [
                CrashlyticsLogger(
                    messagesLogLevels: [.info, .warning, .error],
                    errorsLogLevels: [.error]
                )
            ]
        )

        return true
    }
}
