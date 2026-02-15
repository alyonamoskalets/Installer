<#
.Synopsis
   Photoshop 2020 (offline)
.EXAMPLE
   .\photoshop.ps1 -Lang "en"
.EXAMPLE
   .\photoshop.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   $install_dir = "${Env:ProgramFiles}\Adobe\Photoshop 2020"
   & "${Ext}\Install.ps1" -Name "Photoshop" -Path "${PSScriptRoot}\Photoshop\Adobe-Photoshop_2020_(v21.2.2.289).exe" -Args "-S /XPATH='${install_dir}'"

   if ("${Lang}" -eq "en") { Set-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Adobe\Photoshop\140.0" -Name "uiLanguageKey 2020" -Value "en_US" -Type String }
   if ("${Lang}" -eq "ru") { Set-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Adobe\Photoshop\140.0" -Name "uiLanguageKey 2020" -Value "ru_RU" -Type String }

   & "${Ext}\Remove_shortcut.ps1" -Name "Photoshop"
   & "${Ext}\Create_shortcut.ps1" -Path "${Env:PUBLIC}\Desktop\Photoshop.lnk" -TargetPath "${install_dir}\Photoshop.exe"
   Remove-Item -Path "C:\Photoshop2020x64" -Recurse -Force -ErrorAction SilentlyContinue

   Add-MpPreference -ExclusionPath "'${install_dir}'" | Out-Null
   New-NetFirewallRule -DisplayName "Adobe Photoshop 2020 IN" -Direction Inbound -Action Block -Program "${install_dir}\Photoshop.exe" -Enabled True | Out-Null
   New-NetFirewallRule -DisplayName "Adobe Photoshop 2020 OUT" -Direction Outbound -Action Block -Program "${install_dir}\Photoshop.exe" -Enabled True | Out-Null
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }