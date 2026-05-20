import Foundation
import Sentry

/// Sentry initialization. Read DSN from Info.plist.
enum Monitoring {
    static func start() {
        guard
            let dsn = Bundle.main.object(forInfoDictionaryKey: "SENTRY_DSN") as? String,
            !dsn.isEmpty,
            !dsn.contains("xxxxxxxx")
        else {
            print("[Monitoring] SENTRY_DSN missing or placeholder — Sentry disabled")
            return
        }

        SentrySDK.start { options in
            options.dsn = dsn
            options.debug = false
            options.tracesSampleRate = 0.2
            options.profilesSampleRate = 0.2
            options.enableAutoPerformanceTracing = true
            options.attachScreenshot = true
            options.attachViewHierarchy = true
            #if DEBUG
            options.environment = "debug"
            #else
            options.environment = "release"
            #endif
        }
    }

    static func capture(_ error: Error) {
        SentrySDK.capture(error: error)
    }

    static func capture(message: String) {
        SentrySDK.capture(message: message)
    }
}
