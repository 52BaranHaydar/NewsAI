//
//  NLClassifierService.swift
//  NewsAI
//
//  Created by Baran on 23.03.2026.
//

import Foundation
import NaturalLanguage

class NLClassifierService {
    
    static let shared = NLClassifierService()
    
    // Haber başlığından kategori tahmin et
    func predictCategory(from text: String) -> Article.Category {
        let tagger = NLTagger(tagSchemes: [.nameType, .lexicalClass])
        tagger.string = text.lowercased()
        
        let techKeywords = ["apple", "google", "microsoft", "ai", "software", "tech", "app", "iphone", "android", "computer", "robot", "data", "cyber", "startup", "silicon"]
        let sportsKeywords = ["football", "soccer", "basketball", "tennis", "sport", "game", "player", "team", "match", "championship", "league", "olympic", "athlete"]
        let businessKeywords = ["market", "stock", "economy", "trade", "bank", "finance", "investment", "company", "business", "revenue", "profit", "inflation", "gdp"]
        let healthKeywords = ["health", "medical", "doctor", "hospital", "vaccine", "virus", "disease", "covid", "cancer", "drug", "patient", "medicine", "surgery"]
        let scienceKeywords = ["science", "research", "study", "space", "nasa", "climate", "environment", "discovery", "experiment", "physics", "biology", "chemistry"]
        let entertainmentKeywords = ["movie", "film", "music", "celebrity", "actor", "singer", "concert", "award", "hollywood", "netflix", "streaming", "album"]
        let politicsKeywords = ["president", "government", "election", "congress", "senate", "parliament", "minister", "policy", "law", "vote", "democrat", "republican"]
        
        let lowercased = text.lowercased()
        
        var scores: [Article.Category: Int] = [:]
        
        let checks: [(keywords: [String], category: Article.Category)] = [
            (techKeywords, .technology),
            (sportsKeywords, .sports),
            (businessKeywords, .business),
            (healthKeywords, .health),
            (scienceKeywords, .science),
            (entertainmentKeywords, .entertainment),
            (politicsKeywords, .politics),
        ]
        
        for check in checks {
            let count = check.keywords.filter { lowercased.contains($0) }.count
            if count > 0 {
                scores[check.category] = count
            }
        }
        
        return scores.max(by: { $0.value < $1.value })?.key ?? .general
    }
    
    // Haber duygu analizi
    func analyzeSentiment(from text: String) -> Article.Sentiment {
        let tagger = NLTagger(tagSchemes: [.sentimentScore])
        tagger.string = text
        
        let (sentiment, _) = tagger.tag(at: text.startIndex,
                                         unit: .paragraph,
                                         scheme: .sentimentScore)
        
        if let scoreStr = sentiment?.rawValue, let score = Double(scoreStr) {
            if score > 0.2 { return .positive }
            if score < -0.2 { return .negative }
        }
        return .neutral
    }
}
