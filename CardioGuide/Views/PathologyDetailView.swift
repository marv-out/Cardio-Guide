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
            LazyVStack(alignment: .leading, spacing: 0) {
                // Main Content
                VStack(alignment: .leading, spacing: 24) {
                    // Header Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text(pathology.name)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Text(pathology.description)
                            .font(.title3)
                            .foregroundStyle(.secondary)
                            .lineLimit(nil)
                    }
                    .padding(.horizontal, 16)
                    
                    // EKG Images with improved presentation
                    PathologyImageCarousel(
                        imageNames: pathology.imageNames,
                        imageDescriptions: pathology.imageDescriptions ?? []
                    )
                    .background(Color(UIColor.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    
                    // User Actions Bar
                    userActionsBar
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    
                    // EKG-Merkmale (Prominent Display)
                    if let characteristics = pathology.ecgCharacteristics, !characteristics.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "waveform.path.ecg")
                                    .foregroundStyle(.red)
                                    .font(.title2)
                                Text("EKG-Merkmale")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                ForEach(characteristics, id: \.self) { characteristic in
                                    HStack(alignment: .top, spacing: 12) {
                                        Circle()
                                            .fill(.red)
                                            .frame(width: 6, height: 6)
                                            .padding(.top, 8)
                                        
                                        Text(characteristic)
                                            .font(.body)
                                            .foregroundStyle(.primary)
                                            .lineLimit(nil)
                                        
                                        Spacer()
                                    }
                                }
                            }
                        }
                        .padding(20)
                        .background(Color(.systemBackground))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(.systemGray4), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal, 16)
                    }
                    
                    // Collapsible Sections
                    VStack(spacing: 12) {
                        if let definition = pathology.definition {
                            ModernDisclosureGroup(
                                title: "Definition",
                                icon: "book.closed",
                                content: definition
                            )
                        }
                        
                        if let causes = pathology.causes, !causes.isEmpty {
                            ModernDisclosureGroup(
                                title: "Ursachen",
                                icon: "exclamationmark.triangle",
                                listContent: causes
                            )
                        }
                        
                        if let treatment = pathology.treatment {
                            ModernDisclosureGroup(
                                title: "Behandlung",
                                icon: "cross.case",
                                content: treatment
                            )
                        }
                        
                        if let references = pathology.references, !references.isEmpty {
                            ModernDisclosureGroup(
                                title: "Referenzen",
                                icon: "link",
                                references: references
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    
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

// MARK: - Modern Disclosure Group Component

struct ModernDisclosureGroup: View {
    let title: String
    let icon: String
    let content: String?
    let listContent: [String]?
    let references: [String]?
    
    @State private var isExpanded = false
    
    init(title: String, icon: String, content: String) {
        self.title = title
        self.icon = icon
        self.content = content
        self.listContent = nil
        self.references = nil
    }
    
    init(title: String, icon: String, listContent: [String]) {
        self.title = title
        self.icon = icon
        self.content = nil
        self.listContent = listContent
        self.references = nil
    }
    
    init(title: String, icon: String, references: [String]) {
        self.title = title
        self.icon = icon
        self.content = nil
        self.listContent = nil
        self.references = references
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .foregroundStyle(.blue)
                        .font(.title3)
                        .frame(width: 24, height: 24)
                    
                    Text(title)
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isExpanded)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Content
            if isExpanded {
                VStack(alignment: .leading, spacing: 0) {
                    Divider()
                        .padding(.horizontal, 16)
                        .padding(.top, 4)
                    
                    if let content = content {
                        Text(content)
                            .font(.body)
                            .foregroundStyle(.primary)
                            .lineLimit(nil)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 16)
                    }
                    
                    if let listContent = listContent {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(listContent, id: \.self) { item in
                                HStack(alignment: .top, spacing: 12) {
                                    Circle()
                                        .fill(.blue)
                                        .frame(width: 6, height: 6)
                                        .padding(.top, 8)
                                    
                                    Text(item)
                                        .font(.body)
                                        .foregroundStyle(.primary)
                                        .lineLimit(nil)
                                    
                                    Spacer()
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                    }
                    
                    if let references = references {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(references, id: \.self) { reference in
                                if reference.contains("http") {
                                    if let url = extractURL(from: reference) {
                                        Link(reference, destination: url)
                                            .font(.footnote)
                                            .foregroundColor(.blue)
                                            .lineLimit(nil)
                                    } else {
                                        Text(reference)
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(nil)
                                    }
                                } else {
                                    Text(reference)
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(nil)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                    }
                }
                .transition(
                    .asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.95, anchor: .top)),
                        removal: .opacity.combined(with: .scale(scale: 0.95, anchor: .top))
                    )
                )
                .clipped()
            }
        }
        .background(Color(UIColor.systemBackground))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(UIColor.systemGray4), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private func extractURL(from text: String) -> URL? {
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        let matches = detector?.matches(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count))
        
        if let match = matches?.first, let url = match.url {
            return url
        }
        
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
