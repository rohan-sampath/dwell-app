//
//  HistoryView.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import SwiftUI

struct HistoryView: View {
    @State private var viewModel = HistoryViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filter options
                Picker("Filter", selection: $viewModel.filterOption) {
                    ForEach(HistoryViewModel.FilterOption.allCases, id: \.self) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                // Visits list
                if viewModel.filteredVisits.isEmpty {
                    ContentUnavailableView(
                        "No Visits",
                        systemImage: "map",
                        description: Text("Start tracking to see your visit history")
                    )
                } else {
                    List {
                        ForEach(viewModel.getGroupedVisits(), id: \.0) { section in
                            Section(section.0) {
                                ForEach(section.1) { visit in
                                    VisitRowView(visit: visit)
                                }
                                .onDelete { indexSet in
                                    for index in indexSet {
                                        viewModel.deleteVisit(section.1[index])
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("History")
            .searchable(text: $viewModel.searchText, prompt: "Search locations")
            .onAppear {
                viewModel.loadVisits()
            }
            .refreshable {
                viewModel.refresh()
            }
        }
    }
}

struct VisitRowView: View {
    let visit: Visit

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(visit.locationName)
                    .font(.headline)

                Spacer()

                if visit.meetsThreshold {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .font(.caption)
                } else {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.gray)
                        .font(.caption)
                }
            }

            HStack {
                Label(visit.locationType, systemImage: "mappin.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Text(visit.entryTimeFormatted)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack {
                Label("Duration: \(visit.durationFormatted)", systemImage: "clock")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    HistoryView()
}
