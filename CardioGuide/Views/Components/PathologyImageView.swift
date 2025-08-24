import SwiftUI
import UIKit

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

/// Carousel-View für mehrere Pathologie-Bilder mit Navigation, Vollbild und statischen Bildunterschriften
struct PathologyImageCarousel: View {
    let imageNames: [String]
    let imageDescriptions: [String]
    @State private var selectedImageIndex = 0
    @State private var showingFullscreen = false
    
    var body: some View {
        VStack(spacing: 16) {
            if !imageNames.isEmpty {
                // Haupt-Bildanzeige (größer)
                TabView(selection: $selectedImageIndex) {
                    ForEach(Array(imageNames.enumerated()), id: \.offset) { index, imageName in
                        PathologyImageView(
                            imageName: imageName,
                            aspectRatio: .fit,
                            cornerRadius: 12
                        )
                        .onTapGesture {
                            showingFullscreen = true
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
                .frame(height: 300) // Größer: 200 → 300
                

            } else {
                // Fallback: Kein Bild verfügbar
                PlaceholderImageView()
                    .frame(height: 300)
            }
        }
        .fullScreenCover(isPresented: $showingFullscreen) {
            FullscreenImageView(
                imageNames: imageNames,
                imageDescriptions: imageDescriptions,
                initialIndex: selectedImageIndex
            )
        }
    }
}

/// Vollbild-Ansicht für Pathologie-Bilder mit Swipe-Navigation
struct FullscreenImageView: View {
    let imageNames: [String]
    let imageDescriptions: [String]
    let initialIndex: Int
    @State private var currentIndex: Int
    @Environment(\.dismiss) private var dismiss
    
    init(imageNames: [String], imageDescriptions: [String] = [], initialIndex: Int = 0) {
        self.imageNames = imageNames
        self.imageDescriptions = imageDescriptions
        self.initialIndex = initialIndex
        self._currentIndex = State(initialValue: initialIndex)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(UIColor.systemBackground).ignoresSafeArea()
                
                if !imageNames.isEmpty {
                    TabView(selection: $currentIndex) {
                        ForEach(Array(imageNames.enumerated()), id: \.offset) { index, imageName in
                            ZoomableImageView(imageName: imageName)
                                .tag(index)
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    
                    // Bild-Indikator und Beschreibung
                    VStack {
                        Spacer()
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 12) {
                                // Bildbeschreibung (falls vorhanden)
                                if currentIndex < imageDescriptions.count && !imageDescriptions[currentIndex].isEmpty {
                                    ScrollView {
                                        HStack {
                                            Text(imageDescriptions[currentIndex])
                                                .font(.caption)
                                                .foregroundColor(.primary)
                                                .multilineTextAlignment(.leading)
                                            Spacer()
                                        }
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                    }
                                    .frame(maxWidth: .infinity, maxHeight: 120) // Feste Breite und maximale Höhe
                                    .background(Color(UIColor.systemBackground).opacity(0.9))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color(UIColor.separator), lineWidth: 1)
                                    )
                                    .cornerRadius(12)
                                }
                                
                                // Seitenindikator
                                Text("\(currentIndex + 1) von \(imageNames.count)")
                                    .foregroundColor(.primary)
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color(UIColor.systemBackground).opacity(0.9))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color(UIColor.separator), lineWidth: 1)
                                    )
                                    .cornerRadius(12)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 50)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fertig") {
                        dismiss()
                    }
                    .foregroundColor(.primary)
                }
            }
        }
    }
}

// MARK: - ZoomableImageView
struct ZoomableImageView: View {
    let imageName: String
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    var body: some View {
        GeometryReader { geometry in
            VStack {
                Spacer()
                ZStack {
                    if let image = ImageManager.shared.getImage(named: imageName) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .scaleEffect(scale)
                            .offset(offset)
                            .clipped()
                        .gesture(
                            SimultaneousGesture(
                                // Pinch-to-Zoom Gesture
                                MagnificationGesture()
                                    .onChanged { value in
                                        let delta = value / lastScale
                                        lastScale = value
                                        let newScale = scale * delta
                                        scale = min(max(newScale, 1.0), 4.0) // Zoom zwischen 1x und 4x
                                    }
                                    .onEnded { _ in
                                        lastScale = 1.0
                                        if scale < 1.0 {
                                            withAnimation(.spring()) {
                                                scale = 1.0
                                                offset = .zero
                                            }
                                        }
                                    },
                                
                                // Pan Gesture (nur wenn gezoomt)
                                DragGesture()
                                    .onChanged { value in
                                        if scale > 1.0 {
                                            let newOffset = CGSize(
                                                width: lastOffset.width + value.translation.width,
                                                height: lastOffset.height + value.translation.height
                                            )
                                            
                                            // Begrenze das Panning auf die Bildgrenzen
                                            let maxOffsetX = (geometry.size.width * (scale - 1)) / 2
                                            let maxOffsetY = (geometry.size.height * (scale - 1)) / 2
                                            
                                            offset = CGSize(
                                                width: min(max(newOffset.width, -maxOffsetX), maxOffsetX),
                                                height: min(max(newOffset.height, -maxOffsetY), maxOffsetY)
                                            )
                                        }
                                    }
                                    .onEnded { _ in
                                        lastOffset = offset
                                    }
                            )
                        )
                        .onTapGesture(count: 2) {
                            // Doppeltipp zum Zurücksetzen
                            withAnimation(.spring()) {
                                scale = 1.0
                                offset = .zero
                                lastOffset = .zero
                            }
                        }
                    } else {
                        PlaceholderImageView()
                            .aspectRatio(contentMode: .fit)
                    }
                }
                Spacer()
            }
        }
    }
}

// MARK: - Previews
#Preview("Einzelnes Bild") {
    VStack(spacing: 20) {
        PathologyImageView(imageName: "sinustachykardie_1")
            .frame(height: 200)
        
        PathologyImageView(imageName: "nicht_existierendes_bild")
            .frame(height: 200)
    }
    .padding()
}

#Preview {
    PathologyImageView(imageName: "rsb_1")
        .frame(width: 200, height: 150)
        .padding()
}

#Preview("Bild-Carousel") {
    PathologyImageCarousel(
        imageNames: [
            "sinustachykardie_1",
            "sinustachykardie_2",
            "nicht_existierendes_bild"
        ],
        imageDescriptions: [
            "Typisches EKG-Bild einer Sinustachykardie mit Frequenz >100/min",
            "Sinustachykardie im 12-Kanal-EKG",
            "Platzhalter-Beschreibung"
        ]
    )
    .padding()
}
