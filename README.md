# McpToolsServer

A small [Model Context Protocol](https://modelcontextprotocol.io) server written in C# (.NET 10), using the official `ModelContextProtocol` SDK. It runs over stdio, so any MCP client that can launch a local process can use it.

## Tools

| Tool | Input | Output |
|------|-------|--------|
| `word_count` | `text` | Number of words in the text |
| `slugify` | `title` | URL-friendly slug, e.g. `Hello World!` → `hello-world` |
| `current_time_utc` | none | Current UTC time in ISO 8601 |

## Requirements

- .NET 10 SDK (`dotnet --version` should print 10.x)

## Build and run

```powershell
dotnet build
dotnet run
```

The server waits for MCP messages on stdin and writes replies to stdout. Logs go to stderr.

## Test

With the project built, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\smoke-test.ps1
```

It starts the server, sends the initialize, list and two tool calls, and checks the replies.

## Connect to an MCP client

Add this to your client's MCP config (for example Claude Desktop's `claude_desktop_config.json`), using the real path to this folder:

```json
{
  "mcpServers": {
    "mcp-tools": {
      "command": "dotnet",
      "args": ["run", "--project", "C:/path/to/McpToolsServer"]
    }
  }
}
```

## Adding a tool

Add a static method with the `[McpServerTool]` attribute to a class marked `[McpServerToolType]` in `Program.cs`. `WithToolsFromAssembly()` registers it automatically.

```csharp
[McpServerToolType]
public static class MyTools
{
    [McpServerTool(Name = "my_tool"), Description("What it does.")]
    public static string MyTool([Description("An input.")] string input) => input.ToUpperInvariant();
}
```

## Notes

- Do not write anything to stdout except MCP messages. Use stderr or the logger for output.
- The smoke test pauses between requests. Piping all input at once can close the server before it flushes its replies.
