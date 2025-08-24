import SwiftUI

struct SettingsView: View {
    @StateObject private var themeManager = ThemeManager.shared
    @State private var showingPrivacyPolicy = false
    @State private var showingProfile = false
    
    var body: some View {
        NavigationStack {
            List {
                // MARK: - Darstellung
                Section("Darstellung") {
                    HStack {
                        Image(systemName: "paintbrush")
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        
                        Text("Design")
                        
                        Spacer()
                        
                        Menu {
                            ForEach(AppTheme.allCases, id: \.self) { theme in
                                Button {
                                    themeManager.setTheme(theme)
                                } label: {
                                    HStack {
                                        Text(theme.displayName)
                                        if theme == themeManager.currentTheme {
                                            Spacer()
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            Text(themeManager.currentTheme.displayName)
                                .foregroundColor(.blue)
                        }
                    }
                }
                
                // MARK: - Lernfortschritt
                Section("Lernfortschritt") {
                    HStack {
                        Image(systemName: "person.circle")
                            .foregroundColor(.green)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Profil")
                            Text("Verwalte deinen Lernfortschritt")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        showingProfile = true
                    }
                }
                
                // MARK: - Datenschutz & Rechtliches
                Section("Datenschutz & Rechtliches") {
                    Button {
                        showingPrivacyPolicy = true
                    } label: {
                        HStack {
                            Image(systemName: "hand.raised")
                                .foregroundColor(.orange)
                                .frame(width: 24)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Datenschutzerklärung")
                                    .foregroundColor(.primary)
                                Text("Wie wir deine Daten schützen")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                // MARK: - App-Informationen
                Section("App-Informationen") {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Version")
                            Text("1.0.0")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    
                    HStack {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Entwickelt für Medizinstudenten")
                            Text("Mit ❤️ für das EKG-Lernen")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                }
            }
            .navigationTitle("Einstellungen")
        }
        .sheet(isPresented: $showingPrivacyPolicy) {
            NavigationStack {
                PrivacyPolicyView()
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Fertig") {
                                showingPrivacyPolicy = false
                            }
                        }
                    }
            }
        }
        .sheet(isPresented: $showingProfile) {
            NavigationStack {
                ProfileView()
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Fertig") {
                                showingProfile = false
                            }
                        }
                    }
            }
        }
    }
}
