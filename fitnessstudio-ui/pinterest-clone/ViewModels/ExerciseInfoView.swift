import Foundation
import SwiftUI
import CoreGraphics

struct ExerciseInfoView: View {
    let exercise: Exercise
    let exercises: [Exercise]
    let onDelete: (() -> Void)?
    
    private var exerciseOwnerUsername: String? {
        // ako nema korisnika, samo vrati ono što je došlo iz backend-a
        guard let currentId = authService.currentUser?.id else {
            return exercise.ownerUsername
        }
        
        // ako je to MOJA vježba → ne prikazuj ništa
        if exercise.userId == Int64(currentId) {
            return nil
        }
        
        // za tuđe – prikaži username (ako postoji)
        return exercise.ownerUsername
    }
    private func displayName(for comment: Comment) -> String? {
        // ako nemamo ulogovanog usera → prikaži šta god dođe s API-a
        guard let currentId = authService.currentUser?.id else {
            return comment.ownerUsername ?? (comment.ownerUsername ?? nil)
        }
        
        // ako je to moj komentar → ne prikazuj ništa
        if comment.userId == Int64(currentId) {
            return nil
        }
        
        // za tuđe komentare – prikaži username/autora
        return comment.ownerUsername ?? comment.ownerUsername
    }
    
    @State private var relatedExercises: [Exercise] = []
    @State private var isLoadingComments = true
    @State private var isLoadingWorkoutPlans = true
    @State private var comments: [Comment] = []
    @State private var newComment: String = ""
    @State private var isAddingComment: Bool = false
    @State private var showSaveSheet: Bool = false
    
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteAlert = false
    @State private var isDeleting = false
    
    private let spacing: CGFloat = 10
    
    private let gridColumns: [GridItem] = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]
    
    private let commentService = CommentService()
    private let workoutPlanService = WorkoutPlanService()
    @StateObject private var authService = AuthService.shared
    
    private var canDelete: Bool {
        // prvo otvori optional, ako nema usera → nema brisanja
        guard let currentUserId = authService.currentUser?.id else {
            return false
        }
        
        // sad imaš Int (currentUserId) i Int64 (exercise.userId) → kastuj na isti tip
        return exercise.userId == Int64(currentUserId)
    }
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    
                    // MARK: - Hero slika + naslov
                    ZStack(alignment: .bottomLeading) {
                        AsyncImage(url: URL(string: exercise.imageUrl)) { image in
                            image
                                .resizable()
                                .scaledToFit()                       // umesto .fill
                                .frame(maxWidth: .infinity)         // koristi širinu iz VStack + padding
                                .cornerRadius(20)
                                .shadow(radius: 8, y: 6)
                        } placeholder: {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 260)
                        }
                        
                        LinearGradient(
                            colors: [Color.black.opacity(0.0), Color.black.opacity(0.6)],
                            startPoint: .center,
                            endPoint: .bottom
                        )
                            .frame(height: 140)
                            .frame(maxWidth: .infinity, alignment: .bottom)
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text(exercise.title)
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                            
                            if !exercise.categories.isEmpty {
                                Text(exercise.categories.joined(separator: " • "))
                                    .font(.footnote)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            if let ownerName = exerciseOwnerUsername {
                                HStack(spacing: 6) {
                                    Image(systemName: "person.circle.fill")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.85))
                                    
                                    Text(ownerName)
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.9))
                                }
                            }
                            
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal)
                    .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 6)
                    
                    
                    // MARK: - Opis + Save dugme (card)
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Description")
                            .font(.headline)
                        
                        Text(exercise.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Button(action: { showSaveSheet = true }) {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                Text("Save to workout plan")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        if canDelete {
                            Button(role: .destructive) {
                                showDeleteAlert = true
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "trash")
                                    Text(isDeleting ? "Deleting..." : "Delete exercise")
                                }
                                .font(.subheadline)
                                .foregroundColor(.red)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.red.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .disabled(isDeleting)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
                    )
                    .padding(.horizontal)
                    
                    
                    // MARK: - Komentari (card)
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Comments")
                                .font(.headline)
                            Spacer()
                            if !comments.isEmpty {
                                Text("\(comments.count)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        if isLoadingComments {
                            ProgressView()
                                .padding(.vertical, 8)
                        } else {
                            if comments.isEmpty {
                                Text("No comments yet. Be the first to share your thoughts.")
                                    .font(.footnote)
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(comments) { comment in
                                    HStack(alignment: .center, spacing: 10) {
                                        // mali plavi stub sa lijeve strane
                                        RoundedRectangle(cornerRadius: 3)
                                            .fill(Color.blue.opacity(0.85))
                                            .frame(width: 3)
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(comment.content)
                                                .font(.body)
                                                .foregroundColor(.primary)
                                                .fixedSize(horizontal: false, vertical: true)
                                            
                                            let dateString = String(comment.createdAt.prefix(10))
                                            
                                            if let name = displayName(for: comment), !name.isEmpty {
                                                Text("Posted on \(dateString) · by \(name)")
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            } else {
                                                Text("Posted on \(dateString)")
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                            
                                        }
                                        
                                        Spacer()
                                        
                                        // kanta za brisanje – samo za svoje komentare
                                        if canDeleteComment(comment) {
                                            Button {
                                                deleteComment(comment)
                                            } label: {
                                                Image(systemName: "trash")
                                                    .font(.system(size: 14))
                                                    .foregroundColor(.red.opacity(0.85))
                                            }
                                            .buttonStyle(.plain)   // da ne pravi veliki tap area sa sivom pozadinom
                                        }
                                    }
                                    .padding(10)
                                    .background(Color(.secondarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                                
                            }
                        }
                        
                        
                        
                        Divider().padding(.vertical, 4)
                        
                        if isAddingComment {
                            VStack(alignment: .leading, spacing: 8) {
                                TextEditor(text: $newComment)
                                    .frame(minHeight: 40, maxHeight: 90)
                                    .padding(8)
                                    .background(Color(.secondarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                
                                HStack {
                                    Button("Cancel") {
                                        newComment = ""
                                        isAddingComment = false
                                    }
                                    .foregroundColor(.secondary)
                                    
                                    Spacer()
                                    
                                    Button("Post") {
                                        addComment()
                                    }
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Color.blue)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .disabled(newComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                                }
                            }
                        } else {
                            Button(action: { isAddingComment = true }) {
                                Text("Add a comment")
                                    .font(.body)
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
                    )
                    .padding(.horizontal)
                    
                    // MARK: - Related exercises (card)
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Related exercises")
                            .font(.headline)
                        
                        LazyVGrid(columns: gridColumns, alignment: .leading, spacing: spacing) {
                            ForEach(relatedExercises, id: \.id) { related in
                                NavigationLink(
                                    destination: ExerciseInfoView(
                                        exercise: related,
                                        exercises: exercises,
                                        onDelete: onDelete
                                    )
                                ) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        // slika
                                        AsyncImage(url: URL(string: related.imageUrl)) { image in
                                            image
                                                .resizable()
                                            //                                                .scaledToFill()
                                            //                                                .frame(height: 150)          // samo visina, širinu određuje grid
                                            //                                                .frame(maxWidth: .infinity)  // popuni celu kolonu
                                            //                                                .clipped()
                                            //                                                .cornerRadius(12)
                                                .scaledToFit()                       //  umesto .fill
                                                .frame(maxWidth: .infinity)         // koristi širinu iz VStack + padding
                                                .cornerRadius(20)
                                                .shadow(radius: 8, y: 6)
                                        } placeholder: {
                                            Rectangle()
                                                .fill(Color.gray.opacity(0.2))
                                                .frame(height: 150)
                                                .cornerRadius(12)
                                        }
                                        
                                        // naslov
                                        Text(related.title)
                                            .font(.caption)
                                            .foregroundColor(.primary)
                                            .lineLimit(2)
                                    }
                                    .padding(4)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
                    )
                    .padding(.horizontal)
                    
                    
                }
                .padding(.vertical, 12)
            }
        }
        .onAppear {
            loadRelatedExercises()
            loadComments()
            if let userId = authService.currentUser?.id {
                StatsService.shared.recordExerciseView(userId: Int64(userId))
                
                
            }
        }
        .sheet(isPresented: $showSaveSheet) {
            SaveToWorkoutPlanView(
                exerciseId: exercise.id,
                workoutplanService: workoutPlanService,
                userId: Int64(authService.currentUser?.id ?? 0)
            )
        }
        .navigationTitle("Exercise Details")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete exercise?", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteExercise()
            }
        } message: {
            Text("This action cannot be undone.")
        }
        
    }
    
    // MARK: - Layout helperi
    private func deleteExercise() {
        guard let token = authService.getToken() else {
            return
        }
        
        guard let url = URL(string: "http://127.0.0.1:8080/api/exercises/\(exercise.id)") else {
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        isDeleting = true
        
        URLSession.shared.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                isDeleting = false
            }
            
            if let error = error {
                print("Delete error:", error)
                return
            }
            
            guard let http = response as? HTTPURLResponse,
                  (200...299).contains(http.statusCode) else {
                      print("Delete failed: bad status")
                      return
                  }
            
            DispatchQueue.main.async {
                onDelete?()
                dismiss()   // vrati se nazad nakon brisanja
            }
        }.resume()
    }
    
    private func getRelatedExercises(for exercise: Exercise) -> [Exercise] {
        let selectedExerciseCategories = Set(exercise.categories)
        return exercises.filter { otherExercise in
            let otherCategories = Set(otherExercise.categories)
            return !selectedExerciseCategories.isDisjoint(with: otherCategories)
            && otherExercise.id != exercise.id
        }
    }
    
    private func loadRelatedExercises() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            relatedExercises = getRelatedExercises(for: exercise)
            isLoadingWorkoutPlans = false
        }
    }
    
    private func loadComments() {
        isLoadingComments = true
        commentService.fetchComments(for: exercise.id) { comments in
            DispatchQueue.main.async {
                self.comments = comments
                self.isLoadingComments = false
            }
        }
    }
    
    private func addComment() {
        let trimmed = newComment.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        // zatvori formu i očisti tekst
        isAddingComment = false
        newComment = ""
        
        // pozovi API – callback koristiš samo za log, ne za refresh
        commentService.addComment(
            content: trimmed,
            exerciseId: exercise.id,
            userId: Int64(authService.currentUser?.id ?? 0)
        ) { success in
            if !success {
                print("Add comment failed")
            }
        }
        
        // nakon male pauze povuci sve komentare ponovo
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            self.loadComments()
        }
    }
    private func canDeleteComment(_ comment: Comment) -> Bool {
        guard let currentUserId = authService.currentUser?.id else {
            return false
        }
        return comment.userId == Int64(currentUserId)
    }
    
    private func deleteComment(_ comment: Comment) {
        commentService.deleteComment(commentId: comment.id) { success in
            if success {
                DispatchQueue.main.async {
                    // izbaci komentar iz lokalnog niza
                    self.comments.removeAll { $0.id == comment.id }
                }
            } else {
                print("Failed to delete comment")
            }
        }
    }
    
}
