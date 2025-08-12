import SwiftUI
import SwiftData
import Foundation

struct HomeView: View {
    var modelContext: ModelContext
    var items: [Item]
    @Environment(\.colorScheme) private var colorScheme
    
    // Lade Kategorien aus dem DataManager
    @State private var categories: [EKGCategory] = []
    
    // Grid layout configuration
    private var gridLayout: [GridItem] {
        [GridItem(.adaptive(minimum: 160), spacing: 16)]
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("EKG Pathologien")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                            .accessibilityAddTraits(.isHeader)
                        
                        Text("Wähle eine Kategorie")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                    }
                    .padding(.top, 12)
                    
                    // Categories Grid
                    LazyVGrid(columns: gridLayout, spacing: 16) {
                        ForEach(categories) { category in
                            NavigationLink(destination: PathologyListView(category: category)) {
                                CategoryCardView(category: category)
                                    .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom)
            }
            .background(colorScheme == .dark ? Color(UIColor.systemBackground) : Color(UIColor.systemGroupedBackground))
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        // Favoriten-Aktion hier
                    }) {
                        Label("Favoriten", systemImage: "star")
                    }
                }
            }
            .onAppear {
                // Lade Kategorien aus dem DataManager
                loadCategories()
            }
        }
    }
    
    private func loadCategories() {
        // Verwende den DataManager, um Kategorien zu laden
        categories = EKGDataManager.shared.loadCategories()
    }
}