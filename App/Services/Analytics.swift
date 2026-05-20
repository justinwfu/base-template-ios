import Foundation
import PostHog

/// Thin wrapper around PostHog. Use `Analytics.shared.capture(_:properties:)`.
///
/// PostHog config is read from Info.plist:
/// - POSTHOG_API_KEY
/// - POSTHOG_HOST (e.g. https://us.i.posthog.com)
enum Analytics {
    static let shared = AnalyticsClient()

    static func start() {
        shared.start()
    }
}

final class AnalyticsClient {
    private var started = false

    fileprivate init() {}

    func start() {
        guard !started else { return }
        guard
            let apiKey = Bundle.main.object(forInfoDictionaryKey: "POSTHOG_API_KEY") as? String,
            !apiKey.isEmpty,
            !apiKey.hasPrefix("phc_xxxx")
        else {
            print("[Analytics] POSTHOG_API_KEY missing or placeholder — analytics disabled")
            return
        }

        let host = (Bundle.main.object(forInfoDictionaryKey: "POSTHOG_HOST") as? String)
            ?? "https://us.i.posthog.com"

        let config = PostHogConfig(apiKey: apiKey, host: host)
        config.captureApplicationLifecycleEvents = true
        config.captureScreenViews = false
        PostHogSDK.shared.setup(config)
        started = true
    }

    func capture(_ event: String, properties: [String: Any]? = nil) {
        guard started else { return }
        PostHogSDK.shared.capture(event, properties: properties)
    }

    func identify(_ distinctId: String, properties: [String: Any]? = nil) {
        guard started else { return }
        PostHogSDK.shared.identify(distinctId, userProperties: properties)
    }

    func reset() {
        guard started else { return }
        PostHogSDK.shared.reset()
    }
}
