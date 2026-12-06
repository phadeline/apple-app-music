import SwiftUI

/// A dropdown button that opens a searchable list of the countries known to have songs.
struct CountryDropdown: View {
    /// Countries confirmed to have songs; grows while `isChecking` is true.
    let countries: [MusicCountry]
    let isChecking: Bool
    let onRetry: () -> Void
    let onSelect: (MusicCountry) -> Void

    @State private var isOpen = false
    @State private var search = ""

    private var filteredCountries: [MusicCountry] {
        let query = search.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return countries }
        return countries.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        Button { isOpen = true } label: {
            HStack(spacing: 8) {
                Image(systemName: "globe")
                Text("Choose a country to see songs")
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
                if isChecking {
                    ProgressView().controlSize(.small)
                }
                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundColor(Theme.cardGradientStart)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Theme.rowBackground.opacity(0.9))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Theme.cardGradientStart.opacity(0.5), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .frame(maxWidth: 600)
        .frame(maxWidth: .infinity)
        .popover(isPresented: $isOpen) { picker }
    }

    private var picker: some View {
        VStack(spacing: 0) {
            TextField("Search \(countries.count) countries…", text: $search)
                .textFieldStyle(.roundedBorder)
                .padding(12)

            if isChecking {
                HStack(spacing: 8) {
                    ProgressView().controlSize(.small)
                    Text("Checking which countries have songs…")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .padding(.bottom, 8)
            }

            if countries.isEmpty && !isChecking {
                VStack(spacing: 8) {
                    Text("Couldn't find any countries with songs. Check your connection and Apple Music access.")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Retry", action: onRetry)
                }
                .padding()
            }

            List(filteredCountries) { country in
                Button {
                    isOpen = false
                    search = ""
                    onSelect(country)
                } label: {
                    Text(country.label)
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        #if os(macOS)
        .frame(width: 320, height: 400)
        #endif
    }
}
