import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var totalFavorites = 0
    @State private var totalViewed = 0
    @State private var categoriesWithFavorites = 0
    @State private var showingResetAlert = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // MARK: - Header
                VStack(spacing: 12) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("Dein Lernprofil")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("Verfolge deinen Fortschritt beim EKG-Lernen")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)
                
                // MARK: - Statistiken
                VStack(spacing: 16) {
                    Text("Lernstatistiken")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        StatCard(
                            title: "Favoriten",
                            value: "\(totalFavorites)",
                            icon: "heart.fill",
                            color: .red
                        )
                        
                        StatCard(
                            title: "Angesehen",
                            value: "\(totalViewed)",
                            icon: "eye.fill",
                            color: .blue
                        )
                        
                        StatCard(
                            title: "Kategorien",
                            value: "\(categoriesWithFavorites)",
                            icon: "folder.fill",
                            color: .green
                        )
                        
                        StatCard(
                            title: "Fortschritt",
                            value: "\(Int((Double(totalViewed) / 8.0) * 100))%",
                            icon: "chart.bar.fill",
                            color: .orange
                        )
                    }
                }
                
                // MARK: - Aktionen
                VStack(spacing: 16) {
                    Text("Aktionen")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    VStack(spacing: 12) {
                        Button {
                            showingResetAlert = true
                        } label: {
                            HStack {
                                Image(systemName: "arrow.clockwise")
                                Text("Fortschritt zurücksetzen")
                                Spacer()
                            }
                            .foregroundColor(.red)
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(12)
                        }
                        
                        Button {
                            // TODO: Export-Funktion
                        } label: {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("Favoriten exportieren")
                                Spacer()
                            }
                            .foregroundColor(.blue)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                }
                
                Spacer(minLength: 50)
            }
            .padding()
        }
        .navigationTitle("Profil")
        .onAppear {
            loadStatistics()
        }
        .alert("Fortschritt zurücksetzen", isPresented: $showingResetAlert) {
            Button("Abbrechen", role: .cancel) { }
            Button("Zurücksetzen", role: .destructive) {
                resetProgress()
            }
        } message: {
            Text("Möchtest du wirklich deinen gesamten Lernfortschritt zurücksetzen? Diese Aktion kann nicht rückgängig gemacht werden.")
        }
    }
    
    private func loadStatistics() {
        do {
            // Lade alle UserPathologyData
            let descriptor = FetchDescriptor<UserPathologyData>()
            let userData = try modelContext.fetch(descriptor)
            
            totalFavorites = userData.filter { $0.isFavorite }.count
            totalViewed = userData.filter { $0.viewCount > 0 }.count
            
            // Zähle Kategorien mit Favoriten
            let favoritePathologyIds = userData.filter { $0.isFavorite }.map { $0.pathologyId }
            let pathologyDescriptor = FetchDescriptor<PathologyEntity>()
            let pathologies = try modelContext.fetch(pathologyDescriptor)
            
            let categoriesWithFavs = Set(pathologies.filter { pathology in
                favoritePathologyIds.contains(pathology.id)
            }.map { $0.categoryId })
            
            categoriesWithFavorites = categoriesWithFavs.count
            
        } catch {
            print("❌ Fehler beim Laden der Statistiken: \(error)")
        }
    }
    
    private func resetProgress() {
        do {
            // Lösche alle UserPathologyData
            let descriptor = FetchDescriptor<UserPathologyData>()
            let userData = try modelContext.fetch(descriptor)
            
            for data in userData {
                modelContext.delete(data)
            }
            
            try modelContext.save()
            
            // Statistiken zurücksetzen
            totalFavorites = 0
            totalViewed = 0
            categoriesWithFavorites = 0
            
        } catch {
            print("❌ Fehler beim Zurücksetzen: \(error)")
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    NavigationStack {
        ProfileView()
    }
}
