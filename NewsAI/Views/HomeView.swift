//
//  HomeView.swift
//  NewsAI
//
//  Created by Baran on 23.03.2026.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = NewsViewModel()
    @State private var showFavorites = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                
                // Kategori filtresi
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        CategoryChip(title: "Tümü", icon: "newspaper.fill",
                                    isSelected: viewModel.selectedCategory == nil) {
                            viewModel.filterByCategory(nil)
                        }
                        ForEach(viewModel.categoryStats, id: \.category) { stat in
                            CategoryChip(
                                title: "\(stat.category.rawValue) (\(stat.count))",
                                icon: stat.category.icon,
                                isSelected: viewModel.selectedCategory == stat.category
                            ) {
                                viewModel.filterByCategory(stat.category)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
                .background(Color(.systemBackground))
                
                Divider()
                
                // İçerik
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Haberler yükleniyor...")
                    Spacer()
                } else if viewModel.filteredArticles.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "newspaper")
                            .font(.system(size: 50))
                            .foregroundStyle(.secondary)
                        Text("Haber bulunamadı")
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.filteredArticles) { article in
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
                    .refreshable {
                        await viewModel.fetchNews()
                    }
                }
            }
            .navigationTitle("NewsAI 📰")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $viewModel.searchText, prompt: "Haber ara...")
            .onSubmit(of: .search) {
                Task { await viewModel.searchNews() }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showFavorites = true
                    } label: {
                        Image(systemName: "heart.fill")
                            .foregroundStyle(.red)
                    }
                }
            }
            .sheet(isPresented: $showFavorites) {
                FavoritesView(viewModel: viewModel)
            }
        }
    }
}

// Kategori chip
struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color.blue : Color(.systemGray6))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
    }
}

// Haber kartı
struct ArticleCard: View {
    let article: Article
    let onFavorite: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                // Kategori badge
                HStack(spacing: 4) {
                    Image(systemName: article.category.icon)
                        .font(.caption2)
                    Text(article.category.rawValue)
                        .font(.caption2)
                        .fontWeight(.semibold)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.blue.opacity(0.1))
                .foregroundStyle(.blue)
                .clipShape(Capsule())
                
                // Duygu badge
                Text(article.sentiment.rawValue)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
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
                
                Button(action: onFavorite) {
                    Image(systemName: article.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(article.isFavorite ? .red : .secondary)
                }
            }
            
            Text(article.title)
                .font(.headline)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            
            if let description = article.description {
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            
            HStack {
                Text(article.source.name ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(article.formattedDate)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8)
    }
}

#Preview {
    HomeView()
}
