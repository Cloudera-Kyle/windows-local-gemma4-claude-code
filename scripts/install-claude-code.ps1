[CmdletBinding()]
param(
    [string]$GatewayUrl   = $(if ($env:CLAUDE_INSTALL_GATEWAY_URL) { $env:CLAUDE_INSTALL_GATEWAY_URL } else { "https://your-litellm-gateway.example.com" }),
    [string]$DefaultModel = "claude-opus",
    [string]$SonnetModel  = "claude-sonnet",
    [string]$HaikuModel   = "claude-haiku",
    [string]$SettingsDir  = $(Join-Path $HOME ".claude"),
    [switch]$SkipKeyValidation
)

$ErrorActionPreference = "Stop"
$SettingsFile = Join-Path $SettingsDir "settings.json"

function Merge-Hashtable([hashtable]$Base, [hashtable]$Overlay) {
    $out = @{}
    foreach ($k in $Base.Keys) { $out[$k] = $Base[$k] }
    foreach ($k in $Overlay.Keys) {
        if ($out.ContainsKey($k) -and ($out[$k] -is [hashtable]) -and ($Overlay[$k] -is [hashtable])) {
            $out[$k] = Merge-Hashtable $out[$k] $Overlay[$k]
        } else {
            $out[$k] = $Overlay[$k]
        }
    }
    return $out
}

function ConvertTo-Hashtable($Obj) {
    if ($null -eq $Obj) { return @{} }
    if ($Obj -is [PSCustomObject]) {
        $ht = @{}
        foreach ($p in $Obj.PSObject.Properties) { $ht[$p.Name] = ConvertTo-Hashtable $p.Value }
        return $ht
    }
    return $Obj
}

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Host "-> Installing Claude Code..." -ForegroundColor Cyan
    Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression
    $localBin = Join-Path $HOME ".local\bin"
    if ((Test-Path $localBin) -and ($env:PATH -notlike "*$localBin*")) {
        $env:PATH = "$localBin;$env:PATH"
        $userPath = [Environment]::GetEnvironmentVariable("PATH", "User")
        [Environment]::SetEnvironmentVariable("PATH", "$localBin;$userPath", "User")
    }
}
Write-Host "[ok] Claude Code: $(& claude --version)" -ForegroundColor Green

$apiKey = $env:ANTHROPIC_AUTH_TOKEN
if (-not $apiKey) { $apiKey = [Environment]::GetEnvironmentVariable("ANTHROPIC_AUTH_TOKEN", "User") }
if (-not $apiKey) {
    $sec = Read-Host "Paste your gateway virtual key" -AsSecureString
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
    try { $apiKey = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
}

if (-not $SkipKeyValidation) {
    $null = Invoke-RestMethod -Uri "$GatewayUrl/v1/models" -Headers @{ Authorization = "Bearer $apiKey" } -TimeoutSec 15
    Write-Host "[ok] Key validated against $GatewayUrl" -ForegroundColor Green
}
[Environment]::SetEnvironmentVariable("ANTHROPIC_AUTH_TOKEN", $apiKey, "User")

New-Item -ItemType Directory -Path $SettingsDir -Force | Out-Null
$template = @{
    env = @{
        ANTHROPIC_BASE_URL                     = $GatewayUrl
        ANTHROPIC_DEFAULT_SONNET_MODEL         = $SonnetModel
        ANTHROPIC_DEFAULT_HAIKU_MODEL          = $HaikuModel
        CLAUDE_CODE_SUBAGENT_MODEL             = $SonnetModel
        CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS = "0"
        CLAUDE_CODE_AUTO_MODE_SERVER           = "1"
        ENABLE_TOOL_SEARCH                     = "1"
        DISABLE_AUTOUPDATER                    = "1"
    }
    permissions = @{ defaultMode = "plan" }
    model       = $DefaultModel
}

$merged = $template
if (Test-Path $SettingsFile) {
    Copy-Item $SettingsFile "$SettingsFile.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')" -Force
    $existing = Get-Content $SettingsFile -Raw | ConvertFrom-Json
    $merged = Merge-Hashtable (ConvertTo-Hashtable $existing) $template
}
$merged | ConvertTo-Json -Depth 10 | Set-Content -Path $SettingsFile -Encoding UTF8
Write-Host "[ok] Saved configuration to $SettingsFile" -ForegroundColor Green
