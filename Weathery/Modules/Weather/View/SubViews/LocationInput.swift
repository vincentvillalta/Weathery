//
//  LocationInput.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import SwiftUI

struct LocationInput: View {
    @Binding var searchText: String
    let searchResults: [LocationInfo]
    let isSearching: Bool
    let onLocationSelected: (LocationInfo) -> Void
    let onSearchTextChanged: (String) -> Void

    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            searchField

            if isTextFieldFocused && !searchText.isEmpty {
                searchResultsList
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Enter city name", text: $searchText)
                .textFieldStyle(.plain)
                .focused($isTextFieldFocused)
                .onSubmit {
                    if let firstResult = searchResults.first {
                        onLocationSelected(firstResult)
                        isTextFieldFocused = false
                    }
                }
                .onChange(of: searchText) { _, newValue in
                    onSearchTextChanged(newValue)
                }

            if isSearching {
                ProgressView()
                    .scaleEffect(0.8)
            }

            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                    onSearchTextChanged("")
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(12)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Location search field")
    }

    private var searchResultsList: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(searchResults.prefix(5)), id: \.self) { location in
                Button(action: {
                    onLocationSelected(location)
                    isTextFieldFocused = false
                }) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(location.name)
                                .font(.body)
                                .foregroundStyle(.primary)

                            if let region = location.region {
                                Text("\(region), \(location.country)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            } else {
                                Text(location.country)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Spacer()

                        Image(systemName: "arrow.up.left")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .background(Color.clear)
                    .contentShape(Rectangle())
                }
                .accessibilityLabel("Select \(location.name), \(location.country)")

                if location != Array(searchResults.prefix(5)).last {
                    Divider()
                        .padding(.leading, 12)
                }
            }
        }
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 8, y: 4)
    }
}
