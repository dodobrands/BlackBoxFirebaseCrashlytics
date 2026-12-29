import UIKit
import BlackBox
import BlackBoxFirebaseCrashlytics
import FirebaseCore

enum MenuError: Error {
    case emptyCategory
}

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()

        BlackBox.instance = BlackBox(
            loggers: BlackBox.defaultLoggers + [
                CrashlyticsLogger(
                    messagesLogLevels: .allCases,
                    errorsLogLevels: [.error]
                )
            ]
        )

        BlackBox.log(MenuError.emptyCategory)

        return true
    }
}
