//
//  SwiftDataCustomBackendApp.swift
//  SwiftDataCustomBackendApp
//
//  Created by Kamaal M Farah on 6/13/26.
//

import SwiftUI
import SwiftData

public struct SwiftDataCustomBackendScene: Scene {
    @State private var controller = BookSyncController(
        container: container,
        api: BooksAPIImpl(baseURL: URL(string: "http://localhost:3000")!)
    )

    public init() { }

    public var body: some Scene {
        WindowGroup {
            BookListView()
                .modelContainer(Self.container)
                .environment(controller)
        }
    }

    private static let container: ModelContainer = {
        print("🐸🐸🐸 init container")
        do {
            let schema = Schema([
                Book.self,
                SyncState.self
            ])
            return try ModelContainer(for: schema)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
}
