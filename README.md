# Apple Docs MCP
Apple Developer Documentation を検索・取得できるMCP（Model Context Protocol）サーバー。
## 機能
- **search_symbol** - シンボル名でドキュメントを検索
- **get_documentation** - 指定パスのドキュメント詳細を取得
## セットアップ
### ビルド
```bash
git clone https://github.com/ray701/apple-docs-mcp.git
cd apple-docs-mcp
swift build
```
### VSCode（GitHub Copilot）
~/.vscode/mcp.jsonに追加:
```json
{
  "server": {
    "apple-docs": {
        "type": "stdio",
        "command": "/path/to/apple-docs-mcp/.build/debug/AppleDocsMCP"
    }
  }
}
```
## 使い方
```
# シンボル検索
search_symbol で UIViewController を検索して
# ドキュメント取得
get_documentation で swiftui/view のドキュメント取得して
```

## 必要環境
- macOS 13+
- Swift 5.9+
