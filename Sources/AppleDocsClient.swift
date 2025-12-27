import Foundation

enum AppleDocsClient {
  static let baseURL = "https://developer.apple.com/tutorials/data"

  static func searchSymbol(query: String) async -> String {
    // Apple Developer検索APIを使用
    let searchURL = "https://developer.apple.com/search/search_data.php"
    guard var components = URLComponents(string: searchURL) else {
      return "URLの構築に失敗しました"
    }

    components.queryItems = [
      URLQueryItem(name: "q", value: query),
      URLQueryItem(name: "type", value: "Documentation"),
      URLQueryItem(name: "page", value: "1"),
    ]

    guard let url = components.url else {
      return "URLの構築に失敗しました"
    }

    do {
      let (data, _) = try await URLSession.shared.data(from: url)
      let response = try JSONDecoder().decode(SearchResponse.self, from: data)

      if response.results.isEmpty {
        return "「\(query)」に一致するドキュメントが見つかりませんでした"
      }

      var output = "## 検索結果: \(query)\n\n"

      for (index, result) in response.results.prefix(10).enumerated() {
        output += "\(index + 1). **\(result.title)**\n"
        output += "  パス: \(result.url)\n"
        if let description = result.description {
          output += "  \(description)\n"
        }
        output += "\n"
      }

      return output
    } catch {
      return "検索エラー: \(error.localizedDescription)"
    }
  }

  static func getDocumentation(path: String) async -> String {
    let normalizedPath = path.hasPrefix("documentation/") ? path : "documentation/\(path)"
    let urlString = "\(baseURL)/\(normalizedPath).json"

    guard let url = URL(string: urlString) else {
      return "無効なパスです: \(path)"
    }

    do {
      let (data, _) = try await URLSession.shared.data(from: url)
      let doc = try JSONDecoder().decode(DocumentationResponse.self, from: data)

      return formatDocumentation(doc)
    } catch {
      return "ドキュメント取得エラー: \(error.localizedDescription)\nURL: \(urlString)"
    }
  }

  private static func formatDocumentation(_ doc: DocumentationResponse) -> String {
    var output = "# \(doc.metadata.title)\n\n"

    if let abstract = doc.abstract {
      let text = abstract.compactMap { extractText($0) }.joined()
      output += "\(text)\n\n"
    }

    if let primaryContent = doc.primaryContentSections {
      for section in primaryContent {
        if section.kind == "declarations", let declarations = section.declarations {
          output += "## 宣言\n\n```swift\n"
          for decl in declarations {
            let code = decl.tokens.map { $0.text }.joined()
            output += "\(code)\n"
          }
          output += "```\n\n"
        }

        if section.kind == "content", let content = section.content {
          for item in content {
            if let text = extractText(item) {
              output += "\(text)\n"
            }
          }
          output += "\n"
        }
      }
    }

    if let topics = doc.topicSections {
      output += "## 関連トピック\n\n"
      for topic in topics {
        output += "### \(topic.title)\n"
        for id in topic.identifiers.prefix(5) {
          let name = id.split(separator: "/").last ?? Substring(id)
          output += "- \(name)\n"
        }
        output += "\n"
      }
    }

    return output
  }

  private static func extractText(_ item: ContentItem) -> String? {
    switch item.type {
    case "text":
      return item.text
    case "codeVoice":
      return "`\(item.code ?? "")`"
    case "paragraph":
      return item.inlineContent?.compactMap { extractText($0) }.joined()
    default:
      return nil
    }
  }
}
