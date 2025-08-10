import SwiftUI

struct PathologyDetailView: View {
    var pathology: EKGPathology
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Placeholder for EKG image
                ZStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 200)
                    
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                }
                .cornerRadius(12)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(pathology.name)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text(pathology.description)
                        .font(.body)
                    
                    // Additional information sections
                    Group {
                        SectionView(title: "Merkmale", content: "Typische EKG-Merkmale für \(pathology.name) sind hier beschrieben.")
                        
                        SectionView(title: "Klinische Bedeutung", content: "Die klinische Bedeutung und Konsequenzen werden hier erläutert.")
                        
                        SectionView(title: "Behandlung", content: "Behandlungsansätze und Therapieoptionen werden hier beschrieben.")
                    }
                }
                .padding()
            }
        }
        .navigationTitle(pathology.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}
