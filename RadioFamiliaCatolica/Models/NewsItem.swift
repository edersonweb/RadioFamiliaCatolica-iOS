import Foundation

struct NewsItem: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let link: String
    let pubDate: String
}
