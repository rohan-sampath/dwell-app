//
//  USCounty.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import Foundation
import SwiftData

@Model
final class USCounty {
    @Attribute(.unique) var id: String // e.g., "US-CA-075" (FIPS code)
    var name: String // e.g., "San Francisco County"
    var fipsCode: String // e.g., "06075"
    var boundaryData: Data? // GeoJSON polygon data

    @Relationship var state: USState?

    @Relationship(deleteRule: .cascade, inverse: \Visit.county)
    var visits: [Visit] = []

    init(id: String, name: String, fipsCode: String, boundaryData: Data? = nil) {
        self.id = id
        self.name = name
        self.fipsCode = fipsCode
        self.boundaryData = boundaryData
    }

    /// Check if this county has been visited
    var isVisited: Bool {
        !visits.isEmpty
    }

    /// Get first visit to this county
    var firstVisit: Visit? {
        visits.min(by: { $0.entryTime < $1.entryTime })
    }

    /// Get total time spent in this county
    var totalDwellTime: TimeInterval {
        visits.reduce(0) { $0 + $1.dwellDuration }
    }

    /// Get number of times visited
    var visitCount: Int {
        visits.count
    }

    /// Full display name including state
    var fullName: String {
        if let state = state {
            return "\(name), \(state.code)"
        }
        return name
    }
}

extension USCounty: GeographicLocation {
    // Protocol conformance already satisfied by properties above
}
