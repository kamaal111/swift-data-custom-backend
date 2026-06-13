//
//  Book.swift
//  SwiftDataCustomBackendApp
//
//  Created by Kamaal M Farah on 6/14/26.
//

import SwiftData
import Foundation

@Model
final class Book {
    @Attribute(.unique) private(set) var remoteID: UUID
    private(set) var title: String
    private(set) var author: String
    private(set) var remoteUpdatedAt: Date?
    private(set) var deletedAt: Date?
    private(set) var needsUpload: Bool

    private init(
        remoteID: UUID,
        title: String,
        author: String,
        remoteUpdatedAt: Date?,
        deletedAt: Date?,
        needsUpload: Bool
    ) {
        self.remoteID = remoteID
        self.title = title
        self.author = author
        self.remoteUpdatedAt = remoteUpdatedAt
        self.deletedAt = deletedAt
        self.needsUpload = needsUpload
    }

    var dto: BookDTO {
        BookDTO(
            id: remoteID,
            title: title,
            author: author,
            updatedAt: remoteUpdatedAt ?? .distantPast,
            deletedAt: deletedAt
        )
    }

    @discardableResult
    func markRemotelyUpdated(title: String, author: String, remoteUpdatedAt: Date?) -> Book {
        self.title = title
        self.author = author
        self.remoteUpdatedAt = remoteUpdatedAt
        needsUpload = false

        return self
    }

    @discardableResult
    func markRemotelyUpdated(dto: BookDTO) -> Book {
        markRemotelyUpdated(title: dto.title, author: dto.author, remoteUpdatedAt: dto.updatedAt)
    }

    @discardableResult
    func markRemotelyDeleted(deletedAt: Date?, remoteUpdatedAt: Date?) -> Book {
        self.deletedAt = deletedAt
        self.remoteUpdatedAt = remoteUpdatedAt
        needsUpload = false

        return self
    }

    @discardableResult
    func markLocallyDeleted() -> Book {
        self.deletedAt = .now
        needsUpload = true

        return self
    }

    @discardableResult
    func markRemotelyDeleted(dto: BookDTO) -> Book {
        markRemotelyDeleted(deletedAt: dto.deletedAt, remoteUpdatedAt: dto.updatedAt)
    }

    @discardableResult
    func updated(title: String, author: String, updatedAt: Date?) -> Book {
        self.title = title
        self.author = author
        self.remoteUpdatedAt = updatedAt
        needsUpload = false

        return self
    }

    @discardableResult
    func updated(dto: BookDTO) -> Book {
        self.title = dto.title
        self.author = dto.author
        self.remoteUpdatedAt = dto.updatedAt
        self.deletedAt = dto.deletedAt
        needsUpload = false

        return self
    }

    static func newRemote(id: UUID, title: String, author: String, updatedAt: Date?, deletedAt: Date?) -> Book {
        Book(
            remoteID: id,
            title: title,
            author: author,
            remoteUpdatedAt: updatedAt,
            deletedAt: deletedAt,
            needsUpload: false
        )
    }

    static func newRemote(dto: BookDTO) -> Book {
        newRemote(id: dto.id, title: dto.title, author: dto.author, updatedAt: dto.updatedAt, deletedAt: dto.deletedAt)
    }

    static func newLocal(title: String, author: String) -> Book {
        Book(
            remoteID: UUID(),
            title: title,
            author: author,
            remoteUpdatedAt: nil,
            deletedAt: nil,
            needsUpload: true
        )
    }
}
