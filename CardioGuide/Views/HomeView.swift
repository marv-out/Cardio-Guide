import SwiftUI
import SwiftData

struct HomeView: View {
    var modelContext: ModelContext
    var items: [Item]
    
    // Define EKG categories
    let categories = [
        EKGCategory(id: 1, name: "Rhythmusstörungen", icon: "waveform.path.ecg", color: .red),
        EKGCategory(id: 2, name: "Schenkelblöcke", icon: "bolt.horizontal", color: .orange),
        EKGCategory(id: 3, name: "Ischämie", icon: "heart.fill", color: .pink),
        EKGCategory(id: 4, name: "Hypertrophie", icon: "arrow.up.heart", color: .purple),
        EKGCategory(id: 5, name: "Elektrolytstörungen", icon: "bolt.shield", color: .blue),
        EKGCategory(id: 6, name: "Medikamenteneffekte", icon: "pill", color: .green)
    ]
    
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
