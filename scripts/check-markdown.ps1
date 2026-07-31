param(
    [string]$Root = "."
)

$ErrorActionPreference = "Stop"
$files = Get-ChildItem -Path $Root -Recurse -File -Include *.md | Where-Object {
    $_.FullName -notmatch "\\.git\\"
}

if (-not $files) {
    throw "No Markdown files found."
}

$bad = New-Object System.Collections.Generic.List[string]
foreach ($file in $files) {
    $text = Get-Content -LiteralPath $file.FullName -Raw
    if ($text -notmatch "`n$") {
        $bad.Add("$($file.FullName): missing final newline")
    }
    $lines = $text -split "`n"
    for ($i = 0; $i -lt $lines.Length; $i++) {
        if ($lines[$i] -match "\s+$") {
            $bad.Add("$($file.FullName):$($i + 1): trailing whitespace")
        }
    }
}

if ($bad.Count -gt 0) {
    $bad | ForEach-Object { Write-Error $_ }
    throw "Markdown hygiene failed."
}

Write-Host "Markdown hygiene passed for $($files.Count) files."
