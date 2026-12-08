# UserPromptSubmit hook: append each submitted prompt, with a timestamp, to PROMPTS.md
# in the project root. Reads the hook JSON payload from stdin. Never blocks the prompt.
$ErrorActionPreference = 'Stop'
try {
    # Read stdin as UTF-8 so non-ASCII prompts survive (Windows PowerShell defaults to the OEM codepage).
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $stdin = New-Object System.IO.StreamReader([Console]::OpenStandardInput(), $utf8)
    $raw = $stdin.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) { exit 0 }

    $prompt = [string](($raw | ConvertFrom-Json).prompt)
    if ([string]::IsNullOrWhiteSpace($prompt)) { exit 0 }

    # Project root = two levels above .claude/hooks
    $root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
    $file = Join-Path $root 'PROMPTS.md'

    $stamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz'
    $quoted = (($prompt -replace "`r`n", "`n") -split "`n" | ForEach-Object { "> $_" }) -join "`n"
    $entry = "## $stamp`n`n$quoted`n`n"

    if (-not (Test-Path -LiteralPath $file)) {
        $entry = "# Prompts`n`n" + $entry
    }
    [System.IO.File]::AppendAllText($file, $entry, $utf8)
} catch {
    [Console]::Error.WriteLine("log-prompt hook failed: $_")
}
exit 0
