import BlackBox
import BlackBoxFirebaseCrashlytics

// Code of the README. It is compiled here to notice when an API change breaks it, and is never run.

private func setUp() {
    BlackBox.instance = BlackBox(
        loggers: BlackBox.defaultLoggers + [
            CrashlyticsLogger(
                messagesLogLevels: .allCases,
                errorsLogLevels: [.error]
            )
        ]
    )
}

private enum MenuError: Error {
    case emptyCategory
}

private func logError() {
    BlackBox.log(MenuError.emptyCategory)
}
