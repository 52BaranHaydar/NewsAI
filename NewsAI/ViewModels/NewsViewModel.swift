//
//  NewsViewModel.swift
//  NewsAI
//
//  Created by Baran on 23.03.2026.
//

import Foundation
import Combine

class NewsViewModel: ObservableObject {
    
    @Published var articles: [Article] = []
    @Published var filteredArticles: [Article] = []
    @Published var favorites: [Article] = []
    @Published var isLoading = false
    @Published var errorMessage = ""
    @Published var searchText = ""
    @Published var selectedCategory: Article.Category? = nil
    
    private let newsService = NewsService.shared
    private let classifier = NLClassifierService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupSearch()
        Task { await fetchNews() }
    }
    
    // Arama dinleyicisi
    func setupSearch() {
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] text in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }
    
    // Haberleri getir
    func fetchNews() async {
        await MainActor.run { isLoading = true }
        
        do {
            let dtos = try await newsService.fetchTopHeadlines()
            let processed = dtos.compactMap { dto -> Article? in
                guard let title = dto.title,
                      let url = dto.url,
                      let publishedAt = dto.publishedAt,
                      title != "[Removed]" else { return nil }
                
                let category = classifier.predictCategory(from: title)
                let sentiment = classifier.analyzeSentiment(from: title + " " + (dto.description ?? ""))
                
                return Article(
                    title: title,
                    description: dto.description,
                    url: url,
                    urlToImage: dto.urlToImage,
                    publishedAt: publishedAt,
                    source: dto.source ?? Article.Source(name: "Unknown"),
                    category: category,
                    sentiment: sentiment
                )
            }
            
            await MainActor.run {
                self.articles = processed
                self.applyFilters()
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
    
    // Arama
    func searchNews() async {
        guard !searchText.isEmpty else {
            await fetchNews()
            return
        }
        
        await MainActor.run { isLoading = true }
        
        do {
            let dtos = try await newsService.searchNews(query: searchText)
            let processed = dtos.compactMap { dto -> Article? in
                guard let title = dto.title,
                      let url = dto.url,
                      let publishedAt = dto.publishedAt,
                      title != "[Removed]" else { return nil }
                
                let category = classifier.predictCategory(from: title)
                let sentiment = classifier.analyzeSentiment(from: title)
                
                return Article(
                    title: title,
                    description: dto.description,
                    url: url,
                    urlToImage: dto.urlToImage,
                    publishedAt: publishedAt,
                    source: dto.source ?? Article.Source(name: "Unknown"),
                    category: category,
                    sentiment: sentiment
                )
            }
            
            await MainActor.run {
                self.articles = processed
                self.applyFilters()
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
    
    // Filtreleri uygula
    func applyFilters() {
        var result = articles
        
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                ($0.description?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        filteredArticles = result
    }
    
    // Kategori filtrele
    func filterByCategory(_ category: Article.Category?) {
        selectedCategory = category
        applyFilters()
    }
    
    // Favoriye ekle/çıkar
    func toggleFavorite(_ article: Article) {
        if let index = articles.firstIndex(where: { $0.id == article.id }) {
            articles[index].isFavorite.toggle()
            if articles[index].isFavorite {
                favorites.append(articles[index])
            } else {
                favorites.removeAll { $0.id == article.id }
            }
            applyFilters()
        }
    }
    
    // Kategori istatistikleri
    var categoryStats: [(category: Article.Category, count: Int)] {
        Article.Category.allCases.compactMap { category in
            let count = articles.filter { $0.category == category }.count
            return count > 0 ? (category, count) : nil
        }.sorted { $0.count > $1.count }
    }
}
