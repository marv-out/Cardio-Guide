import SwiftUI

/// SwiftUI View für die einheitliche Anzeige von Pathologie-Bildern
/// Unterstützt automatische Fallbacks und Platzhalter
struct PathologyImageView: View {
    let imageName: String
    let aspectRatio: ContentMode
    let cornerRadius: CGFloat
    
    init(imageName: String, 
         aspectRatio: ContentMode = .fit, 
         cornerRadius: CGFloat = 8) {
        self.imageName = imageName
        self.aspectRatio = aspectRatio
        self.cornerRadius = cornerRadius
    }
    
    var body: some View {
        Group {
            if let image = ImageManager.shared.getImage(named: imageName) {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: aspectRatio)
            } else {
                // Fallback: EKG-Platzhalter
                PlaceholderImageView()
                    .onAppear {
                        print("❌ PathologyImageView: Zeige Platzhalter für: \(imageName)")
                        
                        // Direkter Test: Kann UIImage das Asset laden?
                        if UIImage(named: imageName) != nil {
                            print("✅ Direkter UIImage-Test erfolgreich für: \(imageName)")
                        } else {
                            print("❌ Direkter UIImage-Test fehlgeschlagen für: \(imageName)")
                        }
                    }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

/// Platzhalter-View für fehlende Bilder
struct PlaceholderImageView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(
                LinearGradient(
                    colors: [Color.gray.opacity(0.2), Color.gray.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                VStack(spacing: 8) {
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 32, weight: .light))
                        .foregroundColor(.gray)
                    
                    Text("EKG-Bild")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .aspectRatio(16/9, contentMode: .fit)
    }
}

/// Carousel-View für mehrere Pathologie-Bilder
struct PathologyImageCarousel: View {
    let imageNames: [String]
    @State private var selectedImageIndex = 0
    
    var body: some View {
        VStack(spacing: 12) {
            if !imageNames.isEmpty {
                let _ = print("🎠 PathologyImageCarousel: Rendere \(imageNames.count) Bilder: \(imageNames)")
                // Haupt-Bildanzeige
                TabView(selection: $selectedImageIndex) {
                    ForEach(Array(imageNames.enumerated()), id: \.offset) { index, imageName in
                        PathologyImageView(
                            imageName: imageName,
                            aspectRatio: .fit,
                            cornerRadius: 12
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
                .frame(height: 200)
                
                // Bild-Indikator (falls mehr als ein Bild)
                if imageNames.count > 1 {
                    HStack(spacing: 8) {
                        ForEach(Array(imageNames.enumerated()), id: \.offset) { index, imageName in
                            Button {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    selectedImageIndex = index
                                }
                            } label: {
                                PathologyImageView(
                                    imageName: imageName,
                                    aspectRatio: .fill,
                                    cornerRadius: 6
                                )
                                .frame(width: 60, height: 40)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(
                                            selectedImageIndex == index ? Color.blue : Color.clear,
                                            lineWidth: 2
                                        )
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            } else {
                // Fallback: Kein Bild verfügbar
                PlaceholderImageView()
                    .frame(height: 200)
            }
        }
    }
}

// MARK: - Preview

#Preview("Einzelnes Bild") {
    VStack(spacing: 20) {
        PathologyImageView(imageName: "sinustachykardie_1")
            .frame(height: 200)
        
        PathologyImageView(imageName: "nicht_existierendes_bild")
            .frame(height: 200)
    }
    .padding()
}

#Preview("Bild-Carousel") {
    PathologyImageCarousel(imageNames: [
        "sinustachykardie_1",
        "sinustachykardie_2",
        "nicht_existierendes_bild"
    ])
    .padding()
}
