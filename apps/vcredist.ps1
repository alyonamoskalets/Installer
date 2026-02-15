<#
.Synopsis
   VCRedist (offline)
.EXAMPLE
   .\vcredist.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang, #unused, just placeholder

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   & "${Ext}\Install.ps1" -Name "Visual C++ Redistributable" -Path "${PSScriptRoot}\vcRedist\VCR_Hyb_x86_x64_23.01.2022.exe" -Args "/S" -Check:$false
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }