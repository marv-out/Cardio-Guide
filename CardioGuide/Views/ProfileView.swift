import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var totalFavorites = 0
    @State private var mostViewedPathology = "Keine Daten"
    @State private var categoriesWithFavorites = 0
    @State private var masteredProgress = "0%"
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
                            title: "Meist angesehen",
                            value: mostViewedPathology,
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
                            title: "Gemeistert",
                            value: masteredProgress,
                            icon: "star.circle.fill",
                            color: .purple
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
            
            // Finde meist angesehene Pathologie
            if let mostViewed = userData.max(by: { $0.viewCount < $1.viewCount }),
               mostViewed.viewCount > 0 {
                // Lade Pathologie-Name
                let pathologyDescriptor = FetchDescriptor<PathologyEntity>()
                let pathologies = try modelContext.fetch(pathologyDescriptor)
                if let pathology = pathologies.first(where: { $0.id == mostViewed.pathologyId }) {
                    mostViewedPathology = "\(pathology.name) (\(mostViewed.viewCount)x)"
                } else {
                    mostViewedPathology = "Unbekannt (\(mostViewed.viewCount)x)"
                }
            } else {
                mostViewedPathology = "Keine Daten"
            }
            
            // Zähle Kategorien mit Favoriten
            let favoritePathologyIds = userData.filter { $0.isFavorite }.map { $0.pathologyId }
            let pathologyDescriptor = FetchDescriptor<PathologyEntity>()
            let pathologies = try modelContext.fetch(pathologyDescriptor)
            
            let categoriesWithFavs = Set(pathologies.filter { pathology in
                favoritePathologyIds.contains(pathology.id)
            }.map { $0.categoryId })
            
            categoriesWithFavorites = categoriesWithFavs.count
            
            // Berechne Fortschritt basierend auf gemeisterten Pathologien
            let totalPathologies = pathologies.count
            let masteredCount = userData.filter { $0.studyProgress == .mastered }.count
            
            if totalPathologies > 0 {
                let percentage = Int((Double(masteredCount) / Double(totalPathologies)) * 100)
                masteredProgress = "\(masteredCount)/\(totalPathologies) (\(percentage)%)"
            } else {
                masteredProgress = "0%"
            }
            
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
            mostViewedPathology = "Keine Daten"
            categoriesWithFavorites = 0
            masteredProgress = "0%"
            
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
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .multilineTextAlignment(.center)
            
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
