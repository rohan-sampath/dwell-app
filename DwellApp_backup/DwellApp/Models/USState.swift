//
//  USState.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import Foundation
import SwiftData

@Model
final class USState {
    @Attribute(.unique) var id: String // e.g., "US-CA"
    var name: String // e.g., "California"
    var code: String // e.g., "CA"
    var boundaryData: Data? // GeoJSON polygon data

    @Relationship(deleteRule: .cascade, inverse: \USCounty.state)
    var counties: [USCounty] = []

    @Relationship(deleteRule: .cascade, inverse: \Visit.state)
    var visits: [Visit] = []

    init(id: String, name: String, code: String, boundaryData: Data? = nil) {
        self.id = id
        self.name = name
        self.code = code
        self.boundaryData = boundaryData
    }

    /// Check if this state has been visited
    var isVisited: Bool {
        !visits.isEmpty
    }

    /// Get first visit to this state
    var firstVisit: Visit? {
        visits.min(by: { $0.entryTime < $1.entryTime })
    }

    /// Get total time spent in this state
    var totalDwellTime: TimeInterval {
        visits.reduce(0) { $0 + $1.dwellDuration }
    }

    /// Get number of times visited
    var visitCount: Int {
        visits.count
    }
}

extension USState: GeographicLocation {
    // Protocol conformance already satisfied by properties above
}
