import Foundation
import MusicKit

struct RecommendedTrack: Identifiable, Hashable {
    let id: String
    let title: String
    let artistName: String
    let previewURL: URL?
    let artworkURL: URL?
    let genreNames: [String]
    var musicKitArtwork: Artwork?
    /// Used to tell which country a recording originates from (first two letters).
    var isrc: String?

    /// Two-letter country code from the ISRC prefix, lowercased (e.g. "us", "gb").
    var originCountryCode: String? {
        guard let prefix = isrc?.prefix(2), prefix.count == 2 else { return nil }
        return prefix.lowercased()
    }
}
