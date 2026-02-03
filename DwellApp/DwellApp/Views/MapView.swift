//
//  MapView.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import SwiftUI
import MapKit

struct MapView: View {
    @State private var viewModel = MapViewModel()
    @State private var position: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 39.8283, longitude: -98.5795),
            span: MKCoordinateSpan(latitudeDelta: 50, longitudeDelta: 50)
        )
    )

    var body: some View {
        NavigationStack {
            ZStack {
                Map(position: $position) {
                    // In a full implementation, add map overlays for states, counties, boroughs
                    UserAnnotation()
                }
                .mapStyle(.standard)

                // Stats overlay at bottom
                VStack {
                    Spacer()

                    HStack {
                        Text(viewModel.getStatsSummary())
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.thinMaterial)
                            .cornerRadius(20)
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("Map")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.resetToMainView()
                        position = .region(viewModel.mapRegion)
                    } label: {
                        Image(systemName: "location")
                    }
                }
            }
            .onAppear {
                viewModel.loadVisitedLocations()
            }
        }
    }
}

#Preview {
    MapView()
}
