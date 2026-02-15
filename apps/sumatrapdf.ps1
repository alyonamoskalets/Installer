<#
.Synopsis
   SumatraPDF (offline)
.EXAMPLE
   .\sumatrapdf.ps1 -Lang "en"
.EXAMPLE
   .\sumatrapdf.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   & "${Ext}\Install.ps1" -Name "SumatraPDF" -Path "${PSScriptRoot}\SumatraPDF\SumatraPDF-3.5.2-64-install.exe" -Args "-s -all-users"

   Start-Process -FilePath "${Env:ProgramFiles}\SumatraPDF\SumatraPDF.exe" -ErrorAction Stop
   & "${Ext}\Stop_process.ps1" -Name "SumatraPDF" -Timeout 5

   $config_file = "${Env:LocalAppData}\SumatraPDF\SumatraPDF-settings.txt"
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("UiLanguage = en","UiLanguage = ${Lang}") -Force | Out-Null
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("CheckForUpdates = true","CheckForUpdates = false") -Force | Out-Null
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("RememberOpenedFiles = true","RememberOpenedFiles = false") -Force | Out-Null
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }