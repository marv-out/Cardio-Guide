import SwiftUI
import Foundation

struct CategoryCardView: View {
    var category: EKGCategory
    
    // Farbe basierend auf der Kategorie-ID zuweisen
    private var categoryColor: Color {
        let colors: [Color] = [.red, .orange, .pink, .purple, .blue, .green]
        let index = (category.id - 1) % colors.count
        return colors[index]
    }
    
    // Icon basierend auf der Kategorie-ID zuweisen
    private var categoryIcon: String {
        let icons = ["waveform.path.ecg", "bolt.horizontal", "heart.fill", "arrow.up.heart", "bolt.shield", "pill"]
        let index = (category.id - 1) % icons.count
        return icons[index]
    }
    
    var body: some View {
        VStack {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(categoryColor.opacity(0.2))
                    .frame(height: 120)
                
                Image(systemName: categoryIcon)
                    .font(.system(size: 40))
                    .foregroundColor(categoryColor)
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
