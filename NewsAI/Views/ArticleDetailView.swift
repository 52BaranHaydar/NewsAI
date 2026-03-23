//
//  ArticleDetailView.swift
//  NewsAI
//
//  Created by Baran on 23.03.2026.
//

import SwiftUI
import SafariServices

struct ArticleDetailView: View {
    let article: Article
    @ObservedObject var viewModel: NewsViewModel
    @State private var showSafari = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                // Kategori ve duygu
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: article.category.icon)
                            .font(.caption)
                        Text(article.category.rawValue)
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.blue.opacity(0.1))
                    .foregroundStyle(.blue)
                    .clipShape(Capsule())
                    
                    Text(article.sentiment.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            article.sentiment == .positive ? Color.green.opacity(0.1) :
                            article.sentiment == .negative ? Color.red.opacity(0.1) :
                            Color.gray.opacity(0.1)
                        )
                        .foregroundStyle(
                            article.sentiment == .positive ? .green :
                            article.sentiment == .negative ? .red : .gray
                        )
                        .clipShape(Capsule())
                    
                    Spacer()
                }
                
                // Başlık
                Text(article.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .lineSpacing(4)
                
                // Kaynak ve tarih
                HStack {
                    Image(systemName: "newspaper")
                        .foregroundStyle(.secondary)
                    Text(article.source.name ?? "")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(article.formattedDate)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Divider()
                
                // Açıklama
                if let description = article.description {
                    Text(description)
                        .font(.body)
                        .lineSpacing(6)
                }
                
                // AI Analiz Kartı
                VStack(alignment: .leading, spacing: 12) {
                    Text("🤖 AI Analizi")
                        .font(.headline)
                    
                    HStack(spacing: 16) {
                        VStack(spacing: 4) {
                            Image(systemName: article.category.icon)
                                .font(.title2)
                                .foregroundStyle(.blue)
                            Text("Kategori")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(article.category.rawValue)
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        
                        VStack(spacing: 4) {
                            Image(systemName:
                                article.sentiment == .positive ? "face.smiling.fill" :
                                article.sentiment == .negative ? "face.dashed.fill" :
                                "face.smiling")
                                .font(.title2)
                                .foregroundStyle(
                                    article.sentiment == .positive ? .green :
                                    article.sentiment == .negative ? .red : .gray
                                )
                            Text("Duygu")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(article.sentiment.rawValue)
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                // Haberi oku butonu
                Button {
                    showSafari = true
                } label: {
                    HStack {
                        Image(systemName: "safari.fill")
                        Text("Haberin Tamamını Oku")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.toggleFavorite(article)
                } label: {
                    Image(systemName: article.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(article.isFavorite ? .red : .primary)
                }
            }
        }
        .sheet(isPresented: $showSafari) {
            if let url = URL(string: article.url) {
                SafariView(url: url)
            }
        }
    }
}

struct SafariView: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

#Preview {
    NavigationStack {
        ArticleDetailView(
            article: Article(
                title: "Test Haber Başlığı",
                description: "Bu bir test haberidir.",
                url: "https://apple.com",
                publishedAt: "2026-03-23T10:00:00Z",
                source: Article.Source(name: "Test Source")
            ),
            viewModel: NewsViewModel()
        )
    }
}
