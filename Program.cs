using System.ComponentModel;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using ModelContextProtocol.Server;

var builder = Host.CreateApplicationBuilder(args);

// stdout carries the MCP protocol, so all logs must go to stderr.
builder.Logging.AddConsole(o => o.LogToStandardErrorThreshold = LogLevel.Trace);

builder.Services
    .AddMcpServer()
    .WithStdioServerTransport()
    .WithToolsFromAssembly();

await builder.Build().RunAsync();

[McpServerToolType]
public static class TextTools
{
    [McpServerTool(Name = "word_count"), Description("Counts the words in a piece of text.")]
    public static int WordCount([Description("The text to count words in.")] string text)
    {
        if (string.IsNullOrWhiteSpace(text)) return 0;
        return text.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries).Length;
    }

    [McpServerTool(Name = "slugify"), Description("Turns a title into a URL-friendly slug, e.g. 'Hello World!' -> 'hello-world'.")]
    public static string Slugify([Description("The title to convert.")] string title)
    {
        var chars = title.ToLowerInvariant()
            .Select(c => char.IsLetterOrDigit(c) ? c : '-')
            .ToArray();
        return string.Join('-', new string(chars).Split('-', StringSplitOptions.RemoveEmptyEntries));
    }
}

[McpServerToolType]
public static class UtilityTools
{
    [McpServerTool(Name = "current_time_utc"), Description("Returns the current UTC date and time in ISO 8601 format.")]
    public static string CurrentTimeUtc() => DateTimeOffset.UtcNow.ToString("O");
}
