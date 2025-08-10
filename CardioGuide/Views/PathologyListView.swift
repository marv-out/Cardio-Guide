import SwiftUI

struct PathologyListView: View {
    var category: EKGCategory
    
    // Sample pathologies for each category
    var pathologies: [EKGPathology] {
        switch category.id {
        case 1: // Rhythmusstörungen
            return [
                EKGPathology(id: 101, name: "Sinustachykardie", description: "Erhöhte Herzfrequenz über 100/min", categoryId: 1, imageNames: []),
                EKGPathology(id: 102, name: "Sinusbradykardie", description: "Verlangsamte Herzfrequenz unter 60/min", categoryId: 1, imageNames: []),
                EKGPathology(id: 103, name: "Vorhofflimmern", description: "Unregelmäßige atriale Aktivität", categoryId: 1, imageNames: [])
            ]
        case 2: // Schenkelblöcke
            return [
                EKGPathology(id: 201, name: "Linksschenkelblock", description: "Verzögerte Erregungsleitung im linken Ventrikel", categoryId: 2, imageNames: []),
                EKGPathology(id: 202, name: "Rechtsschenkelblock", description: "Verzögerte Erregungsleitung im rechten Ventrikel", categoryId: 2, imageNames: [])
            ]
        case 3: // Ischämie
            return [
                EKGPathology(id: 301, name: "ST-Hebungsinfarkt", description: "Akuter Myokardinfarkt mit ST-Strecken-Hebung", categoryId: 3, imageNames: []),
                EKGPathology(id: 302, name: "Nicht-ST-Hebungsinfarkt", description: "Myokardinfarkt ohne ST-Strecken-Hebung", categoryId: 3, imageNames: [])
            ]
        default:
            return [
                EKGPathology(id: 999, name: "Beispiel Pathologie", description: "Beispielbeschreibung", categoryId: category.id, imageNames: [])
            ]
        }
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
