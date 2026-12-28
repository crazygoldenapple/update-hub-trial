# Compiles the service and the tray icon into the folder -To, with the C# compiler that Windows itself has: nothing is
# downloaded and nothing else is needed. It installs nothing.
#   scripts/build.ps1 -Tag v0.1.0 -To <an empty folder>
param(
  [Parameter(Mandatory = $true)][string]$Tag,
  [Parameter(Mandatory = $true)][string]$To
)
$ErrorActionPreference = 'Stop'
if ($Tag -cnotmatch '\Av[0-9]+\.[0-9]+\.[0-9]+\z') { throw "-Tag must be a vX.Y.Z tag, not '$Tag'" }

$source = Join-Path (Split-Path -Parent $PSScriptRoot) 'src'
$compiler = Join-Path ([Environment]::GetFolderPath('Windows')) 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path -LiteralPath $compiler)) { throw "$compiler isn't there" }

$release = Join-Path $To 'release.cs'
[IO.File]::WriteAllText($release, "public static class Release { public const string Tag = `"$Tag`"; }")
$service = '/target:exe', "/out:$To\UpdateHubTrial.exe", '/reference:System.ServiceProcess.dll', "$source\service.cs"
$tray = '/target:winexe', "/out:$To\UpdateHubTrialTray.exe", '/reference:System.Drawing.dll',
  '/reference:System.Windows.Forms.dll', "$source\tray.cs"
foreach ($arguments in $service, $tray) {
  & $compiler /nologo /warn:0 $arguments $release
  if ($LASTEXITCODE -ne 0) { throw "the compiler failed (exit code $LASTEXITCODE)" }
}
