# BlackBoxFirebaseCrashlytics

[![Swift versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fdodobrands%2FBlackBoxFirebaseCrashlytics%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/dodobrands/BlackBoxFirebaseCrashlytics)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fdodobrands%2FBlackBoxFirebaseCrashlytics%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/dodobrands/BlackBoxFirebaseCrashlytics)

Sends logs and errors written with [BlackBox](https://github.com/dodobrands/BlackBox) to Firebase Crashlytics. BlackBox is a logging library that passes each log and measurement to the destinations you connect; this package is one of them.

Builds for iOS, macOS, Mac Catalyst, tvOS and watchOS. It also builds for visionOS, but is not tested there.

## Install

Requires iOS 15, Mac Catalyst 15, macOS 10.15, tvOS 15 or watchOS 7, and Xcode 26.2 or later. `withSpan` needs BlackBox 6.2, which requires Xcode 27.

1. [Add Crashlytics to your app](https://firebase.google.com/docs/crashlytics/ios/get-started), including `GoogleService-Info.plist` and the dSYM upload script.
2. In Xcode, choose File > Add Package Dependencies, enter `https://github.com/dodobrands/BlackBoxFirebaseCrashlytics` and add the `BlackBoxFirebaseCrashlytics` product to your app target.

In `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/dodobrands/BlackBoxFirebaseCrashlytics", from: "7.0.0")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            .product(name: "BlackBoxFirebaseCrashlytics", package: "BlackBoxFirebaseCrashlytics")
        ]
    )
]
```

## Set up

Your app calls `FirebaseApp.configure()` once at launch, in `application(_:didFinishLaunchingWithOptions:)` (on macOS and watchOS, in `applicationDidFinishLaunching`). In SwiftUI it is the same method, in the app delegate that [the Firebase guide](https://firebase.google.com/docs/ios/setup) has you create. If you followed the guide, the call is already there. Do not add another, a second call crashes the app. Set up BlackBox right after it:

```swift
BlackBox.instance = BlackBox(
    loggers: BlackBox.defaultLoggers + [
        CrashlyticsLogger(
            messagesLogLevels: .allCases,
            errorsLogLevels: [.error]
        )
    ]
)
```

The file needs `import BlackBox` and `import BlackBoxFirebaseCrashlytics`.

If you connect several loggers, put them all in this list: a new `BlackBox.instance` replaces the previous one.

`withSpan` and `BlackBox.log("Text")` use the `debug` level unless you set another. Without `.debug` in `messagesLogLevels` they are missing from the reports.

> [!IMPORTANT]
> Keep this order: `FirebaseApp.configure()`, then `BlackBox.instance`. Anything logged before both have run never reaches Crashlytics.

## Check that it works

Declare the error at file level, not inside a function:

```swift
enum MenuError: Error {
    case emptyCategory
}

BlackBox.log(MenuError.emptyCategory)
```

Run the app, then launch it again: Crashlytics sends non-fatal errors on the next launch. The error appears in the Firebase console under Crashlytics.

## What is sent

| In BlackBox | In Crashlytics |
| --- | --- |
| `BlackBox.log(error)` with a level from `errorsLogLevels` | Non-fatal error |
| Any log, error or measurement with a level from `messagesLogLevels` | Log message attached to crashes and non-fatal errors |

The two filters are independent. `BlackBox.log("Text", level: .error)` is a message, so it never creates a non-fatal error.

To send measurements to Firebase Performance, use [BlackBoxFirebasePerformance](https://github.com/dodobrands/BlackBoxFirebasePerformance).

## Before you ship

- **Give errors fixed codes and domains.** Crashlytics groups non-fatal errors by domain and code. Swift numbers enum cases itself, and editing the enum can change the numbers and mix up the groups. The domain of a `private` error changes on each launch, so each launch can create a new group. See [Logging Errors](https://dodobrands.github.io/BlackBox/documentation/blackbox/loggingerrors).
- **Lower the level of expected errors** with [`BBLogLevelProvider`](https://dodobrands.github.io/BlackBox/documentation/blackbox/loggingerrors#Change-the-level), so that `errorsLogLevels: [.error]` skips them. Crashlytics keeps only the last eight non-fatal errors of a session, and frequent ones push out the rest.
- **Do not log personal data.** Messages, `userInfo` and the source file, function and line leave the device. So do the domain, code and `userInfo` of each recorded `NSError`: in a network error it can contain the URL with its query. What Firebase collects itself is described in its [privacy documentation](https://firebase.google.com/docs/ios/app-store-data-collection).

Crashlytics has [other limits](https://firebase.google.com/docs/crashlytics/ios/customize-crash-reports), such as the size of the attached log.

[Documentation](https://dodobrands.github.io/BlackBoxFirebaseCrashlytics/documentation/blackboxfirebasecrashlytics)
