import Foundation
import SwiftData
import CryptoKit

// MARK: - SwiftData Entities

@Model
class CategoryEntity {
    @Attribute(.unique) var id: Int
    var name: String
    var categoryDescription: String
    var imageNames: [String]
    var lastUpdated: Date
    var jsonHash: String
    
    init(id: Int, name: String, categoryDescription: String, imageNames: [String], jsonHash: String = "") {
        self.id = id
        self.name = name
        self.categoryDescription = categoryDescription
        self.imageNames = imageNames
        self.lastUpdated = Date()
        self.jsonHash = jsonHash
    }
    
    convenience init(from category: EKGCategory, jsonHash: String) {
        self.init(
            id: category.id,
            name: category.name,
            categoryDescription: category.description,
            imageNames: category.imageNames,
            jsonHash: jsonHash
        )
    }
    
    func update(from category: EKGCategory, jsonHash: String) {
        self.name = category.name
        self.categoryDescription = category.description
        self.imageNames = category.imageNames
        self.lastUpdated = Date()
        self.jsonHash = jsonHash
    }
}

@Model
class PathologyEntity {
    @Attribute(.unique) var id: Int
    var name: String
    var pathologyDescription: String
    var categoryId: Int
    var imageNames: [String]
    var imageDescriptions: [String]?
    var definition: String?
    var causes: [String]?
    var ecgCharacteristics: [String]?
    var treatment: String?
    var references: [String]?
    var lastUpdated: Date
    var jsonHash: String
    
    @Relationship(deleteRule: .cascade, inverse: \UserPathologyData.pathology)
    var userData: UserPathologyData?
    
    init(id: Int, name: String, pathologyDescription: String, categoryId: Int, imageNames: [String],
         imageDescriptions: [String]? = nil, definition: String? = nil, causes: [String]? = nil, ecgCharacteristics: [String]? = nil,
         treatment: String? = nil, references: [String]? = nil, jsonHash: String = "") {
        self.id = id
        self.name = name
        self.pathologyDescription = pathologyDescription
        self.categoryId = categoryId
        self.imageNames = imageNames
        self.imageDescriptions = imageDescriptions
        self.definition = definition
        self.causes = causes
        self.ecgCharacteristics = ecgCharacteristics
        self.treatment = treatment
        self.references = references
        self.lastUpdated = Date()
        self.jsonHash = jsonHash
    }
    
    convenience init(from pathology: EKGPathology, jsonHash: String) {
        self.init(
            id: pathology.id,
            name: pathology.name,
            pathologyDescription: pathology.description,
            categoryId: pathology.categoryId,
            imageNames: pathology.imageNames,
            imageDescriptions: pathology.imageDescriptions,
            definition: pathology.definition,
            causes: pathology.causes,
            ecgCharacteristics: pathology.ecgCharacteristics,
            treatment: pathology.treatment,
            references: pathology.references,
            jsonHash: jsonHash
        )
    }
    
    func update(from pathology: EKGPathology, jsonHash: String) {
        self.name = pathology.name
        self.pathologyDescription = pathology.description
        self.categoryId = pathology.categoryId
        self.imageNames = pathology.imageNames
        self.imageDescriptions = pathology.imageDescriptions
        self.definition = pathology.definition
        self.causes = pathology.causes
        self.ecgCharacteristics = pathology.ecgCharacteristics
        self.treatment = pathology.treatment
        self.references = pathology.references
        self.lastUpdated = Date()
        self.jsonHash = jsonHash
    }
}

@Model
class UserPathologyData {
    @Attribute(.unique) var pathologyId: Int
    var isFavorite: Bool
    var notes: String
    var lastViewed: Date?
    var viewCount: Int
    var personalRating: Int?
    var studyProgress: StudyProgress
    var createdAt: Date
    var updatedAt: Date
    
    @Relationship var pathology: PathologyEntity?
    
    init(pathologyId: Int, isFavorite: Bool = false, notes: String = "", 
         personalRating: Int? = nil, studyProgress: StudyProgress = .notStarted) {
        self.pathologyId = pathologyId
        self.isFavorite = isFavorite
        self.notes = notes
        self.personalRating = personalRating
        self.studyProgress = studyProgress
        self.viewCount = 0
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

enum StudyProgress: String, Codable, CaseIterable {
    case notStarted = "not_started"
    case inProgress = "in_progress"
    case completed = "completed"
    case mastered = "mastered"
    
    var displayName: String {
        switch self {
        case .notStarted: return "Nicht begonnen"
        case .inProgress: return "In Bearbeitung"
        case .completed: return "Abgeschlossen"
        case .mastered: return "Gemeistert"
        }
    }
}

// MARK: - Data Sync Manager

class DataSyncManager: ObservableObject {
    static let shared = DataSyncManager()
    
    private var modelContext: ModelContext?
    @Published var isLoading = false
    
    private init() {}
    
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    // MARK: - Public Interface
    
    /// Löscht alle SwiftData-Entitäten und erzwingt einen kompletten Neuaufbau
    @MainActor
    func clearAllData() async {
        guard let context = modelContext else {
            print("ModelContext nicht verfügbar")
            return
        }
        
        print("🗑️ Lösche alle SwiftData-Entitäten...")
        
        do {
            // Lösche alle UserPathologyData
            let userDataDescriptor = FetchDescriptor<UserPathologyData>()
            let userData = try context.fetch(userDataDescriptor)
            for data in userData {
                context.delete(data)
            }
            
            // Lösche alle PathologyEntity
            let pathologyDescriptor = FetchDescriptor<PathologyEntity>()
            let pathologies = try context.fetch(pathologyDescriptor)
            for pathology in pathologies {
                context.delete(pathology)
            }
            
            // Lösche alle CategoryEntity
            let categoryDescriptor = FetchDescriptor<CategoryEntity>()
            let categories = try context.fetch(categoryDescriptor)
            for category in categories {
                context.delete(category)
            }
            
            try context.save()
            print("✅ Alle Daten gelöscht")
            
        } catch {
            print("❌ Fehler beim Löschen der Daten: \(error)")
        }
    }
    
    /// Lädt und synchronisiert alle Daten beim App-Start oder Refresh
    @MainActor
    func loadAndSyncData() async {
        guard let context = modelContext else {
            print("❌ ModelContext nicht verfügbar")
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        print("🔄 Starte Daten-Synchronisation...")
        
        do {
            // Lade JSON-Daten
            let jsonCategories = EKGDataManager.shared.loadCategories()
            let jsonPathologies = EKGDataManager.shared.loadPathologies()
            
            print("📊 JSON geladen: \(jsonCategories.count) Kategorien, \(jsonPathologies.count) Pathologien")
            
            // Sync Categories
            await syncCategories(jsonCategories: jsonCategories, context: context)
            
            // Sync Pathologies
            await syncPathologies(jsonPathologies: jsonPathologies, context: context)
            
            // Validiere Sync-Ergebnis
            let categoryCount = try context.fetch(FetchDescriptor<CategoryEntity>()).count
            let pathologyCount = try context.fetch(FetchDescriptor<PathologyEntity>()).count
            let userDataCount = try context.fetch(FetchDescriptor<UserPathologyData>()).count
            
            print("✅ Daten-Sync abgeschlossen:")
            print("   📂 Kategorien in SwiftData: \(categoryCount)")
            print("   🏥 Pathologien in SwiftData: \(pathologyCount)")
            print("   👤 User-Daten Einträge: \(userDataCount)")
            
        } catch {
            print("❌ Fehler beim Daten-Sync: \(error)")
            print("🔧 Versuche Cache-Reset...")
            
            // Bei Fehlern: Cache zurücksetzen und neu versuchen
            await clearAllData()
            
            // Nochmal versuchen
            let jsonCategories = EKGDataManager.shared.loadCategories()
            let jsonPathologies = EKGDataManager.shared.loadPathologies()
            
            await syncCategories(jsonCategories: jsonCategories, context: context)
            await syncPathologies(jsonPathologies: jsonPathologies, context: context)
            
            print("🔄 Cache-Reset und Neu-Sync abgeschlossen")
        }
    }
    
    /// Holt alle Kategorien (zuerst aus SwiftData, fallback auf JSON)
    func getCategories() -> [EKGCategory] {
        guard let context = modelContext else {
            return EKGDataManager.shared.loadCategories()
        }
        
        // Versuche aus SwiftData zu laden
        let descriptor = FetchDescriptor<CategoryEntity>(
            sortBy: [SortDescriptor(\.id)]
        )
        
        do {
            let entities = try context.fetch(descriptor)
            if !entities.isEmpty {
                return entities.map { entity in
                    EKGCategory(
                        id: entity.id,
                        name: entity.name,
                        description: entity.categoryDescription,
                        imageNames: entity.imageNames
                    )
                }
            }
        } catch {
            print("Fehler beim Laden der Kategorien aus SwiftData: \(error)")
        }
        
        // Fallback auf JSON
        return EKGDataManager.shared.loadCategories()
    }
    
    /// Holt alle Pathologien für eine Kategorie
    func getPathologies(for categoryId: Int) -> [EKGPathology] {
        guard let context = modelContext else {
            return EKGDataManager.shared.pathologiesForCategory(withId: categoryId)
        }
        
        let predicate = #Predicate<PathologyEntity> { pathology in
            pathology.categoryId == categoryId
        }
        
        let descriptor = FetchDescriptor<PathologyEntity>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.name)]
        )
        
        do {
            let entities = try context.fetch(descriptor)
            if !entities.isEmpty {
                return entities.map { entity in
                    EKGPathology(
                        id: entity.id,
                        name: entity.name,
                        description: entity.pathologyDescription,
                        categoryId: entity.categoryId,
                        imageNames: entity.imageNames,
                        imageDescriptions: entity.imageDescriptions,
                        definition: entity.definition,
                        causes: entity.causes,
                        ecgCharacteristics: entity.ecgCharacteristics,
                        treatment: entity.treatment,
                        references: entity.references
                    )
                }
            }
        } catch {
            print("Fehler beim Laden der Pathologien aus SwiftData: \(error)")
        }
        
        // Fallback auf JSON
        return EKGDataManager.shared.pathologiesForCategory(withId: categoryId)
    }
    
    // MARK: - User Data Management
    
    /// Holt UserData für eine Pathologie
    func getUserData(for pathologyId: Int) -> UserPathologyData? {
        guard let context = modelContext else { return nil }
        
        let predicate = #Predicate<UserPathologyData> { userData in
            userData.pathologyId == pathologyId
        }
        
        let descriptor = FetchDescriptor<UserPathologyData>(predicate: predicate)
        
        do {
            let existing = try context.fetch(descriptor)
            return existing.first
        } catch {
            print("Fehler beim Laden der UserData: \(error)")
            return nil
        }
    }
    
    /// Aktualisiert UserData für eine Pathologie
    func updateUserData(
        pathologyId: Int,
        isFavorite: Bool? = nil,
        notes: String? = nil,
        personalRating: Int? = nil,
        studyProgress: StudyProgress? = nil,
        incrementViewCount: Bool = false
    ) {
        guard let context = modelContext else { return }
        
        var userData = getUserData(for: pathologyId)
        
        if userData == nil {
            userData = UserPathologyData(pathologyId: pathologyId)
            context.insert(userData!)
        }
        
        // Update properties
        if let isFavorite = isFavorite {
            userData?.isFavorite = isFavorite
        }
        if let notes = notes {
            userData?.notes = notes
        }
        if let personalRating = personalRating {
            userData?.personalRating = personalRating
        }
        if let studyProgress = studyProgress {
            userData?.studyProgress = studyProgress
        }
        if incrementViewCount {
            userData?.viewCount += 1
            userData?.lastViewed = Date()
        }
        
        userData?.updatedAt = Date()
        
        do {
            try context.save()
        } catch {
            print("Fehler beim Speichern der UserData: \(error)")
        }
    }
    
    // MARK: - Private Sync Methods
    
    @MainActor
    private func syncCategories(jsonCategories: [EKGCategory], context: ModelContext) async {
        for jsonCategory in jsonCategories {
            let jsonHash = calculateHash(for: jsonCategory)
            
            // Prüfe ob Kategorie bereits existiert
            let predicate = #Predicate<CategoryEntity> { category in
                category.id == jsonCategory.id
            }
            
            let descriptor = FetchDescriptor<CategoryEntity>(predicate: predicate)
            
            do {
                let existing = try context.fetch(descriptor)
                
                if let existingCategory = existing.first {
                    // Prüfe ob Update nötig ist
                    if existingCategory.jsonHash != jsonHash {
                        existingCategory.update(from: jsonCategory, jsonHash: jsonHash)
                        print("📝 Kategorie '\(jsonCategory.name)' aktualisiert")
                    }
                } else {
                    // Neue Kategorie erstellen
                    let newCategory = CategoryEntity(from: jsonCategory, jsonHash: jsonHash)
                    context.insert(newCategory)
                    print("✨ Neue Kategorie '\(jsonCategory.name)' erstellt")
                }
            } catch {
                print("❌ Fehler beim Sync der Kategorie '\(jsonCategory.name)': \(error)")
            }
        }
        
        // Speichere Änderungen
        do {
            try context.save()
        } catch {
            print("❌ Fehler beim Speichern der Kategorien: \(error)")
        }
    }
    
    @MainActor
    private func syncPathologies(jsonPathologies: [EKGPathology], context: ModelContext) async {
        for jsonPathology in jsonPathologies {
            let jsonHash = calculateHash(for: jsonPathology)
            
            // Prüfe ob Pathologie bereits existiert
            let predicate = #Predicate<PathologyEntity> { pathology in
                pathology.id == jsonPathology.id
            }
            
            let descriptor = FetchDescriptor<PathologyEntity>(predicate: predicate)
            
            do {
                let existing = try context.fetch(descriptor)
                
                if let existingPathology = existing.first {
                    // Prüfe ob Update nötig ist (nur Faktendaten, UserData bleibt unberührt)
                    if existingPathology.jsonHash != jsonHash {
                        existingPathology.update(from: jsonPathology, jsonHash: jsonHash)
                        print("📝 Pathologie '\(jsonPathology.name)' aktualisiert")
                    }
                } else {
                    // Neue Pathologie erstellen
                    let newPathology = PathologyEntity(from: jsonPathology, jsonHash: jsonHash)
                    context.insert(newPathology)
                    print("✨ Neue Pathologie '\(jsonPathology.name)' erstellt")
                }
            } catch {
                print("❌ Fehler beim Sync der Pathologie '\(jsonPathology.name)': \(error)")
            }
        }
        
        // Speichere Änderungen
        do {
            try context.save()
        } catch {
            print("❌ Fehler beim Speichern der Pathologien: \(error)")
        }
    }
    
    // MARK: - Helper Methods
    
    private func calculateHash<T: Codable>(for object: T) -> String {
        do {
            let data = try JSONEncoder().encode(object)
            let hash = SHA256.hash(data: data)
            return hash.compactMap { String(format: "%02x", $0) }.joined()
        } catch {
            print("Fehler beim Berechnen des Hash: \(error)")
            return UUID().uuidString
        }
    }
}
