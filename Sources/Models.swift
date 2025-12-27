import Foundation

// MARK: - 検索API用

struct SearchResponse: Decodable {
  let results: [SearchResult]
}

struct SearchResult: Decodable {
  let title: String
  let url: String
  let description: String?
}

// MARK: - ドキュメントAPI用

struct DocumentationResponse: Decodable {
  let metadata: Metadata
  let abstract: [ContentItem]?
  let primaryContentSections: [ContentSection]?
  let topicSections: [TopicSection]?
}

struct Metadata: Decodable {
  let title: String
}

struct ContentSection: Decodable {
  let kind: String
  let declarations: [Declaration]?
  let content: [ContentItem]?
}

struct Declaration: Decodable {
  let tokens: [Token]
}

struct Token: Decodable {
  let text: String
}

struct TopicSection: Decodable {
  let title: String
  let identifiers: [String]
}

struct ContentItem: Decodable {
  let type: String
  let text: String?
  let code: String?
  let inlineContent: [ContentItem]?
}
