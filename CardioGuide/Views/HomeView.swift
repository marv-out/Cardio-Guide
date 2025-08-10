import SwiftUI
import SwiftData

// Import shared models
import Foundation

struct HomeView: View {
    var modelContext: ModelContext
    var items: [Item]
    @Environment(\.colorScheme) private var colorScheme
    
    // Use sample categories from SampleData
    let categories = SampleData.categories
    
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
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding()
                }
            }
            .background(
                colorScheme == .dark ? 
                    Color(UIColor.systemBackground) : 
                    Color(UIColor.systemGroupedBackground)
            )
            .navigationTitle("CardioGuide")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "heart.text.square")
                            .symbolRenderingMode(.hierarchical)
                    }
                    .accessibilityLabel("Favoriten")
                }
            }
            #endif
        }
    }
}
