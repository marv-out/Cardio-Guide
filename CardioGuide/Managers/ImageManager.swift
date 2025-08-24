import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Zentrale Bildverwaltung für die CardioGuide App
/// Unterstützt sowohl Bundle-Bilder als auch dynamisch heruntergeladene Bilder
class ImageManager {
    static let shared = ImageManager()
    
    private init() {}
    
    // MARK: - Public Methods
    
    /// Lädt ein Bild basierend auf dem Namen
    /// - Parameter imageName: Name des Bildes (ohne Dateierweiterung)
    /// - Returns: UIImage falls gefunden, sonst nil
    func getImage(named imageName: String) -> UIImage? {
        print("🔍 ImageManager: Suche Bild: \(imageName)")
        
        // 1. Erst im App Bundle suchen (statische Bilder)
        if let bundleImage = UIImage(named: imageName) {
            print("✅ ImageManager: Bild im Bundle gefunden: \(imageName)")
            return bundleImage
        } else {
            print("❌ ImageManager: Bild nicht im Bundle gefunden: \(imageName)")
        }
        
        // 2. Dann im Documents Directory suchen (heruntergeladene Bilder)
        if let documentsImage = loadImageFromDocuments(named: imageName) {
            print("✅ ImageManager: Bild in Documents gefunden: \(imageName)")
            return documentsImage
        } else {
            print("❌ ImageManager: Bild nicht in Documents gefunden: \(imageName)")
        }
        
        // 3. Fallback: Kein Bild gefunden
        print("❌ ImageManager: Kein Bild gefunden für: \(imageName)")
        return nil
    }
    
    /// Speichert ein Bild im Documents Directory
    /// - Parameters:
    ///   - image: Das zu speichernde Bild
    ///   - imageName: Name unter dem das Bild gespeichert werden soll
    /// - Returns: true bei Erfolg, false bei Fehler
    @discardableResult
    func saveImageToDocuments(_ image: UIImage, named imageName: String) -> Bool {
        guard let data = image.pngData() else {
            print("❌ ImageManager: Konnte Bild nicht in PNG konvertieren")
            return false
        }
        
        let imagePath = getDocumentsImagePath(for: imageName)
        
        do {
            try data.write(to: imagePath)
            print("✅ ImageManager: Bild gespeichert: \(imageName)")
            return true
        } catch {
            print("❌ ImageManager: Fehler beim Speichern von \(imageName): \(error)")
            return false
        }
    }
    
    /// Löscht ein Bild aus dem Documents Directory
    /// - Parameter imageName: Name des zu löschenden Bildes
    /// - Returns: true bei Erfolg, false bei Fehler
    @discardableResult
    func deleteImageFromDocuments(named imageName: String) -> Bool {
        let imagePath = getDocumentsImagePath(for: imageName)
        
        do {
            try FileManager.default.removeItem(at: imagePath)
            print("✅ ImageManager: Bild gelöscht: \(imageName)")
            return true
        } catch {
            print("❌ ImageManager: Fehler beim Löschen von \(imageName): \(error)")
            return false
        }
    }
    
    /// Prüft ob ein Bild verfügbar ist (Bundle oder Documents)
    /// - Parameter imageName: Name des Bildes
    /// - Returns: true falls verfügbar
    func imageExists(named imageName: String) -> Bool {
        return getImage(named: imageName) != nil
    }
    
    // MARK: - Private Methods
    
    private func loadImageFromDocuments(named imageName: String) -> UIImage? {
        let imagePath = getDocumentsImagePath(for: imageName)
        
        guard FileManager.default.fileExists(atPath: imagePath.path) else {
            return nil
        }
        
        do {
            let data = try Data(contentsOf: imagePath)
            return UIImage(data: data)
        } catch {
            print("❌ ImageManager: Fehler beim Laden von \(imageName): \(error)")
            return nil
        }
    }
    
    private func getDocumentsImagePath(for imageName: String) -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, 
                                                   in: .userDomainMask)[0]
        return documentsPath.appendingPathComponent("\(imageName).png")
    }
    
    // MARK: - Utility Methods
    
    /// Gibt die Größe aller gespeicherten Bilder im Documents Directory zurück
    /// - Returns: Größe in Bytes
    func getTotalImageSize() -> Int64 {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, 
                                                   in: .userDomainMask)[0]
        var totalSize: Int64 = 0
        
        do {
            let files = try FileManager.default.contentsOfDirectory(at: documentsPath, 
                                                                  includingPropertiesForKeys: [.fileSizeKey])
            
            for file in files where file.pathExtension.lowercased() == "png" {
                let fileSize = try file.resourceValues(forKeys: [.fileSizeKey])
                totalSize += Int64(fileSize.fileSize ?? 0)
            }
        } catch {
            print("❌ ImageManager: Fehler beim Berechnen der Bildgröße: \(error)")
        }
        
        return totalSize
    }
    
    /// Löscht alle Bilder aus dem Documents Directory
    func clearAllImages() {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, 
                                                   in: .userDomainMask)[0]
        
        do {
            let files = try FileManager.default.contentsOfDirectory(at: documentsPath, 
                                                                  includingPropertiesForKeys: nil)
            
            for file in files where file.pathExtension.lowercased() == "png" {
                try FileManager.default.removeItem(at: file)
            }
            
            print("✅ ImageManager: Alle Bilder gelöscht")
        } catch {
            print("❌ ImageManager: Fehler beim Löschen aller Bilder: \(error)")
        }
    }
}
