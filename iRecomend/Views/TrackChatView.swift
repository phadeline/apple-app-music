import SwiftUI

struct ChatMessage: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let isUser: Bool
}

/// A guided chat box that asks the user for a country
/// and reports it through `onComplete` (which opens the results page).
struct TrackChatView: View {
    /// Countries confirmed to have songs; grows while `isChecking` is true.
    let countries: [MusicCountry]
    let isChecking: Bool
    let onRetry: () -> Void
    let onComplete: (MusicCountry) -> Void

    private enum Step { case country, done }

    private static let countryPrompt = "Hi! 👋 Which country's music would you like to explore?"

    @State private var messages = [ChatMessage(text: TrackChatView.countryPrompt, isUser: false)]
    @State private var step: Step = .country
    @State private var countrySearch = ""

    private var filteredCountries: [MusicCountry] {
        let query = countrySearch.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return countries }
        return countries.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Discover music")
                .font(.system(size: 16, weight: .bold))
                #if os(macOS)
                .foregroundColor(.white)
                #else
                .foregroundColor(.primary)
                #endif

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(messages) { message in
                            bubble(for: message)
                                .id(message.id)
                        }
                    }
                    .padding(10)
                }
                .frame(height: 160)
                .background(Theme.rowBackground.opacity(0.85))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .onChange(of: messages) { _ in
                    if let last = messages.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }

            choices
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
        .frame(maxWidth: 600)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Choices

    @ViewBuilder
    private var choices: some View {
        switch step {
        case .country:
            VStack(spacing: 8) {
                if isChecking {
                    HStack(spacing: 8) {
                        ProgressView().controlSize(.small)
                        Text("Checking which countries have songs… \(countries.count) found")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                } else if countries.isEmpty {
                    VStack(spacing: 8) {
                        Text("Couldn't find any countries with songs. Check your connection and Apple Music access.")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        Button("Retry", action: onRetry)
                    }
                }
                TextField("Search \(countries.count) countries…", text: $countrySearch)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Theme.rowBackground.opacity(0.85))
                    .clipShape(Capsule())
                ScrollView {
                    chipGrid(filteredCountries.map { $0.label }) { index in
                        select(country: filteredCountries[index])
                    }
                }
                .frame(maxHeight: 220)
            }
        case .done:
            Button(action: reset) {
                Label("Start over", systemImage: "arrow.counterclockwise")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.cardGradientStart)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Theme.cardGradientStart.opacity(0.12))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private func chipGrid(_ titles: [String], action: @escaping (Int) -> Void) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 8)], spacing: 8) {
            ForEach(Array(titles.enumerated()), id: \.offset) { index, title in
                Button { action(index) } label: {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundColor(Theme.cardGradientStart)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Theme.rowBackground.opacity(0.85))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Theme.cardGradientStart.opacity(0.5), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func bubble(for message: ChatMessage) -> some View {
        HStack {
            if message.isUser { Spacer(minLength: 40) }
            Text(message.text)
                .font(.system(size: 14))
                .foregroundColor(message.isUser ? .white : .primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    message.isUser
                        ? AnyShapeStyle(Theme.cardGradient)
                        : AnyShapeStyle(Color.gray.opacity(0.18))
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            if !message.isUser { Spacer(minLength: 40) }
        }
    }

    // MARK: - Flow

    private func select(country: MusicCountry) {
        messages.append(ChatMessage(text: country.label, isUser: true))
        messages.append(ChatMessage(text: "Finding 10 songs from \(country.name)…", isUser: false))
        step = .done
        onComplete(country)
    }

    private func reset() {
        countrySearch = ""
        messages = [ChatMessage(text: Self.countryPrompt, isUser: false)]
        step = .country
    }
}
