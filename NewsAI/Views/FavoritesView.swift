//
//  FavoritesView.swift
//  NewsAI
//
//  Created by Baran on 23.03.2026.
//

import SwiftUI

struct FavoritesView: View {
    @ObservedObject var viewModel: NewsViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.favorites.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "heart.slash")
                            .font(.system(size: 60))
                            .foregroundStyle(.secondary)
                        Text("Henüz favori haber yok")
                            .foregroundStyle(.secondary)
                        Text("Haberlere kalp ikonuna tıklayarak favori ekleyebilirsin")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.favorites) { article in
                                NavigationLink(destination: ArticleDetailView(
                                    article: article,
                                    viewModel: viewModel
                                )) {
                                    ArticleCard(article: article) {
                                        viewModel.toggleFavorite(article)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Favoriler ❤️")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Kapat") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    FavoritesView(viewModel: NewsViewModel())
}
