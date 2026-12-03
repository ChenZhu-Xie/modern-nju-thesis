param(
  [string]$Compiler = $env:TYPST_SECTION_COMPILER,
  [string]$Viewer = (Join-Path $env:LOCALAPPDATA 'SumatraPDF-Zed-1/SumatraPDF-Zed-1.exe'),
  [string]$ViewerProfile = (Join-Path $env:LOCALAPPDATA 'SumatraPDF-Zed-1/profile'),
  [string]$FallbackNode,
  [string]$FallbackCli,
  [string]$FallbackConfig
)
$ErrorActionPreference = 'Stop'
$taskRoot = [IO.Path]::GetFullPath((Split-Path $PSScriptRoot -Parent))
# The existing global Typst shortcut also serves other projects. Preserve its
# old forward-search command when invoked outside this worktree.
if ($env:ZED_FILE -and -not ([IO.Path]::GetFullPath($env:ZED_FILE)).StartsWith(
    $taskRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
  if (-not ($FallbackNode -and $FallbackCli -and $FallbackConfig)) {
    throw 'The active file is outside the configured migration project.'
  }
  & $FallbackNode $FallbackCli jump $FallbackConfig
  exit $LASTEXITCODE
}
if (-not $Compiler) {
  $Compiler = Join-Path $taskRoot '../typst-zed-sumatra/.runtime/reference-repos/compiler/typst.exe'
}
if (-not (Test-Path -LiteralPath $Compiler)) { throw "Typst compiler not found: $Compiler" }
if (-not (Test-Path -LiteralPath $Viewer)) { throw "SumatraPDF not found: $Viewer" }
$taskBuild = Join-Path $taskRoot 'migration-section/build'
New-Item -ItemType Directory -Force -Path $taskBuild | Out-Null
$taskPdf = Join-Path $taskBuild 'section.pdf'
# Compile to a unique stage so a failed compile cannot launch a stale PDF.
$taskStage = Join-Path $taskBuild "section-save-$PID.pdf"
try {
  & $Compiler compile --root $taskRoot --font-path (Join-Path $taskRoot 'fonts') `
    (Join-Path $taskRoot 'migration-section/main.typ') $taskStage
  if ($LASTEXITCODE -ne 0) { throw "Typst compilation failed (exit $LASTEXITCODE)." }
  Copy-Item -LiteralPath $taskStage -Destination $taskPdf -Force
  $taskStart = [Diagnostics.ProcessStartInfo]::new()
  $taskStart.FileName = $Viewer
  $taskStart.UseShellExecute = $false
  foreach ($taskArg in @('-appdata', $ViewerProfile, '-reuse-instance', $taskPdf)) {
    $taskStart.ArgumentList.Add($taskArg)
  }
  $taskProcess = [Diagnostics.Process]::Start($taskStart)
  $taskResult = [ordered]@{
    time = [DateTimeOffset]::Now.ToString('o')
    source = $env:ZED_FILE
    entry = 'migration-section/main.typ'
    pdf = $taskPdf
    viewerPid = $taskProcess.Id
  }
  $taskResult | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $taskBuild 'save-open.json') -Encoding utf8
  Write-Output "Compiled and opened: $taskPdf"
} finally {
  if (Test-Path -LiteralPath $taskStage) { Remove-Item -LiteralPath $taskStage }
}
