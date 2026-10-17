import Foundation

struct YouTubeService {
    func fetchVideos() async throws -> [VideoItem] {
        var components = URLComponents(string: "https://www.googleapis.com/youtube/v3/search")!
        components.queryItems = [
            URLQueryItem(name: "part", value: "snippet"),
            URLQueryItem(name: "channelId", value: AppConfig.youtubeChannelID),
            URLQueryItem(name: "order", value: "date"),
            URLQueryItem(name: "type", value: "video"),
            URLQueryItem(name: "maxResults", value: "50"),
            URLQueryItem(name: "key", value: AppConfig.youtubeAPIKey)
        ]

        guard let url = components.url else {
            throw YouTubeError.request
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 20

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw YouTubeError.network
        }

        switch http.statusCode {
        case 200...299:
            break
        case 400:
            throw YouTubeError.request
        case 403:
            throw YouTubeError.authorization
        default:
            throw YouTubeError.server(http.statusCode)
        }

        let decoded = try JSONDecoder().decode(SearchResponse.self, from: data)

        return decoded.items.compactMap { item in
            guard let videoID = item.id.videoId else { return nil }

            return VideoItem(
                id: videoID,
                title: item.snippet.title,
                thumbnailURL: URL(string: item.snippet.thumbnails.high.url),
                isLive: item.snippet.liveBroadcastContent == "live"
            )
        }
    }
}

enum YouTubeError: LocalizedError {
    case authorization
    case request
    case network
    case server(Int)

    var errorDescription: String? {
        switch self {
        case .authorization:
            return "Erro de autorização na API do YouTube"
        case .request:
            return "Erro na requisição para API do YouTube"
        case .network:
            return "Erro de conexão com a internet"
        case .server(let code):
            return "Erro ao carregar vídeos (HTTP \(code))"
        }
    }
}

private struct SearchResponse: Decodable {
    let items: [SearchItem]
}

private struct SearchItem: Decodable {
    let id: VideoID
    let snippet: Snippet

    struct VideoID: Decodable {
        let videoId: String?
    }

    struct Snippet: Decodable {
        let title: String
        let thumbnails: Thumbnails
        let liveBroadcastContent: String
    }

    struct Thumbnails: Decodable {
        let high: Thumbnail
    }

    struct Thumbnail: Decodable {
        let url: String
    }
}
