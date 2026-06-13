//
//  BookSyncController.swift
//  SwiftDataCustomBackendApp
//
//  Created by Kamaal M Farah on 6/14/26.
//

import Foundation
import SwiftData

@Observable
final class BookSyncController {
    private let syncActor: BookSyncActor
    private let api: BooksAPI

    private(set) var isSyncing = false
    private(set) var lastError: Error?

    init(container: ModelContainer, api: BooksAPI) {
        self.syncActor = BookSyncActor(modelContainer: container)
        self.api = api
    }

    @MainActor
    func sync() async {
        isSyncing = true
        lastError = nil

        do {
            try await syncActor.sync(api: api)
        } catch {
            lastError = error
        }

        isSyncing = false
    }
}
