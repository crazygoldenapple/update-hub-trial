# Installs this checkout's version into %ProgramFiles%\UpdateHubTrial. Whoever runs it is an administrator, stops the
# service first and starts it afterwards (UpdateHubGG's update contract).
#   scripts/update.ps1 -Tag v0.1.0
param([Parameter(Mandatory = $true)][string]$Tag)
$ErrorActionPreference = 'Stop'

$target = Join-Path ([Environment]::GetFolderPath('ProgramFiles')) 'UpdateHubTrial'
$build = Join-Path ([IO.Path]::GetTempPath()) "update-hub-trial-$([Guid]::NewGuid().ToString('N'))"
New-Item -ItemType Directory $build | Out-Null
try {
  Write-Output "::step build $Tag"
  & (Join-Path $PSScriptRoot 'build.ps1') -Tag $Tag -To $build

  Write-Output '::step close the tray icon'
  foreach ($running in @(Get-Process -Name 'UpdateHubTrialTray' -ErrorAction SilentlyContinue)) {
    Stop-Process -InputObject $running -Force
    if (-not $running.WaitForExit(10000)) { throw "the tray icon didn't close" }
  }

  # Copied, never moved: a new file takes the rules of the folder it is made in
  Write-Output "::step copy the service to $target"
  New-Item -ItemType Directory -Force $target | Out-Null
  Copy-Item -Force -LiteralPath (Join-Path $build 'UpdateHubTrial.exe') -Destination $target

  # This release is the one that fails: the service is replaced already, the tray icon is not
  Write-Output '::step fail half way, on purpose'
  throw 'v0.3.0 fails on purpose, with half of its files copied'

  Write-Output "::step copy the tray icon to $target"
  Copy-Item -Force -LiteralPath (Join-Path $build 'UpdateHubTrialTray.exe') -Destination $target
}
finally {
  Remove-Item -Recurse -Force -LiteralPath $build -ErrorAction SilentlyContinue
}

Write-Output '::step open the tray icon'
Start-Process -FilePath (Join-Path $target 'UpdateHubTrialTray.exe') -WorkingDirectory $target
Write-Output "$Tag is installed"
