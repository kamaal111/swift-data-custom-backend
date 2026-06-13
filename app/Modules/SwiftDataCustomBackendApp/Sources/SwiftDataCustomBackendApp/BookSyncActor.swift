//
//  BookSyncActor.swift
//  SwiftDataCustomBackendApp
//
//  Created by Kamaal M Farah on 6/14/26.
//

import Foundation
import SwiftData

@ModelActor
actor BookSyncActor {
    func sync(api: BooksAPI) async throws {
        try await pushLocalChanges(api: api)
        try await pullRemoteChanges(api: api)
    }

    private func pushLocalChanges(api: BooksAPI) async throws {
        let descriptor = FetchDescriptor<Book>(predicate: #Predicate { $0.needsUpload == true })
        let dirtyBooks = try modelContext.fetch(descriptor)
        for book in dirtyBooks {
            if book.deletedAt != nil {
                let serverBook = try await api.deleteBook(id: book.remoteID)
                book.markRemotelyDeleted(dto: serverBook)
            } else {
                let serverBook = try await api.upsertBook(book.dto)
                book.markRemotelyUpdated(dto: serverBook)
            }
        }

        try modelContext.save()
    }

    private func pullRemoteChanges(api: BooksAPI) async throws {
        let syncState = try getOrCreateSyncState()
        let remoteBooks = try await api.fetchChangedBooks(since: syncState.lastPulledAt)
        for remoteBook in remoteBooks {
            try apply(remoteBook)
        }
        syncState.setHasPulled(.now)

        try modelContext.save()
    }

    private func apply(_ dto: BookDTO) throws {
        let remoteID = dto.id
        var descriptor = FetchDescriptor<Book>(predicate: #Predicate { $0.remoteID == remoteID })
        descriptor.fetchLimit = 1
        let existingBook = try modelContext.fetch(descriptor).first
        if let existingBook {
            existingBook.updated(dto: dto)
        } else {
            let book = Book.newRemote(dto: dto)
            modelContext.insert(book)
        }
    }

    private func getOrCreateSyncState() throws -> SyncState {
        let key = "books"
        var descriptor = FetchDescriptor<SyncState>(predicate: #Predicate { $0.key == key })
        descriptor.fetchLimit = 1
        if let existing = try modelContext.fetch(descriptor).first {
            return existing
        }

        let state = SyncState.new(key: key)
        modelContext.insert(state)

        return state
    }
}
