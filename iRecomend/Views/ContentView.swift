import SwiftUI

@available(macOS 14.0, *)
struct ContentView: View {
    @StateObject private var viewModel = RecommendationViewModel()
    @State private var sliderFullyDragged = false
    @State private var navigateToPlaylists = false

    var body: some View {
        
        NavigationStack {
            ZStack {
                Theme.bodyBackground.ignoresSafeArea()

                GeometryReader { geo in
                    ScrollView {
                        VStack {
                            Spacer()
                            VStack(spacing: 16) {
                                mainCard
                                    .frame(maxWidth: 560)

                                if viewModel.isLoading {
                                    ProgressView("Loading playlists and recommendations...")
                                        .padding()
                                }

                                if viewModel.musicAccessDenied {
                                    VStack(spacing: 12) {
                                        Text("Apple Music access was denied.")
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundColor(.red)
                                        Text("To use iRecomend, please allow access to Apple Music in your device settings.")
                                            .font(.system(size: 13))
                                            .foregroundColor(.secondary)
                                            .multilineTextAlignment(.center)
                                        #if os(iOS)
                                        Button("Open Settings") {
                                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                                UIApplication.shared.open(url)
                                            }
                                        }
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Theme.cardGradientStart)
                                        #endif
                                    }
                                    .padding(.horizontal)
                                } else if let errorMessage = viewModel.errorMessage {
                                    let isPrivacyError = errorMessage.lowercased().contains("privacy")
                                    VStack(spacing: 8) {
                                        Text(isPrivacyError ? "Apple Music privacy terms not accepted." : errorMessage)
                                            .foregroundColor(.red)
                                            .multilineTextAlignment(.center)
                                            .padding(.horizontal)
                                        if isPrivacyError {
                                            Text("Open the Music app, sign in, and accept the Apple Music terms, then try again.")
                                                .font(.system(size: 13))
                                                .foregroundColor(.secondary)
                                                .multilineTextAlignment(.center)
                                                .padding(.horizontal)
                                            #if os(iOS)
                                            Button("Open Music App") {
                                                if let url = URL(string: "music://") {
                                                    UIApplication.shared.open(url)
                                                }
                                            }
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(Theme.cardGradientStart)
                                            #endif
                                        }
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            Spacer()
                        }
                        .frame(minHeight: geo.size.height)
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToPlaylists) {
                PlaylistsView(viewModel: viewModel)
            }
        }
    }

    // MARK: - Main pink/purple card with big "iRecomend" title + connect button
    private var mainCard: some View {
        VStack(alignment: .center, spacing: 20) {
            Text("iRecomend")
                .font(Theme.titleFont(size: 64))
                .foregroundColor(Theme.titleCream)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)

            // Drag the music-note thumb to the end, then the button unlocks.
            HStack(spacing: 12) {
                DragToConnectSlider(
                    onReachedEnd: { sliderFullyDragged = true },
                    isDimmed: sliderFullyDragged
                )
            }
            .padding(.horizontal, 20)

            Button(action: {
                Task {
                    await viewModel.connectAndLoad()
                    if !viewModel.playlists.isEmpty {
                        navigateToPlaylists = true
                    }
                }
            }) {
                Text("Connect To Your Playlist")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white.opacity(viewModel.isLoading ? 0.4 : 0.85))
                    .foregroundColor(Theme.cardGradientStart)
                    .cornerRadius(25)
            }
            // The slider is a visual flourish only; the button must always respond to taps.
            .disabled(viewModel.isLoading)
            .padding(.horizontal, 20)

            VStack(spacing: 4) {
                Text("Press Connect to link your Music")
                Text("account and load your playlists.")
            }
            .font(.footnote)
            .foregroundColor(.white.opacity(0.9))
            .multilineTextAlignment(.center)
            .padding(.bottom, 20)
            .padding(.horizontal)
        }
        .frame(maxWidth: .infinity)
        .background(Theme.cardGradient)
        .clipShape(RoundedRectangle(cornerRadius: 60, style: .continuous))
        .mainCardShadow()
    }
}

// MARK: - Button style matching the play/pause button look in recommendations.js
struct TintedActionButtonStyle: ButtonStyle {
    let tint: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(tint)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.white.opacity(0.5), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .opacity(configuration.isPressed ? 0.7 : 1.0)
    }
}

#Preview {
    if #available(macOS 14.0, *) {
        ContentView()
    } else {
        // Fallback on earlier versions
    }
}
