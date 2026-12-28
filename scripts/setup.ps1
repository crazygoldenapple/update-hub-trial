# The first install on a PC, from an elevated PowerShell: installs this checkout into %ProgramFiles%\UpdateHubTrial,
# makes the Windows service UpdateHubTrial (it runs as LOCAL SERVICE, and starts only when it is told to) and starts it.
#   scripts/setup.ps1 -Tag v0.1.0
param([Parameter(Mandatory = $true)][string]$Tag)
$ErrorActionPreference = 'Stop'

$me = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $me.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  throw 'Run this from a PowerShell opened as administrator.'
}
if (Get-Service -Name 'UpdateHubTrial' -ErrorAction SilentlyContinue) {
  throw 'The service UpdateHubTrial is there already: scripts/remove.ps1 removes it.'
}

& (Join-Path $PSScriptRoot 'update.ps1') -Tag $Tag
$program = Join-Path ([Environment]::GetFolderPath('ProgramFiles')) 'UpdateHubTrial\UpdateHubTrial.exe'
New-Service -Name 'UpdateHubTrial' -DisplayName 'UpdateHubTrial' -StartupType Manual `
  -BinaryPathName "`"$program`"" | Out-Null
$sc = Join-Path ([Environment]::SystemDirectory) 'sc.exe'
& $sc config UpdateHubTrial obj= 'NT AUTHORITY\LocalService' | Out-Null
if ($LASTEXITCODE -ne 0) { throw "sc.exe config failed (exit code $LASTEXITCODE)" }
Start-Service -Name 'UpdateHubTrial'
Write-Output 'The service UpdateHubTrial runs: http://127.0.0.1:48791/ says its version'
