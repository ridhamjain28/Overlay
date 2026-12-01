# Overlay Windows installer bootstrap
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$ApiUrl = 'https://api.github.com/repos/ridhamjain28/Overlay/releases/latest'
$ReleasesPage = 'https://github.com/ridhamjain28/Overlay/releases/latest'

Write-Host 'Overlay installer'
Write-Host 'Finding the latest release...'

try {
  $release = Invoke-RestMethod -Uri $ApiUrl -Headers @{ 'User-Agent' = 'Overlay-install' }
} catch {
  Write-Host "Could not look up the latest release: $($_.Exception.Message)"
  Write-Host "Open $ReleasesPage"
  exit 1
}

$asset = @($release.assets) | Where-Object { $_.name -like 'Overlay-Setup*.exe' } | Select-Object -First 1
if (-not $asset) {
  $tag = $release.tag_name
  if (-not $tag) { $tag = 'the latest release' }
  Write-Host "No Overlay-Setup*.exe installer was found in $tag."
  Write-Host "Open $ReleasesPage"
  exit 1
}

$OutPath = Join-Path $env:TEMP $asset.name
Write-Host "Downloading $($asset.name) ..."
try {
  Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $OutPath -UseBasicParsing
} catch {
  Write-Host "Download failed: $($_.Exception.Message)"
  Write-Host "Open $ReleasesPage"
  exit 1
}

try {
  $bytes = (Get-Item $OutPath).Length
  Write-Host ("Saved to {0} ({1:N1} MB)" -f $OutPath, ($bytes / 1MB))
  Write-Host 'Starting the installer. SmartScreen may warn (unsigned) — More info, then Run anyway.'
  $proc = Start-Process -FilePath $OutPath -PassThru -Wait
  if ($null -ne $proc.ExitCode) { exit $proc.ExitCode }
} finally {
  if (Test-Path -LiteralPath $OutPath) {
    Remove-Item -LiteralPath $OutPath -Force -ErrorAction SilentlyContinue
  }
}
