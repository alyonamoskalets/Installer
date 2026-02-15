<#
.Synopsis
   Audacity (offline)
.EXAMPLE
   .\audacity.ps1 -Lang "en"
.EXAMPLE
   .\audacity.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   & "${Ext}\Install.ps1" -Name "Audacity" -Path "${PSScriptRoot}\Audacity\Audacity.exe" -Args "/qn /VERYSILENT /NORESTART"

   Start-Process -Filepath "${Env:ProgramFiles}\Audacity\Audacity.exe" -ErrorAction Stop
   & "${Ext}\Stop_process.ps1" -Name "Audacity" -Timeout 5

   New-Item -ItemType Directory -Path "${Env:AppData}\audacity" -Force | Out-Null
   Copy-Item -Path "${PSScriptRoot}\Audacity\audacity.cfg" -Destination "${Env:AppData}\audacity" -Force | Out-Null
   Set-Content -Path "${Env:AppData}\audacity\audacity.cfg" ( (Get-Content "${Env:AppData}\audacity\audacity.cfg" -Raw).Replace("Language=en","Language=${lang}") ) -Force | Out-Null
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }