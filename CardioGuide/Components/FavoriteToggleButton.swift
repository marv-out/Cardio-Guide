import SwiftUI
import UIKit

struct FavoriteToggleButton: View {
    let pathologyId: Int
    @StateObject private var dataManager = DataSyncManager.shared
    @State private var isFavorite = false
    @State private var isAnimating = false
    
    var body: some View {
        Button(action: toggleFavorite) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .foregroundColor(isFavorite ? .red : .secondary)
                .font(.title2)
                .scaleEffect(isAnimating ? 1.3 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isAnimating)
        }
        .buttonStyle(.plain)
        .onAppear {
            loadFavoriteStatus()
        }
    }
    
    private func loadFavoriteStatus() {
        if let userData = dataManager.getUserData(for: pathologyId) {
            isFavorite = userData.isFavorite
        } else {
            isFavorite = false
        }
    }
    
    private func toggleFavorite() {
        // Animation starten
        isAnimating = true
        
        // Favoriten-Status umschalten
        isFavorite.toggle()
        
        // UserData aktualisieren
        dataManager.updateUserData(
            pathologyId: pathologyId,
            isFavorite: isFavorite
        )
        
        // Animation nach kurzer Zeit zurücksetzen
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            isAnimating = false
        }
        
        // Haptic Feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
}

// MARK: - Preview

#Preview {
    HStack {
        FavoriteToggleButton(pathologyId: 1)
        FavoriteToggleButton(pathologyId: 2)
    }
    .padding()
}
