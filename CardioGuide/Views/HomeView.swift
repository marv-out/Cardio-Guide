import SwiftUI
import SwiftData

// Import shared models
import Foundation

struct HomeView: View {
    var modelContext: ModelContext
    var items: [Item]
    
    // Use sample categories from SampleData
    let categories = SampleData.categories
    
    // Grid layout configuration
    private var gridLayout: [GridItem] {
        [GridItem(.adaptive(minimum: 160), spacing: 16)]
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading) {
                    Text("EKG Pathologien")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    
                    LazyVGrid(columns: gridLayout, spacing: 16) {
                        ForEach(categories) { category in
                            NavigationLink(destination: PathologyListView(category: category)) {
                                CategoryCardView(category: category)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("CardioGuide")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
    }
}
