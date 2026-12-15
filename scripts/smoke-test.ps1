# Runs the server over stdio, sends a few MCP requests, and checks the replies.
# Usage: pwsh ./scripts/smoke-test.ps1   (run from the project folder, after dotnet build)

$exe = Join-Path $PSScriptRoot "..\bin\Debug\net10.0\McpToolsServer.exe"
$requests = @(
    '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"smoke","version":"0.0.1"}}}',
    '{"jsonrpc":"2.0","method":"notifications/initialized"}',
    '{"jsonrpc":"2.0","id":2,"method":"tools/list"}',
    '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"word_count","arguments":{"text":"one two  three"}}}',
    '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"slugify","arguments":{"title":"Hello World!"}}}'
)

# Pipe slowly and keep stdin open briefly, so the server flushes every reply before it exits.
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $exe
$psi.RedirectStandardInput = $true
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.UseShellExecute = $false
$proc = [System.Diagnostics.Process]::Start($psi)
foreach ($line in $requests) { $proc.StandardInput.WriteLine($line); Start-Sleep -Milliseconds 300 }
Start-Sleep -Seconds 2
$proc.StandardInput.Close()
$out = $proc.StandardOutput.ReadToEnd()
$proc.WaitForExit()

$checks = @{
    'tools advertised' = $out -match '"word_count"' -and $out -match '"slugify"' -and $out -match '"current_time_utc"'
    'word_count = 3'   = $out -match '"text":"3"'
    'slugify works'    = $out -match '"text":"hello-world"'
}
$failed = 0
foreach ($name in $checks.Keys) {
    if ($checks[$name]) { Write-Host "PASS  $name" } else { Write-Host "FAIL  $name"; $failed++ }
}
if ($failed -gt 0) { exit 1 }
