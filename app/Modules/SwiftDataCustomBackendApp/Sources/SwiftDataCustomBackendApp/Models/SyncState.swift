//
//  SyncState.swift
//  SwiftDataCustomBackendApp
//
//  Created by Kamaal M Farah on 6/14/26.
//

import Foundation
import SwiftData

@Model
final class SyncState {
    @Attribute(.unique) private(set)  var key: String
    private(set) var lastPulledAt: Date?

    private init(key: String, lastPulledAt: Date?) {
        self.key = key
        self.lastPulledAt = lastPulledAt
    }

    @discardableResult
    func setHasPulled(_ date: Date) -> SyncState {
        lastPulledAt = date

        return self
    }

    static func new(key: String) -> SyncState {
        SyncState(key: key, lastPulledAt: nil)
    }
}
