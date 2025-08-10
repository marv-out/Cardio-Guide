import SwiftUI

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
