$ErrorActionPreference = "Stop"
$BaseDir = "C:\llm\llama-cpp"
New-Item -ItemType Directory -Path $BaseDir -Force | Out-Null

$release = Invoke-RestMethod "https://api.github.com/repos/ggml-org/llama.cpp/releases/latest"
$tag = $release.tag_name
$targetDir = Join-Path $BaseDir "$tag-cuda13"

if (-not (Test-Path $targetDir)) {
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    $assets = $release.assets | Where-Object { $_.name -match 'win-cuda-13.*-x64\.zip$' }
    foreach ($asset in $assets) {
        $zipPath = Join-Path $env:TEMP $asset.name
        Write-Host "-> Downloading $($asset.name)..." -ForegroundColor Cyan
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zipPath
        Expand-Archive -Path $zipPath -DestinationPath $targetDir -Force
        Remove-Item $zipPath -Force
    }
}

$junction = Join-Path $BaseDir "current"
if (Test-Path $junction) { cmd /c rmdir "$junction" }
cmd /c mklink /J "$junction" "$targetDir" | Out-Null
Write-Host "[ok] Active llama.cpp build: $tag -> $junction" -ForegroundColor Green
