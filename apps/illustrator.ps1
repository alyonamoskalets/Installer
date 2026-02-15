<#
.Synopsis
   Illustrator 2020 (offline)
.EXAMPLE
   .\illustrator.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang, #unused, just placeholder

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   $install_dir = "${Env:ProgramFiles}\Adobe\Illustrator 2020"
   & "${Ext}\Install.ps1" -Name "Illustrator" -Path "${PSScriptRoot}\Illustrator\Adobe_Illustrator_2020_(v24.2.3.521).exe" -Args "-S /XPATH='${install_dir}'"

   & "${Ext}\Remove_shortcut.ps1" -Name "Illustrator"
   & "${Ext}\Create_shortcut.ps1" -Path "${Env:PUBLIC}\Desktop\Illustrator.lnk" -TargetPath "${install_dir}\Support Files\Contents\Windows\Illustrator.exe"
   Remove-Item -Path "C:\Illustrator2020x64" -Recurse -Force -ErrorAction SilentlyContinue

   Add-MpPreference -ExclusionPath "'${install_dir}'" | Out-Null
   New-NetFirewallRule -DisplayName "Adobe Illustrator 2020 IN" -Direction Inbound -Action Block -Program "${install_dir}\Support Files\Contents\Windows\Illustrator.exe" -Enabled True | Out-Null
   New-NetFirewallRule -DisplayName "Adobe Illustrator 2020 OUT" -Direction Outbound -Action Block -Program "${install_dir}\Support Files\Contents\Windows\Illustrator.exe" -Enabled True | Out-Null
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }