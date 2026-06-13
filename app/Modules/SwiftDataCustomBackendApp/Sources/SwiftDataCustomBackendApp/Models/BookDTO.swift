//
//  BookDTO.swift
//  SwiftDataCustomBackendApp
//
//  Created by Kamaal M Farah on 6/14/26.
//

import Foundation

struct BookDTO: Codable, Sendable {
    let id: UUID
    let title: String
    let author: String
    let updatedAt: Date
    let deletedAt: Date?
}
