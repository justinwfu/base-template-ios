import Foundation
import UIKit

/// Sends user feedback to a Cloudflare worker that creates a Linear issue.
///
/// Worker contract (POST JSON):
/// {
///   "message": "...",          // required
///   "screenshot_base64": "...",// optional, png
///   "app": "__PROJECT_NAME__",
///   "app_version": "...",
///   "build_number": "...",
///   "device": "iPhone15,2",
///   "os_version": "iOS 17.4",
///   "user_distinct_id": "..."  // optional, matches PostHog
/// }
///
/// Auth: bearer token from FEEDBACK_API_KEY (Info.plist).
enum FeedbackService {
    enum FeedbackError: Error {
        case notConfigured
        case badResponse(status: Int, body: String)
    }

    struct Submission {
        let message: String
        let screenshot: UIImage?
        let userDistinctId: String?
    }

    static func submit(_ submission: Submission) async throws {
        guard
            let urlString = Bundle.main.object(forInfoDictionaryKey: "FEEDBACK_WORKER_URL") as? String,
            let url = URL(string: urlString),
            let apiKey = Bundle.main.object(forInfoDictionaryKey: "FEEDBACK_API_KEY") as? String,
            !apiKey.hasPrefix("fb_live_xxxx")
        else {
            throw FeedbackError.notConfigured
        }

        var payload: [String: Any] = [
            "message": submission.message,
            "app": "__PROJECT_NAME__",
            "app_version": appVersion,
            "build_number": buildNumber,
            "device": deviceModel,
            "os_version": "iOS \(UIDevice.current.systemVersion)"
        ]
        if let userDistinctId = submission.userDistinctId {
            payload["user_distinct_id"] = userDistinctId
        }
        if let screenshot = submission.screenshot,
           let data = screenshot.pngData() {
            payload["screenshot_base64"] = data.base64EncodedString()
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            let body = String(data: data, encoding: .utf8) ?? ""
            throw FeedbackError.badResponse(status: status, body: body)
        }
    }

    private static var appVersion: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "0.0.0"
    }

    private static var buildNumber: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String) ?? "0"
    }

    private static var deviceModel: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let mirror = Mirror(reflecting: systemInfo.machine)
        return mirror.children.reduce("") { partial, child in
            guard let value = child.value as? Int8, value != 0 else { return partial }
            return partial + String(UnicodeScalar(UInt8(value)))
        }
    }
}
