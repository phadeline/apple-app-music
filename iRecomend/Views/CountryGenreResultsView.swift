import SwiftUI

/// Shows 10 songs from the chosen country in the chosen genre.
@available(iOS 16.0, macOS 14.0, *)
struct CountryGenreResultsView: View {
    let country: MusicCountry
    @ObservedObject var viewModel: RecommendationViewModel

    @State private var songs: [RecommendedTrack] = []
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
                    }
                    .padding(16)
                    .frame(maxWidth: 700)
                    .frame(maxWidth: .infinity)
                }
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
        .task {
            do {
                songs = try await viewModel.fetchSongs(country: country)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
        .onDisappear { viewModel.stopPreview() }
    }
}
