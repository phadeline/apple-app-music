import SwiftUI

/// Shows 10 songs from the chosen country in the chosen genre.
@available(iOS 16.0, macOS 14.0, *)
struct CountryGenreResultsView: View {
    let country: MusicCountry
    @ObservedObject var viewModel: RecommendationViewModel

    @State private var songs: [RecommendedTrack] = []
    @State private var seenIDs: Set<String> = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var trackToAdd: RecommendedTrack?

    var body: some View {
        ZStack {
            Theme.bodyBackground.ignoresSafeArea()

            if isLoading {
                ProgressView("Finding songs…")
            } else if songs.isEmpty {
                VStack(spacing: 10) {
                    Text("No songs from \(country.name) found.")
                        .foregroundColor(.secondary)
                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                }
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(songs) { song in
                            RecommendationRow(
                                track: song,
                                isPlaying: viewModel.playingTrackID == song.id,
                                onPlay: { viewModel.playPreview(for: song) },
                                onAdd: { trackToAdd = song }
                            )
                        }

                        Button {
                            Task { await loadSongs(showSpinner: true) }
                        } label: {
                            Label("Show more songs", systemImage: "arrow.clockwise")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(Theme.cardGradient)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 8)
                    }
                    .padding(16)
                    .frame(maxWidth: 700)
                    .frame(maxWidth: .infinity)
                }
                .refreshable { await loadSongs(showSpinner: false) }
            }
        }
        .navigationTitle(country.label)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .sheet(item: $trackToAdd) { track in
            PlaylistPickerView(track: track, currentPlaylistID: "", viewModel: viewModel)
                #if os(iOS)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                #else
                .frame(minWidth: 380, minHeight: 400)
                #endif
        }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button {
                    Task { await loadSongs(showSpinner: true) }
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .disabled(isLoading)
            }
        }
        .task { await loadSongs(showSpinner: true) }
        .onDisappear { viewModel.stopPreview() }
    }

    /// Loads 10 songs, skipping ones already shown so each refresh brings new songs.
    private func loadSongs(showSpinner: Bool) async {
        if showSpinner { isLoading = true }
        viewModel.stopPreview()
        do {
            let fresh = try await viewModel.fetchSongs(country: country, excludingIDs: seenIDs)
            songs = fresh
            seenIDs.formUnion(fresh.map { $0.id })
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
