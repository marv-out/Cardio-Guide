import SwiftUI

struct FavoritesView: View {
    @StateObject private var dataManager = DataSyncManager.shared
    @State private var favoritePathologies: [EKGPathology] = []
    @State private var groupedFavorites: [String: [EKGPathology]] = [:]
    @State private var isLoading = false
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        NavigationView {
            Group {
                if isLoading {
                    ProgressView("Lade Favoriten...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if favoritePathologies.isEmpty {
                    emptyStateView
                } else {
                    favoritesListView
                }
            }
            .navigationTitle("Favoriten")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await loadFavorites()
            }
            .onAppear {
                Task {
                    await loadFavorites()
                }
            }
        }
    }
    
    // MARK: - Empty State View
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart.slash")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("Keine Favoriten")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Markiere Pathologien als Favoriten, um sie hier zu sehen")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Pathologien entdecken") {
                // Navigation zur HomeView (wird über TabView gehandhabt)
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colorScheme == .dark ? Color(UIColor.systemBackground) : Color(UIColor.systemGroupedBackground))
    }
    
    // MARK: - Favorites List View
    
    private var favoritesListView: some View {
        List {
            ForEach(groupedFavorites.keys.sorted(), id: \.self) { categoryName in
                Section(categoryName) {
                    ForEach(groupedFavorites[categoryName] ?? [], id: \.id) { pathology in
                        NavigationLink(destination: PathologyDetailView(pathology: pathology)) {
                            FavoritePathologyRow(
                                pathology: pathology,
                                onRemoveFavorite: {
                                    removeFavorite(pathology)
                                }
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
    
    // MARK: - Data Loading
    
    @MainActor
    private func loadFavorites() async {
        isLoading = true
        defer { isLoading = false }
        
        print("🔄 Lade Favoriten...")
        
        // Lade alle Kategorien um Namen zu bekommen
        let categories = dataManager.getCategories()
        let categoryMap = Dictionary(uniqueKeysWithValues: categories.map { ($0.id, $0.name) })
        
        var allFavorites: [EKGPathology] = []
        
        // Durchlaufe alle Kategorien und sammle favorisierte Pathologien
        for category in categories {
            print("📂 Prüfe Kategorie: \(category.name) (ID: \(category.id))")
            
            let pathologies = dataManager.getPathologies(for: category.id)
            print("   Gefundene Pathologien: \(pathologies.count)")
            
            var categoryFavorites = 0
            for pathology in pathologies {
                if let userData = dataManager.getUserData(for: pathology.id) {
                    if userData.isFavorite {
                        allFavorites.append(pathology)
                        categoryFavorites += 1
                        print("   ⭐ Favorit gefunden: \(pathology.name)")
                    }
                } else {
                    // Auch prüfen, ob Pathologie trotzdem als Favorit markiert sein könnte
                    // (für den Fall, dass SwiftData-Sync nicht vollständig war)
                    print("   ⚠️ Keine UserData für: \(pathology.name) (ID: \(pathology.id))")
                }
            }
            print("   Favoriten in dieser Kategorie: \(categoryFavorites)")
        }
        
        print("✅ Gesamt gefundene Favoriten: \(allFavorites.count)")
        
        favoritePathologies = allFavorites
        
        // Gruppiere nach Kategorien
        groupedFavorites = Dictionary(grouping: allFavorites) { pathology in
            categoryMap[pathology.categoryId] ?? "Unbekannte Kategorie"
        }
        
        print("📊 Gruppierte Favoriten: \(groupedFavorites.keys.sorted())")
    }
    
    private func removeFavorite(_ pathology: EKGPathology) {
        dataManager.updateUserData(
            pathologyId: pathology.id,
            isFavorite: false
        )
        
        Task {
            await loadFavorites()
        }
    }
}

// MARK: - Favorite Pathology Row

struct FavoritePathologyRow: View {
    let pathology: EKGPathology
    let onRemoveFavorite: () -> Void
    @StateObject private var dataManager = DataSyncManager.shared
    @State private var userData: UserPathologyData?
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(pathology.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(pathology.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                if let userData = userData {
                    HStack(spacing: 12) {
                        // Lernfortschritt
                        Label(userData.studyProgress.displayName, systemImage: progressIcon(for: userData.studyProgress))
                            .font(.caption2)
                            .foregroundColor(progressColor(for: userData.studyProgress))
                        
                        // Bewertung
                        if let rating = userData.personalRating {
                            HStack(spacing: 2) {
                                ForEach(1...5, id: \.self) { star in
                                    Image(systemName: star <= rating ? "star.fill" : "star")
                                        .font(.caption2)
                                        .foregroundColor(.yellow)
                                }
                            }
                        }
                        
                        // Anzahl Aufrufe
                        if userData.viewCount > 0 {
                            Label("\(userData.viewCount)", systemImage: "eye")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            
            Spacer()
            
            // Navigation Indicator
            Image(systemName: "heart.fill")
                .font(.caption)
                .foregroundColor(.red)
        }
        .padding(.vertical, 4)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button("Entfernen", role: .destructive) {
                onRemoveFavorite()
            }
        }
        .onAppear {
            userData = dataManager.getUserData(for: pathology.id)
        }
    }
    
    private func progressIcon(for progress: StudyProgress) -> String {
        switch progress {
        case .notStarted: return "circle"
        case .inProgress: return "circle.lefthalf.filled"
        case .completed: return "checkmark.circle"
        case .mastered: return "star.circle.fill"
        }
    }
    
    private func progressColor(for progress: StudyProgress) -> Color {
        switch progress {
        case .notStarted: return .secondary
        case .inProgress: return .blue
        case .completed: return .green
        case .mastered: return .purple
        }
    }
}

// MARK: - Preview

#Preview {
    FavoritesView()
}
