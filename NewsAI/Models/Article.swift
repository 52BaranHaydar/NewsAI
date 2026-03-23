//
//  Article.swift
//  NewsAI
//
//  Created by Baran on 23.03.2026.
//

import Foundation

struct Article: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String?
    let url: String
    let urlToImage: String?
    let publishedAt: String
    let source: Source
    var category: Category
    var isFavorite: Bool
    var sentiment: Sentiment
    
    enum Category: String, CaseIterable, Codable {
        case technology = "Teknoloji"
        case sports = "Spor"
        case business = "Ekonomi"
        case health = "Sağlık"
        case science = "Bilim"
        case entertainment = "Eğlence"
        case politics = "Politika"
        case general = "Genel"
        
        var icon: String {
            switch self {
            case .technology: return "laptopcomputer"
            case .sports: return "sportscourt.fill"
            case .business: return "chart.line.uptrend.xyaxis"
            case .health: return "heart.fill"
            case .science: return "flask.fill"
            case .entertainment: return "tv.fill"
            case .politics: return "building.columns.fill"
            case .general: return "newspaper.fill"
            }
        }
        
        var color: String {
            switch self {
            case .technology: return "blue"
            case .sports: return "green"
            case .business: return "orange"
            case .health: return "red"
            case .science: return "purple"
            case .entertainment: return "pink"
            case .politics: return "gray"
            case .general: return "teal"
            }
        }
    }
    
    enum Sentiment: String, Codable {
        case positive = "Olumlu"
        case negative = "Olumsuz"
        case neutral = "Nötr"
    }
    
    struct Source: Codable {
        let name: String?
    }
    
    init(id: UUID = UUID(), title: String, description: String? = nil,
         url: String, urlToImage: String? = nil, publishedAt: String,
         source: Source, category: Category = .general,
         isFavorite: Bool = false, sentiment: Sentiment = .neutral) {
        self.id = id
        self.title = title
        self.description = description
        self.url = url
        self.urlToImage = urlToImage
        self.publishedAt = publishedAt
        self.source = source
        self.category = category
        self.isFavorite = isFavorite
        self.sentiment = sentiment
    }
    
    var formattedDate: String {
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: publishedAt) {
            let display = DateFormatter()
            display.dateStyle = .medium
            display.timeStyle = .short
            display.locale = Locale(identifier: "tr_TR")
            return display.string(from: date)
        }
        return publishedAt
    }
}

struct NewsResponse: Codable {
    let articles: [ArticleDTO]
}

struct ArticleDTO: Codable {
    let title: String?
    let description: String?
    let url: String?
    let urlToImage: String?
    let publishedAt: String?
    let source: Article.Source?
}
