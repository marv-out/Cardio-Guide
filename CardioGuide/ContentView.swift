//
//  ContentView.swift
//  CardioGuide
//
//  Created by Marvin Polscheit on 10.08.25.
//

import SwiftUI
import SwiftData

// EKG Category Model
struct EKGCategory: Identifiable {
    var id: Int
    var name: String
    var icon: String
    var color: Color
}

// EKG Pathology Model
struct EKGPathology: Identifiable {
    var id: Int
    var name: String
    var description: String
    var categoryId: Int
    var imageNames: [String]
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [Item]
    
    var body: some View {
        TabView {
            HomeView(modelContext: modelContext, items: items)
                .tabItem {
                    Label("Home", systemImage: "house")
                }
            
            SearchView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }
            
            SettingsView()
                .tabItem {
                    Label("Favorites", systemImage: "star")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
}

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

// Card View for Categories
struct CategoryCardView: View {
    var category: EKGCategory
    
    var body: some View {
        VStack {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(category.color.opacity(0.2))
                    .frame(height: 120)
                
                Image(systemName: category.icon)
                    .font(.system(size: 40))
                    .foregroundColor(category.color)
            }
            
            Text(category.name)
                .font(.headline)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
        }
        .padding(8)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

// Pathology List View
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

// Pathology Detail View
struct PathologyDetailView: View {
    var pathology: EKGPathology
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Placeholder for EKG image
                ZStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 200)
                    
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                }
                .cornerRadius(12)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(pathology.name)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text(pathology.description)
                        .font(.body)
                    
                    // Additional information sections
                    Group {
                        SectionView(title: "Merkmale", content: "Typische EKG-Merkmale für \(pathology.name) sind hier beschrieben.")
                        
                        SectionView(title: "Klinische Bedeutung", content: "Die klinische Bedeutung und Konsequenzen werden hier erläutert.")
                        
                        SectionView(title: "Behandlung", content: "Behandlungsansätze und Therapieoptionen werden hier beschrieben.")
                    }
                }
                .padding()
            }
        }
        .navigationTitle(pathology.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

// Helper view for sections in the detail view
struct SectionView: View {
    var title: String
    var content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .padding(.top, 8)
            
            Text(content)
                .font(.body)
        }
    }
}

struct SearchView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Text("Search Content")
                    .font(.headline)
                
                Spacer()
            }
            .navigationTitle("Search")
        }
    }
}

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("App Settings")) {
                    Text("Profile")
                    Text("Notifications")
                    Text("Privacy")
                }
                
                Section(header: Text("About")) {
                    Text("Version 1.0")
                    Text("Terms of Service")
                    Text("Privacy Policy")
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
