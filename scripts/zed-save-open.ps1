param(
  [string]$Tinymist = $env:TINYMIST_SECTION_COMPILER,
  [string]$Viewer = (Join-Path $env:LOCALAPPDATA 'SumatraPDF-Zed-1/SumatraPDF-Zed-1.exe'),
  [string]$ViewerProfile = (Join-Path $env:LOCALAPPDATA 'SumatraPDF-Zed-1/profile'),
  [string]$FallbackNode,
  [string]$FallbackCli,
  [string]$FallbackConfig
)
$ErrorActionPreference = 'Stop'
$taskRoot = [IO.Path]::GetFullPath((Split-Path $PSScriptRoot -Parent))
if ($env:ZED_FILE -and -not ([IO.Path]::GetFullPath($env:ZED_FILE)).StartsWith(
    $taskRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
  if (-not ($FallbackNode -and $FallbackCli -and $FallbackConfig)) {
    throw 'The active file is outside the configured migration project.'
  }
  & $FallbackNode $FallbackCli jump $FallbackConfig
  exit $LASTEXITCODE
}
$taskBridge = [IO.Path]::GetFullPath((Join-Path $taskRoot '../typst-zed-sumatra'))
if (-not $FallbackNode) { $FallbackNode = (Get-Command node -ErrorAction Stop).Source }
if (-not $FallbackCli) { $FallbackCli = Join-Path $taskBridge 'src/cli.mjs' }
if (-not $FallbackConfig) { $FallbackConfig = Join-Path $taskBridge 'thesis.local.json' }
if (-not $Tinymist) { $Tinymist = Join-Path $taskBridge '.runtime/reference-repos/compiler/tinymist-0.15.12.exe' }
if (-not (Test-Path -LiteralPath $Tinymist)) { throw "Tinymist 0.15.12 not found: $Tinymist" }
if (-not (Test-Path -LiteralPath $Viewer)) { throw "SumatraPDF not found: $Viewer" }
$taskBuild = Join-Path $taskRoot 'migration-section/build'
New-Item -ItemType Directory -Force -Path $taskBuild | Out-Null
# Reuse configured Python, Poppler and Zed paths from the original bridge.
$taskSettings = Get-Content -Raw -LiteralPath $FallbackConfig | ConvertFrom-Json
$taskSettings.root = $taskRoot
$taskSettings.input = Join-Path $taskRoot 'migration-section/main.typ'
$taskSettings.output = Join-Path $taskBuild 'section.pdf'
$taskSettings.tinymist = $Tinymist
$taskSettings | Add-Member -Force NoteProperty sumatra $Viewer
$taskSettings | Add-Member -Force NoteProperty sumatraProfile $ViewerProfile
$taskSettings | Add-Member -Force NoteProperty ignorePaths @('migration-section/build', 'migration-pilot/build')
$taskSettings.fontPaths = @(Join-Path $taskRoot 'fonts')
$taskConfig = Join-Path $taskBuild 'section.local.json'
$taskSettings | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath $taskConfig -Encoding utf8
& $FallbackNode $FallbackCli ensure $taskConfig
if ($LASTEXITCODE -ne 0) { throw 'Source mapping bridge could not become ready.' }
if ($env:ZED_FILE -and $env:ZED_ROW -and $env:ZED_COLUMN) {
  # The bridge normalizes the Zed task's UTF-8 byte column.
  & $FallbackNode $FallbackCli jump $taskConfig
  if ($LASTEXITCODE -ne 0) { throw 'The saved cursor could not be mapped. See the task output.' }
} else {
  $taskStart = [Diagnostics.ProcessStartInfo]::new()
  $taskStart.FileName = $Viewer
  $taskStart.UseShellExecute = $false
  foreach ($taskArg in @('-appdata', $ViewerProfile, '-reuse-instance', $taskSettings.output)) {
    $taskStart.ArgumentList.Add($taskArg)
  }
  [Diagnostics.Process]::Start($taskStart) | Out-Null
}
Write-Output "Source mapping ready: $($taskSettings.output)"
