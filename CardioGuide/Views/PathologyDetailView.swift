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
                // EKG Image Placeholder
                ZStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 200)
                    
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                }
                .cornerRadius(12)
                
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
                    
                    // User Progress Section
                    if userData != nil {
                        userProgressSection
                    }
                    
                    // Content Sections
                    Group {
                        if let definition = pathology.definition {
                            SectionView(title: "Definition", content: definition)
                        }
                        
                        if let causes = pathology.causes, !causes.isEmpty {
                            SectionView(title: "Ursachen", content: causes.joined(separator: "\n• "))
                        }
                        
                        if let characteristics = pathology.ecgCharacteristics, !characteristics.isEmpty {
                            SectionView(title: "EKG-Merkmale", content: characteristics.joined(separator: "\n• "))
                        }
                        
                        if let treatment = pathology.treatment {
                            SectionView(title: "Behandlung", content: treatment)
                        }
                        
                        if let references = pathology.references, !references.isEmpty {
                            SectionView(title: "Referenzen", content: references.joined(separator: "\n"))
                        }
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
            loadUserData()
            // Increment view count
            dataManager.updateUserData(
                pathologyId: pathology.id,
                incrementViewCount: true
            )
        }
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
                        updateRating(star)
                    } label: {
                        Image(systemName: star <= personalRating ? "star.fill" : "star")
                            .foregroundColor(.yellow)
                            .font(.caption)
                    }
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
}
