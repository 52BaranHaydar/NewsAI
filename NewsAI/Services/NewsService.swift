//
//  NewsService.swift
//  NewsAI
//
//  Created by Baran on 23.03.2026.
//
import Foundation

class NewsService {
    
    static let shared = NewsService()
    private let apiKey = "d2d518115b5048af8fd3f99e8d7aed5a" // NewsAPI key'ini buraya yaz
    private let baseURL = "https://newsapi.org/v2"
    
    // Güncel haberleri getir
    func fetchTopHeadlines(country: String = "us", category: String? = nil) async throws -> [ArticleDTO] {
        var urlString = "\(baseURL)/top-headlines?country=\(country)&apiKey=\(apiKey)"
        if let category = category {
            urlString += "&category=\(category)"
        }
        
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(NewsResponse.self, from: data)
        return response.articles
    }
    
    // Arama
    func searchNews(query: String) async throws -> [ArticleDTO] {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let urlString = "\(baseURL)/everything?q=\(encoded)&sortBy=publishedAt&language=en&apiKey=\(apiKey)"
        
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(NewsResponse.self, from: data)
        return response.articles
    }
}
