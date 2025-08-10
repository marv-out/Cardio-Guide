import SwiftUI
import SwiftData
import Foundation
#if os(iOS)
import UIKit
#endif

// TEMPORARY: Define EKGPathology model directly in this file until import issues are resolved
struct EKGPathology: Identifiable {
    var id: Int
    var name: String
    var description: String
    var categoryId: Int
    var imageNames: [String]
}

// TEMPORARY: Define PathologyDetailView directly until import issues are resolved
struct PathologyDetailView: View {
    var pathology: EKGPathology
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(pathology.name)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                
                // Placeholder for EKG image
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 200)
                    .overlay(
                        Text("EKG Bild")
                            .foregroundColor(.gray)
                    )
                    .padding(.horizontal)
                
                // Description section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Beschreibung")
                        .font(.headline)
                    
                    Text(pathology.description)
                        .font(.body)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .padding(.vertical)
            .navigationTitle(pathology.name)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
    }
}

struct SearchView: View {
    @State private var searchText = ""
    @State private var isSearching = false
    
    // Sample data for all pathologies across categories
    private var allPathologies: [EKGPathology] {
        [
            // Rhythmusstörungen
            EKGPathology(id: 101, name: "Sinustachykardie", description: "Erhöhte Herzfrequenz über 100/min", categoryId: 1, imageNames: []),
            EKGPathology(id: 102, name: "Sinusbradykardie", description: "Verlangsamte Herzfrequenz unter 60/min", categoryId: 1, imageNames: []),
            EKGPathology(id: 103, name: "Vorhofflimmern", description: "Unregelmäßige atriale Aktivität", categoryId: 1, imageNames: []),
            EKGPathology(id: 104, name: "Vorhofflattern", description: "Regelmäßige atriale Tachykardie", categoryId: 1, imageNames: []),
            EKGPathology(id: 105, name: "AV-Block", description: "Störung der Überleitung zwischen Vorhof und Kammer", categoryId: 1, imageNames: []),
            
            // Schenkelblöcke
            EKGPathology(id: 201, name: "Linksschenkelblock", description: "Verzögerte Erregungsleitung im linken Ventrikel", categoryId: 2, imageNames: []),
            EKGPathology(id: 202, name: "Rechtsschenkelblock", description: "Verzögerte Erregungsleitung im rechten Ventrikel", categoryId: 2, imageNames: []),
            EKGPathology(id: 203, name: "Bifaszikulärer Block", description: "Kombination aus Rechtsschenkelblock und linksanteriorem oder linksposteriorem Hemiblock", categoryId: 2, imageNames: []),
            
            // Ischämie
            EKGPathology(id: 301, name: "ST-Hebungsinfarkt", description: "Akuter Myokardinfarkt mit ST-Strecken-Hebung", categoryId: 3, imageNames: []),
            EKGPathology(id: 302, name: "Nicht-ST-Hebungsinfarkt", description: "Myokardinfarkt ohne ST-Strecken-Hebung", categoryId: 3, imageNames: []),
            EKGPathology(id: 303, name: "Koronare Ischämie", description: "Verminderte Durchblutung des Herzmuskels", categoryId: 3, imageNames: []),
            
            // Hypertrophie
            EKGPathology(id: 401, name: "Linksventrikuläre Hypertrophie", description: "Verdickung des linken Ventrikels", categoryId: 4, imageNames: []),
            EKGPathology(id: 402, name: "Rechtsventrikuläre Hypertrophie", description: "Verdickung des rechten Ventrikels", categoryId: 4, imageNames: []),
            
            // Elektrolytstörungen
            EKGPathology(id: 501, name: "Hyperkaliämie", description: "Erhöhter Kaliumspiegel im Blut", categoryId: 5, imageNames: []),
            EKGPathology(id: 502, name: "Hypokaliämie", description: "Verminderter Kaliumspiegel im Blut", categoryId: 5, imageNames: []),
            EKGPathology(id: 503, name: "Hyperkalzämie", description: "Erhöhter Kalziumspiegel im Blut", categoryId: 5, imageNames: []),
            
            // Medikamenteneffekte
            EKGPathology(id: 601, name: "Digitaliseffekt", description: "EKG-Veränderungen durch Digitalis-Präparate", categoryId: 6, imageNames: []),
            EKGPathology(id: 602, name: "QT-Verlängerung", description: "Verlängerung des QT-Intervalls durch Medikamente", categoryId: 6, imageNames: [])
        ]
    }
    
    // Filtered results based on search text
    private var searchResults: [EKGPathology] {
        if searchText.isEmpty {
            return allPathologies
        } else {
            return allPathologies.filter { pathology in
                pathology.name.lowercased().contains(searchText.lowercased()) ||
                pathology.description.lowercased().contains(searchText.lowercased())
            }
        }
    }
    
    // Group results by category
    private var groupedResults: [Int: [EKGPathology]] {
        Dictionary(grouping: searchResults) { $0.categoryId }
    }
    
    // Category names mapping
    private func categoryName(for id: Int) -> String {
        switch id {
        case 1: return "Rhythmusstörungen"
        case 2: return "Schenkelblöcke"
        case 3: return "Ischämie"
        case 4: return "Hypertrophie"
        case 5: return "Elektrolytstörungen"
        case 6: return "Medikamenteneffekte"
        default: return "Andere"
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                // Search bar
                HStack {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        
                        TextField("Nach EKG-Pathologien suchen", text: $searchText)
                            .foregroundColor(.primary)
                        
                        if !searchText.isEmpty {
                            Button(action: {
                                searchText = ""
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding(8)
                    #if os(iOS)
                    .background(Color(UIColor.systemGray6))
                    #else
                    .background(Color.gray.opacity(0.1))
                    #endif
                    .cornerRadius(10)
                }
                .padding(.horizontal)
                
                if searchResults.isEmpty {
                    // No results view
                    VStack(spacing: 20) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("Keine Ergebnisse gefunden")
                            .font(.headline)
                        
                        Text("Versuche es mit einem anderen Suchbegriff")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    // Results list
                    List {
                        ForEach(groupedResults.keys.sorted(), id: \.self) { categoryId in
                            Section(header: Text(categoryName(for: categoryId))) {
                                ForEach(groupedResults[categoryId] ?? []) { pathology in
                                    NavigationLink(destination: PathologyDetailView(pathology: pathology)) {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(pathology.name)
                                                .font(.headline)
                                            
                                            Text(pathology.description)
                                                .font(.subheadline)
                                                .foregroundColor(.secondary)
                                        }
                                        .padding(.vertical, 4)
                                    }
                                }
                            }
                        }
                    }
                    #if os(iOS)
                    .listStyle(InsetGroupedListStyle())
                    #else
                    .listStyle(SidebarListStyle())
                    #endif
                }
            }
            .navigationTitle("EKG Suche")
        }
    }
}
