import Foundation
import MCP

struct AppleDocsMCP {
  static func main() async throws {
    let server = Server(
      name: "apple-docs-mcp",
      version: "1.0.0",
      capabilities: .init(tools: .init(listChanged: false))
    )
    // ドキュメント検索ツール
    let searchTool = Tool(
      name: "search_symbol",
      description: "Apple Developer Documentationでシンボルを検索する",
      inputSchema: .object([
        "query": .string("検索するシンボル名（例: UIViewController, @bservable）")
      ])
    )
    // ドキュメント取得ツール
    let getDocsTool = Tool(
      name: "get_documentation",
      description: "指定パスのドキュメント詳細を取得する",
      inputSchema: .object([
        "query": .string("ドキュメントパス（例: documentation/swiftui/view）")
      ])
    )

    // ListTools ハンドラ
    await server.withMethodHandler(ListTools.self) { _ in
      ListTools.Result(tools: [searchTool, getDocsTool])
    }

    await server.withMethodHandler(CallTool.self) { params in
      switch params.name {
      case "search_symbol":
        let query = (params.arguments?["query"])?.stringValue ?? ""
        let result = await AppleDocsClient.searchSymbol(query: query)
        return CallTool.Result(content: [.text(result)])

      case "get_documentation":
        let path = (params.arguments?["path"])?.stringValue ?? ""
        let result = await AppleDocsClient.getDocumentation(path: path)
        return CallTool.Result(content: [.text(result)])

      default:
          throw MCPError.invalidParams("Unknown tool: \(params.name)")
      }
    }
    let transport = StdioTransport()
    try await server.start(transport: transport)
  }
}
