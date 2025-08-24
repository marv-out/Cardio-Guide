import SwiftUI
import Foundation

struct CategoryCardView: View {
    var category: EKGCategory
    @Environment(\.colorScheme) private var colorScheme
    
    // Farbe basierend auf der Kategorie-ID zuweisen
    private var categoryColor: Color {
        let colors: [Color] = [
            .red,
            .orange,
            .pink,
            .purple,
            .blue,
            .green
        ]
        let index = (category.id - 1) % colors.count
        return colors[index]
    }
    
    // Icon basierend auf der Kategorie-ID zuweisen
    private var categoryIcon: String {
        let icons = [
            "waveform.path.ecg", 
            "bolt.horizontal", 
            "heart.fill", 
            "arrow.up.heart", 
            "bolt.shield", 
            "pill"
        ]
        let index = (category.id - 1) % icons.count
        return icons[index]
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Icon in einem Kreis
            HStack {
                Spacer()
                ZStack {
                    Circle()
                        .fill(categoryColor.opacity(0.15))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: categoryIcon)
                        .font(.system(size: 36, weight: .medium))
                        .foregroundColor(categoryColor)
                        .symbolRenderingMode(.hierarchical)
                        .accessibilityHidden(true)
                }
                Spacer()
            }
            .padding(.top, 8)
            
            // Kategoriename
            Text(category.name)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(colorScheme == .dark ? .white : .primary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: 44)
                .padding(.horizontal, 8)
                .padding(.bottom, 12)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(height: 180)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color(UIColor.systemGray6) : .white)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(category.name) Kategorie")
    }
}
