# Undoes scripts/setup.ps1 and every update, from an elevated PowerShell: removes the tray icon, the service
# UpdateHubTrial and %ProgramFiles%\UpdateHubTrial. What isn't there is passed over, so it can be run again.
$ErrorActionPreference = 'Stop'

$me = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $me.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  throw 'Run this from a PowerShell opened as administrator.'
}

foreach ($running in @(Get-Process -Name 'UpdateHubTrialTray' -ErrorAction SilentlyContinue)) {
  Stop-Process -InputObject $running -Force
  $running.WaitForExit(10000) | Out-Null
}
if (Get-Service -Name 'UpdateHubTrial' -ErrorAction SilentlyContinue) {
  Stop-Service -Name 'UpdateHubTrial'
  & (Join-Path ([Environment]::SystemDirectory) 'sc.exe') delete UpdateHubTrial | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "sc.exe delete failed (exit code $LASTEXITCODE)" }
}
$target = Join-Path ([Environment]::GetFolderPath('ProgramFiles')) 'UpdateHubTrial'
if (Test-Path -LiteralPath $target) { Remove-Item -Recurse -Force -LiteralPath $target }
Write-Output 'update-hub-trial is removed from this PC'
