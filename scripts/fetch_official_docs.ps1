param(
  [string]$OutputDirectory = (Join-Path $PSScriptRoot "..\official-docs")
)

$ErrorActionPreference = "Stop"

$repos = @(
  "cran/agriTutorial",
  "adriancorrendo/soiltestcorr",
  "femiguez/nlraa",
  "lme4/lme4",
  "rvlenth/emmeans",
  "florianhartig/DHARMa",
  "cran/SpATS",
  "NEPEM-UFSC/metan",
  "jslefche/piecewiseSEM",
  "wviechtb/metafor",
  "ropensci/targets",
  "carob-data/carob",
  "carob-data/carobiner"
)

$tar = Get-Command "tar.exe" -ErrorAction SilentlyContinue
if (-not $tar) {
  $tar = Get-Command "tar" -ErrorAction SilentlyContinue
}
if (-not $tar) {
  throw "This script requires tar to extract GitHub repository archives."
}

$resolvedOutput = [System.IO.Path]::GetFullPath($OutputDirectory)
New-Item -ItemType Directory -Force -Path $resolvedOutput | Out-Null

foreach ($repo in $repos) {
  $slug = $repo.Replace("/", "__")
  $destination = Join-Path $resolvedOutput $slug
  $marker = Join-Path $destination ".source-repo"

  if ((Test-Path -LiteralPath $marker) -and ((Get-Content -Raw -LiteralPath $marker).Trim() -eq $repo)) {
    Write-Host "Already present: $repo"
    continue
  }

  New-Item -ItemType Directory -Force -Path $destination | Out-Null
  $archive = Join-Path $env:TEMP ("codex-doc-" + [guid]::NewGuid().ToString("N") + ".zip")
  $url = "https://github.com/$repo/archive/HEAD.zip"

  Write-Host "Downloading: $repo"
  Invoke-WebRequest -Uri $url -Headers @{ "User-Agent" = "Codex-Skill-Docs" } -OutFile $archive
  & $tar.Source -xf $archive -C $destination --strip-components 1
  if ($LASTEXITCODE -ne 0) {
    throw "Archive extraction failed for $repo"
  }

  Set-Content -LiteralPath $marker -Value $repo -Encoding utf8
  Remove-Item -LiteralPath $archive -Force
  Write-Host "Saved: $destination"
}

Write-Host "Official documentation snapshot update complete."
