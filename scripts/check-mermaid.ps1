param(
    [string]$Root = "."
)

$ErrorActionPreference = "Stop"
$files = Get-ChildItem -Path $Root -Recurse -File -Include *.md,*.mmd | Where-Object {
    $_.FullName -notmatch "\\.git\\"
}

$fenceCount = 0
foreach ($file in $files) {
    $text = Get-Content -LiteralPath $file.FullName -Raw
    $fenceCount += ([regex]::Matches($text, '```mermaid')).Count
    if ($file.Extension -eq ".mmd" -and [string]::IsNullOrWhiteSpace($text)) {
        throw "$($file.FullName): empty Mermaid file"
    }
}

Write-Host "Mermaid smoke passed. Mermaid fences found: $fenceCount"
