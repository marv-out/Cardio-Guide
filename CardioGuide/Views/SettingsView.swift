import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("App Settings")) {
                    Text("Profile")
                    Text("Notifications")
                    Text("Privacy")
                }
                
                Section(header: Text("About")) {
                    Text("Version 1.0")
                    Text("Terms of Service")
                    Text("Privacy Policy")
                }
            }
            .navigationTitle("Settings")
        }
    }
}
