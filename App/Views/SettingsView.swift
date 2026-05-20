import SwiftUI

struct SettingsView: View {
    @State private var showFeedback = false
    @State private var showAbout = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        showFeedback = true
                    } label: {
                        Label("Send Feedback", systemImage: "envelope")
                    }
                    Button {
                        showAbout = true
                    } label: {
                        Label("About", systemImage: "info.circle")
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showFeedback) {
                FeedbackView()
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
        }
    }
}

#Preview {
    SettingsView()
}
