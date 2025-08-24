import SwiftUI

struct PathologyListView: View {
    var category: EKGCategory
    @StateObject private var dataManager = DataSyncManager.shared
    
    // Lade Pathologien aus SwiftData/JSON mit korrekten imageNames
    var pathologies: [EKGPathology] {
        return dataManager.getPathologies(for: category.id)
    }
    
    var body: some View {
        List(pathologies) { pathology in
            NavigationLink(destination: PathologyDetailView(pathology: pathology)) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(pathology.name)
                        .font(.headline)
                    Text(pathology.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
            }
        }
        .navigationTitle(category.name)
    }
}
