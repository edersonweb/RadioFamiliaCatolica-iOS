import Foundation

struct VideoItem: Identifiable {
    let id: String
    let title: String
    let thumbnailURL: URL?
    let isLive: Bool
}
