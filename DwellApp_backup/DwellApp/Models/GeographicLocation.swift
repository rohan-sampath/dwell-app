//
//  GeographicLocation.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import Foundation
import CoreLocation

/// Base protocol for all geographic entities (states, counties, boroughs)
protocol GeographicLocation: Identifiable, Codable {
    var id: String { get }
    var name: String { get }
    var boundaryData: Data? { get } // GeoJSON polygon data
}

/// Helper struct for GeoJSON coordinates
struct GeoCoordinate: Codable {
    let latitude: Double
    let longitude: Double

    var clLocationCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

/// GeoJSON Polygon structure for boundary checking
struct GeoJSONPolygon: Codable {
    let type: String // "Polygon" or "MultiPolygon"
    let coordinates: [[[Double]]] // [longitude, latitude] format

    /// Check if a point is inside this polygon using ray casting algorithm
    func contains(point: CLLocationCoordinate2D) -> Bool {
        // Simple point-in-polygon check (ray casting algorithm)
        // For MultiPolygon, check if point is in any of the polygons

        for polygon in coordinates {
            if polygon.isEmpty { continue }

            let ring = polygon[0] // Outer ring
            var inside = false
            var j = ring.count - 1

            for i in 0..<ring.count {
                let xi = ring[i][0] // longitude
                let yi = ring[i][1] // latitude
                let xj = ring[j][0]
                let yj = ring[j][1]

                let intersect = ((yi > point.latitude) != (yj > point.latitude)) &&
                    (point.longitude < (xj - xi) * (point.latitude - yi) / (yj - yi) + xi)

                if intersect {
                    inside = !inside
                }

                j = i
            }

            if inside { return true }
        }

        return false
    }
}
