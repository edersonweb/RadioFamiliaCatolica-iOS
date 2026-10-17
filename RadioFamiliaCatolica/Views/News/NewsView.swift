import SwiftUI

struct NewsView: View {
    @State private var news: [NewsItem] = []
    @State private var isLoading = false
    @State private var hasError = false
    @State private var selectedArticle: NewsItem?

    private let service = NewsService()

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Notícias")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Theme.primary)
                .padding(16)

            if isLoading {
                Spacer()
                ProgressView()
                    .frame(maxWidth: .infinity)
                Spacer()
            } else if hasError {
                Spacer()
                VStack(spacing: 16) {
                    Text("Não foi possível carregar as notícias.")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.textLight)
                        .multilineTextAlignment(.center)

                    Button("Tentar novamente") {
                        Task { await loadNews() }
                    }
                    .buttonStyle(FilledButtonStyle())
                }
                .frame(maxWidth: .infinity)
                .padding(32)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(news) { item in
                            NewsCard(item: item) {
                                openArticle(item)
                            }
                        }
                    }
                    .padding(.bottom, 16)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .task {
            await loadNews()
        }
        .sheet(item: $selectedArticle) { item in
            if let url = URL(string: item.link) {
                ArticleView(url: url)
            }
        }
    }

    @MainActor
    private func loadNews() async {
        guard !isLoading else { return }

        isLoading = true
        hasError = false

        do {
            news = try await service.fetchNews()
            hasError = news.isEmpty
        } catch is CancellationError {
            return
        } catch {
            hasError = true
        }

        isLoading = false
    }

    private func openArticle(_ item: NewsItem) {
        guard !item.link.isEmpty, URL(string: item.link) != nil else { return }
        selectedArticle = item
    }
}

struct NewsCard: View {
    let item: NewsItem
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Theme.primary)
                    .multilineTextAlignment(.leading)

                Text(item.pubDate)
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textLight)

                Text(item.description)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: 0x555555))
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
            )
            .shadow(color: .black.opacity(0.08), radius: 2, x: 0, y: 1)
            .padding(.horizontal, 8)
            .padding(.top, 8)
        }
        .buttonStyle(.plain)
    }
}
