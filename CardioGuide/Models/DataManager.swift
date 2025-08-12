import Foundation

class EKGDataManager {
    static let shared = EKGDataManager()
    
    private init() {}
    
    // MARK: - JSON Loading
    
    func loadCategories() -> [EKGCategory] {
        if let categories = loadJSON(filename: "categories", type: [EKGCategory].self) {
            return categories
        }
        // Fallback auf Sample-Daten, wenn JSON nicht geladen werden kann
        return SampleData.categories
    }
    
    func loadPathologies() -> [EKGPathology] {
        if let pathologies = loadJSON(filename: "pathologies", type: [EKGPathology].self) {
            return pathologies
        }
        // Fallback auf Sample-Daten, wenn JSON nicht geladen werden kann
        return SampleData.pathologies
    }
    
    // MARK: - Helper Methods
    
    func pathologiesForCategory(withId id: Int) -> [EKGPathology] {
        return loadPathologies().filter { $0.categoryId == id }
    }
    
    // MARK: - Private Methods
    
    private func loadJSON<T: Decodable>(filename: String, type: T.Type) -> T? {
        if let url = Bundle.main.url(forResource: filename, withExtension: "json") {
            do {
                let data = try Data(contentsOf: url)
                let decoder = JSONDecoder()
                return try decoder.decode(T.self, from: data)
            } catch {
                print("Fehler beim Laden von \(filename).json: \(error)")
            }
        } else {
            print("Datei \(filename).json nicht gefunden")
        }
        return nil
    }
}
