import SwiftUI

struct FeedbackView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var message = ""
    @State private var includeScreenshot = false
    @State private var screenshot: UIImage?
    @State private var sending = false
    @State private var errorMessage: String?
    @State private var sentConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section("What's on your mind?") {
                    TextEditor(text: $message)
                        .frame(minHeight: 120)
                }

                Section {
                    Toggle("Attach screenshot of current screen", isOn: $includeScreenshot)
                        .onChange(of: includeScreenshot) { _, newValue in
                            if newValue { screenshot = captureScreenshot() }
                            else { screenshot = nil }
                        }
                    if let shot = screenshot {
                        Image(uiImage: shot)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .cornerRadius(8)
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") {
                        Task { await send() }
                    }
                    .disabled(message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || sending)
                }
            }
            .overlay {
                if sending {
                    ProgressView().controlSize(.large)
                }
            }
            .alert("Thanks!", isPresented: $sentConfirmation) {
                Button("OK") { dismiss() }
            } message: {
                Text("Your feedback has been sent.")
            }
        }
    }

    private func send() async {
        sending = true
        errorMessage = nil
        defer { sending = false }
        do {
            let submission = FeedbackService.Submission(
                message: message,
                screenshot: screenshot,
                userDistinctId: nil
            )
            try await FeedbackService.submit(submission)
            Analytics.shared.capture("feedback_sent", properties: ["has_screenshot": screenshot != nil])
            sentConfirmation = true
        } catch FeedbackService.FeedbackError.notConfigured {
            errorMessage = "Feedback isn't configured for this build."
        } catch {
            Monitoring.capture(error)
            errorMessage = "Couldn't send feedback. Please try again."
        }
    }

    @MainActor
    private func captureScreenshot() -> UIImage? {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = scene.windows.first else { return nil }
        let renderer = UIGraphicsImageRenderer(bounds: window.bounds)
        return renderer.image { _ in window.drawHierarchy(in: window.bounds, afterScreenUpdates: true) }
    }
}

#Preview {
    FeedbackView()
}
