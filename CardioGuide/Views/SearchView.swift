import SwiftUI
import SwiftData
import Foundation
#if os(iOS)
import UIKit
#endif

struct SearchView: View {
    @State private var searchText = ""
    @State private var isSearching = false
    @Environment(\.colorScheme) private var colorScheme
    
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
    
    // Farbe für Kategorie
    private func categoryColor(for id: Int) -> Color {
        let colors: [Color] = [.red, .orange, .pink, .purple, .blue, .green]
        let index = (id - 1) % colors.count
        return colors[index]
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar
                #if os(iOS)
                searchBar
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .padding(.bottom, 8)
                    .background(colorScheme == .dark ? Color(UIColor.systemBackground) : Color.white)
                #else
                searchBar
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                #endif
                
                if searchResults.isEmpty {
                    emptyResultsView
                } else {
                    resultsList
                }
            }
            .navigationTitle("EKG Suche")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {}) {
                            Label("Alle anzeigen", systemImage: "list.bullet")
                        }
                        Button(action: {}) {
                            Label("Nach Kategorie filtern", systemImage: "folder")
                        }
                        Button(action: {}) {
                            Label("Nach Alphabet sortieren", systemImage: "arrow.up.arrow.down")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .symbolRenderingMode(.hierarchical)
                    }
                    .accessibilityLabel("Filteroptionen")
                }
            }
            #endif
            .background(colorScheme == .dark ? Color(UIColor.systemBackground) : Color(UIColor.systemGroupedBackground))
        }
    }
    
    // MARK: - Subviews
    
    private var searchBar: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(.leading, 4)
                
                TextField("Nach EKG-Pathologien suchen", text: $searchText)
                    .foregroundColor(.primary)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .accessibilityLabel("Suchfeld für EKG-Pathologien")
                
                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                        #if os(iOS)
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        #endif
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                            .padding(.trailing, 4)
                    }
                    .transition(.opacity)
                    .animation(.default, value: searchText)
                    .accessibilityLabel("Suchtext löschen")
                }
            }
            .padding(10)
            #if os(iOS)
            .background(Color(UIColor.secondarySystemBackground))
            #else
            .background(Color.gray.opacity(0.1))
            #endif
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
    }
    
    private var emptyResultsView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "magnifyingglass")
                .font(.system(size: 70, weight: .light))
                .foregroundColor(.secondary)
                .symbolRenderingMode(.hierarchical)
            
            VStack(spacing: 8) {
                Text("Keine Ergebnisse gefunden")
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("Versuche es mit einem anderen Suchbegriff")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colorScheme == .dark ? Color(UIColor.systemBackground) : Color(UIColor.systemGroupedBackground))
    }
    
    private var resultsList: some View {
        List {
            ForEach(groupedResults.keys.sorted(), id: \.self) { categoryId in
                Section {
                    ForEach(groupedResults[categoryId] ?? []) { pathology in
                        NavigationLink(destination: PathologyDetailView(pathology: pathology)) {
                            HStack(spacing: 16) {
                                // Kategorie-Indikator
                                Circle()
                                    .fill(categoryColor(for: categoryId).opacity(0.2))
                                    .frame(width: 12, height: 12)
                                    .overlay(
                                        Circle()
                                            .stroke(categoryColor(for: categoryId), lineWidth: 1)
                                    )
                                
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(pathology.name)
                                        .font(.headline)
                                        .fontWeight(.medium)
                                    
                                    Text(pathology.description)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .lineLimit(2)
                                }
                                .padding(.vertical, 4)
                            }
                            .contentShape(Rectangle())
                        }
                        .accessibilityHint("Zeigt Details zu \(pathology.name) an")
                    }
                } header: {
                    HStack {
                        Text(categoryName(for: categoryId))
                            .font(.headline)
                            .foregroundColor(categoryColor(for: categoryId))
                        Spacer()
                        Text("\(groupedResults[categoryId]?.count ?? 0)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.secondary.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }
        }
        #if os(iOS)
        .listStyle(InsetGroupedListStyle())
        #else
        .listStyle(SidebarListStyle())
        #endif
        .animation(.default, value: searchText)
    }
}
