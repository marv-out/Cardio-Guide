import SwiftUI

struct PathologyDetailView: View {
    var pathology: EKGPathology
    @StateObject private var dataManager = DataSyncManager.shared
    @State private var userData: UserPathologyData?
    @State private var showingNotesSheet = false
    @State private var personalNotes = ""
    @State private var personalRating: Int = 0
    @State private var studyProgress: StudyProgress = .notStarted
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // EKG Images
                PathologyImageCarousel(
                    imageNames: pathology.imageNames,
                    imageDescriptions: pathology.imageDescriptions ?? []
                )
                
                // User Actions Bar
                userActionsBar
                
                VStack(alignment: .leading, spacing: 16) {
                    // Pathology Info
                    VStack(alignment: .leading, spacing: 8) {
                        Text(pathology.name)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text(pathology.description)
                            .font(.body)
                    }
                    
                    // EKG-Merkmale (immer sichtbar)
                    if let characteristics = pathology.ecgCharacteristics, !characteristics.isEmpty {
                        SectionView(title: "EKG-Merkmale", content: characteristics.joined(separator: "\n• "))
                    }
                    
                    // Ausklappbare Sektionen
                    Group {
                        if let definition = pathology.definition {
                            DisclosureGroup("Definition") {
                                Text(definition)
                                    .font(.body)
                                    .padding(.top, 8)
                            }
                            .padding(.vertical, 4)
                        }
                        
                        if let causes = pathology.causes, !causes.isEmpty {
                            DisclosureGroup("Ursachen") {
                                VStack(alignment: .leading, spacing: 4) {
                                    ForEach(causes, id: \.self) { cause in
                                        HStack(alignment: .top) {
                                            Text("•")
                                                .font(.body)
                                            Text(cause)
                                                .font(.body)
                                        }
                                    }
                                }
                                .padding(.top, 8)
                            }
                            .padding(.vertical, 4)
                        }
                        
                        if let treatment = pathology.treatment {
                            DisclosureGroup("Behandlung") {
                                Text(treatment)
                                    .font(.body)
                                    .padding(.top, 8)
                            }
                            .padding(.vertical, 4)
                        }
                        
                        if let references = pathology.references, !references.isEmpty {
                            DisclosureGroup("Referenzen") {
                                VStack(alignment: .leading, spacing: 8) {
                                    ForEach(references, id: \.self) { reference in
                                        if reference.contains("http") {
                                            if let url = extractURL(from: reference) {
                                                Link(reference, destination: url)
                                                    .font(.caption)
                                                    .foregroundColor(.blue)
                                            } else {
                                                Text(reference)
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                        } else {
                                            Text(reference)
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                }
                                .padding(.top, 8)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    
                    // User Progress Section
                    if userData != nil {
                        userProgressSection
                    }
                }
                .padding()
            }
        }
        .navigationTitle(pathology.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                FavoriteToggleButton(pathologyId: pathology.id)
            }
        }
        .sheet(isPresented: $showingNotesSheet) {
            NotesEditView(
                notes: $personalNotes,
                onSave: saveNotes
            )
        }
        .onAppear {
            print("🚀 PathologyDetailView onAppear: \(pathology.name)")
            print("🖼️ Pathology imageNames: \(pathology.imageNames)")
            loadUserData()
            incrementViewCount()        }
    }
    
    // MARK: - User Actions Bar
    
    private var userActionsBar: some View {
        HStack(spacing: 16) {
            // Study Progress Picker
            Menu {
                ForEach(StudyProgress.allCases, id: \.self) { progress in
                    Button(progress.displayName) {
                        updateStudyProgress(progress)
                    }
                }
            } label: {
                HStack {
                    Image(systemName: progressIcon(for: studyProgress))
                        .foregroundColor(progressColor(for: studyProgress))
                    Text(studyProgress.displayName)
                        .font(.caption)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(8)
            }
            
            // Rating Stars
            HStack(spacing: 4) {
                ForEach(1...5, id: \.self) { star in
                    Button {
                        if personalRating == star {
                            // If tapping the same star, reset to 0
                            updateRating(0)
                        } else {
                            updateRating(star)
                        }
                    } label: {
                        Image(systemName: star <= personalRating ? "star.fill" : "star")
                            .foregroundColor(.yellow)
                            .font(.caption)
                    }
                }
                
                // Clear rating button (only show if rating > 0)
                if personalRating > 0 {
                    Button {
                        updateRating(0)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                            .font(.caption2)
                    }
                    .padding(.leading, 4)
                }
            }
            
            Spacer()
            
            // Notes Button
            Button {
                showingNotesSheet = true
            } label: {
                Image(systemName: personalNotes.isEmpty ? "note" : "note.text")
                    .foregroundColor(personalNotes.isEmpty ? .secondary : .blue)
            }
        }
        .padding(.horizontal)
    }
    
    // MARK: - User Progress Section
    
    private var userProgressSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Dein Fortschritt")
                .font(.headline)
            
            HStack {
                if let userData = userData {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Aufrufe: \(userData.viewCount)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        if let lastViewed = userData.lastViewed {
                            Text("Zuletzt: \(lastViewed, style: .relative)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    if !personalNotes.isEmpty {
                        Text("\(personalNotes.count) Zeichen Notizen")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.05))
        .cornerRadius(8)
    }
    
    // MARK: - Helper Methods
    
    private func loadUserData() {
        userData = dataManager.getUserData(for: pathology.id)
        
        if let userData = userData {
            personalNotes = userData.notes
            personalRating = userData.personalRating ?? 0
            studyProgress = userData.studyProgress
        }
    }
    
    private func updateStudyProgress(_ progress: StudyProgress) {
        studyProgress = progress
        dataManager.updateUserData(
            pathologyId: pathology.id,
            studyProgress: progress
        )
        loadUserData()
    }
    
    private func updateRating(_ rating: Int) {
        personalRating = rating
        dataManager.updateUserData(
            pathologyId: pathology.id,
            personalRating: rating
        )
        loadUserData()
    }
    
    private func saveNotes() {
        dataManager.updateUserData(
            pathologyId: pathology.id,
            notes: personalNotes
        )
        loadUserData()
    }
    
    private func incrementViewCount() {
        dataManager.updateUserData(
            pathologyId: pathology.id,
            incrementViewCount: true
        )
    }
    
    private func progressIcon(for progress: StudyProgress) -> String {
        switch progress {
        case .notStarted: return "circle"
        case .inProgress: return "circle.lefthalf.filled"
        case .completed: return "checkmark.circle"
        case .mastered: return "star.circle.fill"
        }
    }
    
    private func progressColor(for progress: StudyProgress) -> Color {
        switch progress {
        case .notStarted: return .secondary
        case .inProgress: return .blue
        case .completed: return .green
        case .mastered: return .purple
        }
    }
    
    private func extractURL(from text: String) -> URL? {
        // Look for URLs in the text
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        let matches = detector?.matches(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count))
        
        if let match = matches?.first, let url = match.url {
            return url
        }
        
        // Try to construct URL from common patterns
        if text.contains("doi:") {
            let doiPattern = "doi:([0-9a-zA-Z./\\-_]+)"
            if let regex = try? NSRegularExpression(pattern: doiPattern),
               let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
               let doiRange = Range(match.range(at: 1), in: text) {
                let doi = String(text[doiRange])
                return URL(string: "https://doi.org/\(doi)")
            }
        }
        
        return nil
    }
}

// MARK: - References Section View

struct ReferencesSectionView: View {
    let title: String
    let references: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(references.enumerated()), id: \.offset) { index, reference in
                    ReferenceItemView(reference: reference, index: index + 1)
                }
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.05))
        .cornerRadius(8)
    }
}

struct ReferenceItemView: View {
    let reference: String
    let index: Int
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("\(index).")
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 20, alignment: .leading)
            
            if let url = extractURL(from: reference) {
                // Tappable link if URL found
                Button {
                    openURL(url)
                } label: {
                    Text(reference)
                        .font(.caption)
                        .foregroundColor(.blue)
                        .underline()
                        .multilineTextAlignment(.leading)
                }
                .buttonStyle(PlainButtonStyle())
            } else if containsPotentialLink(reference) {
                // Fallback for references that might be searchable
                Button {
                    searchReference(reference)
                } label: {
                    Text(reference)
                        .font(.caption)
                        .foregroundColor(.blue)
                        .underline()
                        .multilineTextAlignment(.leading)
                }
                .buttonStyle(PlainButtonStyle())
            } else {
                // Plain text for non-linkable references
                Text(reference)
                    .font(.caption)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
            }
            
            Spacer()
        }
    }
    
    private func extractURL(from text: String) -> URL? {
        // Look for URLs in the text
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        let matches = detector?.matches(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count))
        
        if let match = matches?.first, let url = match.url {
            return url
        }
        
        // Try to construct URL from common patterns
        if text.contains("doi:") {
            let doiPattern = "doi:([0-9a-zA-Z./\\-_]+)"
            if let regex = try? NSRegularExpression(pattern: doiPattern),
               let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
               let doiRange = Range(match.range(at: 1), in: text) {
                let doi = String(text[doiRange])
                return URL(string: "https://doi.org/\(doi)")
            }
        }
        
        return nil
    }
    
    private func containsPotentialLink(_ text: String) -> Bool {
        // Check if reference contains patterns that suggest it's searchable
        return text.contains("et al.") || 
               text.contains("Journal") || 
               text.contains("doi:") ||
               text.contains("PMID:") ||
               text.contains("ISBN:") ||
               text.lowercased().contains("textbook") ||
               text.lowercased().contains("edition")
    }
    
    private func openURL(_ url: URL) {
        #if os(iOS)
        UIApplication.shared.open(url)
        #elseif os(macOS)
        NSWorkspace.shared.open(url)
        #endif
    }
    
    private func searchReference(_ reference: String) {
        // Create a Google Scholar search URL
        let searchQuery = reference.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let scholarURL = "https://scholar.google.com/scholar?q=\(searchQuery)"
        
        if let url = URL(string: scholarURL) {
            openURL(url)
        }
    }
}
