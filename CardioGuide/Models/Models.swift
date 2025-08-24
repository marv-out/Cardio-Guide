import Foundation
import SwiftUI

// MARK: - Models

// EKG Category Model
public struct EKGCategory: Identifiable, Codable, Hashable {
    public var id: Int
    public var name: String
    public var description: String
    public var imageNames: [String]
    
    public init(id: Int, name: String, description: String, imageNames: [String]) {
        self.id = id
        self.name = name
        self.description = description
        self.imageNames = imageNames
    }
}

// EKG Pathology Model
public struct EKGPathology: Identifiable, Codable, Hashable {
    public var id: Int
    public var name: String
    public var description: String
    public var categoryId: Int
    public var imageNames: [String]
    public var imageDescriptions: [String]?
    
    // Detaillierte Informationen
    public var definition: String?
    public var causes: [String]?
    public var ecgCharacteristics: [String]?
    public var treatment: String?
    public var references: [String]?
    
    public init(id: Int, name: String, description: String, categoryId: Int, imageNames: [String],
                imageDescriptions: [String]? = nil, definition: String? = nil, causes: [String]? = nil, ecgCharacteristics: [String]? = nil,
                treatment: String? = nil, references: [String]? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.categoryId = categoryId
        self.imageNames = imageNames
        self.imageDescriptions = imageDescriptions
        self.definition = definition
        self.causes = causes
        self.ecgCharacteristics = ecgCharacteristics
        self.treatment = treatment
        self.references = references
    }
}

// MARK: - Sample Data
public struct SampleData {
    // Sample categories
    public static let categories: [EKGCategory] = [
        EKGCategory(id: 1, name: "Rhythmusstörungen", description: "Verschiedene Arten von Herzrhythmusstörungen", imageNames: ["rhythm"]),
        EKGCategory(id: 2, name: "Schenkelblöcke", description: "Störungen der Erregungsleitung in den Ventrikeln", imageNames: ["block"]),
        EKGCategory(id: 3, name: "Ischämie", description: "Zeichen der Minderdurchblutung des Herzmuskels", imageNames: ["ischemia"]),
        EKGCategory(id: 4, name: "Hypertrophie", description: "Verdickung des Herzmuskels", imageNames: ["hypertrophy"]),
        EKGCategory(id: 5, name: "Elektrolytstörungen", description: "EKG-Veränderungen bei Elektrolytverschiebungen", imageNames: ["electrolyte"])
    ]
    
    // Sample pathologies
    public static let pathologies: [EKGPathology] = [
        // Rhythmusstörungen
        EKGPathology(id: 101, name: "Sinustachykardie", description: "Erhöhte Herzfrequenz über 100/min", categoryId: 1, imageNames: []),
        EKGPathology(id: 102, name: "Sinusbradykardie", description: "Verlangsamte Herzfrequenz unter 60/min", categoryId: 1, imageNames: []),
        EKGPathology(id: 103, name: "Vorhofflimmern", description: "Unregelmäßige atriale Aktivität", categoryId: 1, imageNames: []),
        EKGPathology(id: 104, name: "Vorhofflattern", description: "Regelmäßige atriale Tachykardie", categoryId: 1, imageNames: []),
        EKGPathology(id: 105, name: "AV-Block", description: "Störung der Überleitung zwischen Vorhof und Kammer", categoryId: 1, imageNames: []),
        
        // Schenkelblöcke
        EKGPathology(id: 201, name: "Linksschenkelblock", description: "Verzögerte Erregungsleitung im linken Ventrikel", categoryId: 2, imageNames: []),
        EKGPathology(id: 202, name: "Rechtsschenkelblock", description: "Verzögerte Erregungsleitung im rechten Ventrikel", categoryId: 2, imageNames: []),
        EKGPathology(id: 203, name: "Bifaszikulärer Block", description: "Kombination aus Rechtsschenkelblock und linksanteriorem/linksposteriorem Hemiblock", categoryId: 2, imageNames: []),
        
        // Ischämie
        EKGPathology(id: 301, name: "ST-Hebungsinfarkt", description: "Akuter Myokardinfarkt mit ST-Strecken-Hebung", categoryId: 3, imageNames: []),
        EKGPathology(id: 302, name: "Nicht-ST-Hebungsinfarkt", description: "Myokardinfarkt ohne ST-Strecken-Hebung", categoryId: 3, imageNames: []),
        EKGPathology(id: 303, name: "Koronare Ischämie", description: "Reversible Minderdurchblutung des Herzmuskels", categoryId: 3, imageNames: []),
        
        // Hypertrophie
        EKGPathology(id: 401, name: "Linksventrikuläre Hypertrophie", description: "Verdickung des linken Ventrikels", categoryId: 4, imageNames: []),
        EKGPathology(id: 402, name: "Rechtsventrikuläre Hypertrophie", description: "Verdickung des rechten Ventrikels", categoryId: 4, imageNames: []),
        
        // Elektrolytstörungen
        EKGPathology(id: 501, name: "Hyperkaliämie", description: "Erhöhter Kaliumspiegel im Blut", categoryId: 5, imageNames: []),
        EKGPathology(id: 502, name: "Hypokaliämie", description: "Erniedrigter Kaliumspiegel im Blut", categoryId: 5, imageNames: []),
        EKGPathology(id: 503, name: "Hyperkalzämie", description: "Erhöhter Kalziumspiegel im Blut", categoryId: 5, imageNames: []),
        EKGPathology(id: 504, name: "Hypokalzämie", description: "Erniedrigter Kalziumspiegel im Blut", categoryId: 5, imageNames: [])
    ]
    
    // Helper function to get pathologies by category
    public static func pathologiesForCategory(withId id: Int) -> [EKGPathology] {
        return pathologies.filter { $0.categoryId == id }
    }
}
