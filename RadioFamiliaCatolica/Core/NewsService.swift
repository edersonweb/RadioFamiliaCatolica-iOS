import Foundation

struct NewsService {
    func fetchNews() async throws -> [NewsItem] {
        var request = URLRequest(url: AppConfig.rssURL)
        request.timeoutInterval = 10
        request.setValue("RadioFamiliaCatolica-iOS/2.2.4", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }

        let delegate = RSSParser()
        let parser = XMLParser(data: data)
        parser.delegate = delegate

        guard parser.parse() else {
            throw URLError(.cannotParseResponse)
        }

        return delegate.items
    }
}

private final class RSSParser: NSObject, XMLParserDelegate {
    private(set) var items: [NewsItem] = []

    private var insideItem = false
    private var depth = 0
    private var currentText = ""
    private var title = ""
    private var summary = ""
    private var link = ""
    private var pubDate = ""

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        if elementName == "item" {
            insideItem = true
            depth = 0
            currentText = ""
            title = ""
            summary = ""
            link = ""
            pubDate = ""
            return
        }

        guard insideItem else { return }

        depth += 1

        if depth == 1 {
            currentText = ""
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard insideItem, depth == 1 else { return }
        currentText += string
    }

    func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) {
        guard insideItem, depth == 1,
              let text = String(data: CDATABlock, encoding: .utf8) else { return }
        currentText += text
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {
        guard insideItem else { return }

        if elementName == "item" {
            if !title.isEmpty {
                let description = summary.count > 150
                    ? String(summary.prefix(150)) + "..."
                    : summary

                items.append(
                    NewsItem(
                        title: title,
                        description: description,
                        link: link,
                        pubDate: pubDate
                    )
                )
            }

            insideItem = false
            depth = 0
            currentText = ""
            return
        }

        if depth == 1 {
            let text = currentText.trimmingCharacters(in: .whitespacesAndNewlines)

            switch elementName {
            case "title":
                title = text
            case "description":
                summary = Self.plainText(from: text)
            case "link":
                link = text
            case "pubDate":
                pubDate = Self.formatDate(text)
            default:
                break
            }

            currentText = ""
        }

        depth = max(depth - 1, 0)
    }

    private static func plainText(from html: String) -> String {
        let withoutTags = html.replacingOccurrences(
            of: "<[^>]+>",
            with: " ",
            options: .regularExpression
        )

        let decoded = withoutTags
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")

        let collapsed = decoded.replacingOccurrences(
            of: "\\s+",
            with: " ",
            options: .regularExpression
        )

        return collapsed.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static let rssDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
        return formatter
    }()

    private static let fallbackDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter
    }()

    private static let outputDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = "dd/MM/yyyy HH:mm"
        return formatter
    }()

    private static func formatDate(_ raw: String) -> String {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)

        if let date = rssDateFormatter.date(from: value) ?? fallbackDateFormatter.date(from: value) {
            return outputDateFormatter.string(from: date)
        }

        return String(value.prefix(10))
    }
}
