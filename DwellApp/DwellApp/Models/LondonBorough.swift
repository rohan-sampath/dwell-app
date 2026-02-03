//
//  LondonBorough.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import Foundation
import SwiftData

@Model
final class LondonBorough {
    @Attribute(.unique) var id: String // e.g., "GB-LND-WSM" (Westminster)
    var name: String // e.g., "City of Westminster"
    var code: String // e.g., "WSM"
    var boundaryData: Data? // GeoJSON polygon data

    @Relationship(deleteRule: .cascade, inverse: \Visit.londonBorough)
    var visits: [Visit] = []

    init(id: String, name: String, code: String, boundaryData: Data? = nil) {
        self.id = id
        self.name = name
        self.code = code
        self.boundaryData = boundaryData
    }

    /// Check if this borough has been visited
    var isVisited: Bool {
        !visits.isEmpty
    }

    /// Get first visit to this borough
    var firstVisit: Visit? {
        visits.min(by: { $0.entryTime < $1.entryTime })
    }

    /// Get total time spent in this borough
    var totalDwellTime: TimeInterval {
        visits.reduce(0) { $0 + $1.dwellDuration }
    }

    /// Get number of times visited
    var visitCount: Int {
        visits.count
    }
}

extension LondonBorough: GeographicLocation {
    // Protocol conformance already satisfied by properties above
}
