//
//  BookListView.swift
//  SwiftDataCustomBackendApp
//
//  Created by Kamaal M Farah on 6/13/26.
//

import SwiftUI
import SwiftData

struct BookListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(BookSyncController.self) private var syncController

    @Query(filter: #Predicate { $0.deletedAt == nil }, sort: \Book.title) private var books: [Book]

    var body: some View {
        NavigationStack {
            List {
                ForEach(books) { book in
                    HStack(alignment: .top) {
                        VStack(alignment: .leading) {
                            Text(book.title)
                                .font(.headline)
                            Text(book.author)
                                .foregroundStyle(.secondary)

                            if book.needsUpload {
                                Text("Not synced yet")
                                    .font(.caption)
                                    .foregroundStyle(.orange)
                            }
                        }

#if os(macOS)
                        Spacer()

                        Button(role: .destructive) {
                            deleteBook(book)
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(.borderless)
#endif
                    }
                }
                .onDelete(perform: deleteBooks)
            }
            .navigationTitle("Books")
            .toolbar {
                Button("Add") { addBook() }
                Button("Sync") {
                    Task { await syncController.sync() }
                }
            }
        }
        .task { await syncController.sync() }
        .onAppear(perform: {
            print(books.map(\.deletedAt))
        })
    }

    private func addBook() {
        let book = Book.newLocal(title: "Clean Architecture", author: "Robert C. Martin")
        modelContext.insert(book)
        do {
            try modelContext.save()
        } catch {
            print("Failed to save book:", error)
        }

    }

    private func deleteBooks(at offsets: IndexSet) {
        for index in offsets {
            deleteBook(books[index], save: false)
        }

        saveChanges(action: "delete")
    }

    private func deleteBook(_ book: Book, save: Bool = true) {
        book.markLocallyDeleted()

        guard save else { return }
        saveChanges(action: "delete")
    }

    private func saveChanges(action: String) {
        do {
            try modelContext.save()
        } catch {
            print("Failed to \(action) book:", error)
        }
    }
}

#Preview {
    BookListView()
}
