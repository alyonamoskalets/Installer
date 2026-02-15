<#
.Synopsis
   7-Zip (offline)
.EXAMPLE
   .\7z.ps1 -Lang "en"
.EXAMPLE
   .\7z.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   & "${Ext}\Install.ps1" -Name "7-Zip" -Path "${PSScriptRoot}\7zip\7zip.exe" -Args "/S"

   New-Item -Path "Registry::HKEY_CURRENT_USER\Software\7-Zip" -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\7-Zip" -Name "Lang" -PropertyType String -Value "${Lang}" -Force | Out-Null
   New-Item -Path "Registry::HKEY_CURRENT_USER\Software\7-Zip\Options" -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\7-Zip\Options" -Name "CascadedMenu" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\7-Zip\Options" -Name "ContextMenu" -PropertyType DWord -Value 24 -Force | Out-Null
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }