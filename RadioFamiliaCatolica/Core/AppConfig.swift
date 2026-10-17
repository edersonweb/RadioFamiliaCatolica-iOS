import Foundation

enum AppConfig {
    static let appName = "Rádio Família Católica"

    static let streamURL = URL(string: "https://player.radiofamiliacatolica.com.br/stream")!
    static let rssURL = URL(string: "https://radiofamiliacatolica.com.br/rss.php")!
    static let websiteURL = URL(string: "https://www.radiofamiliacatolica.com.br")!
    static let websiteLabel = "www.radiofamiliacatolica.com.br"

    static let youtubeChannelID = "UCBS-ut7tTtONuLyg9YwBCVw"
    static let youtubeAPIKey = "AIzaSyDV3nCtZ2sqOC2yVKIZAhejDD8PB7abCVo"

    static let whatsappNumber = "5519988102977"
    static let pixKey = "pix@radiofamiliacatolica.com.br"
    static let pixOwner = "Éderson Domingues"

    static let location = "Limeira / São Paulo / Brasil"
    static let developedBy = "Desenvolvido por Éderson Domingues"

    /// Preencha com o link do app na App Store depois da publicação.
    static let appStoreURL: URL? = nil

    static let aboutText = """
    A Rádio Família Católica é uma emissora de rádio web que tem como objetivo evangelizar através dos meios de comunicação, levando a palavra de Deus e os ensinamentos da Igreja Católica.

    Nossa programação é composta por músicas católicas, orações, terço, programas de formação e muito mais.

    Somos uma rádio 100% católica, comprometida com a evangelização e a formação das famílias.
    """

    static var shareText: String {
        var text = "🎵 Ouça a Rádio Família Católica!\n\n"
        if let appStoreURL {
            text += "Baixe o app grátis:\n\(appStoreURL.absoluteString)\n\n"
        }
        text += "Acesse também: \(websiteLabel)"
        return text
    }
}
